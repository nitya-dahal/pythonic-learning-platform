using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace Pythonic
{
    public partial class AdminModeration : SecurePage
    {
        protected override string RequiredRole
        {
            get { return "Admin"; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;
            LoadItems();
        }

        protected void Filter_Changed(object sender, EventArgs e)
        {
            lblMessage.Visible = false;
            LoadItems();
        }

        protected string StatusChip(object status)
        {
            string s = Convert.ToString(status);
            return s == "Approved" ? "chip-ok" : (s == "Removed" ? "chip-off" : "chip-warn");
        }

        protected string FlagNote(object reason)
        {
            string text = (reason == null || reason == DBNull.Value) ? "" : Convert.ToString(reason);
            if (text.Length == 0) return "";
            return "<br /><span class=\"flag-note\">AI flag: " + System.Web.HttpUtility.HtmlEncode(text) + "</span>";
        }

        private void LoadItems()
        {
            bool comments = (ddlType.SelectedValue == "Comments");
            string status = ddlStatus.SelectedValue;

            try
            {
                DataTable table;
                if (comments)
                {
                    table = Db.GetTable(
                        "SELECT c.CommentId AS Id, c.Body, c.Status, c.FlagReason, c.CreatedAt, u.FullName, t.Title " +
                        "FROM Comments c JOIN Users u ON u.UserId = c.UserId JOIN Topics t ON t.TopicId = c.TopicId " +
                        "WHERE (@s = 'All' OR c.Status = @s) ORDER BY c.CreatedAt DESC, c.CommentId DESC",
                        new SqlParameter("@s", status));
                    rptComments.DataSource = table;
                    rptComments.DataBind();
                }
                else
                {
                    table = Db.GetTable(
                        "SELECT r.ReviewId AS Id, r.Rating, r.ReviewText, r.Status, r.FlagReason, r.CreatedAt, u.FullName, t.Title " +
                        "FROM Reviews r JOIN Users u ON u.UserId = r.UserId JOIN Topics t ON t.TopicId = r.TopicId " +
                        "WHERE (@s = 'All' OR r.Status = @s) ORDER BY r.CreatedAt DESC, r.ReviewId DESC",
                        new SqlParameter("@s", status));
                    rptReviews.DataSource = table;
                    rptReviews.DataBind();
                }

                rptComments.Visible = comments && table.Rows.Count > 0;
                rptReviews.Visible = !comments && table.Rows.Count > 0;
                lblEmpty.Visible = (table.Rows.Count == 0);

                int pc = Convert.ToInt32(Db.GetScalar("SELECT COUNT(*) FROM Comments WHERE Status = 'Pending'"));
                int pr = Convert.ToInt32(Db.GetScalar("SELECT COUNT(*) FROM Reviews WHERE Status = 'Pending'"));
                lblWaiting.Text = pc + (pc == 1 ? " comment" : " comments") + " and " + pr + (pr == 1 ? " review" : " reviews") + " waiting for approval.";
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "The items could not be loaded. Please check the database connection.", false);
            }
        }

        protected void rptItems_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            string newStatus = (e.CommandName == "Approve") ? "Approved" : (e.CommandName == "Remove" ? "Removed" : null);
            int id;
            if (newStatus == null || !int.TryParse(e.CommandArgument.ToString(), out id)) return;

            string sql = (ddlType.SelectedValue == "Comments")
                ? "UPDATE Comments SET Status = @st WHERE CommentId = @id"
                : "UPDATE Reviews SET Status = @st WHERE ReviewId = @id";

            try
            {
                Db.Execute(sql, new SqlParameter("@st", newStatus), new SqlParameter("@id", id));
                Audit.Log((ddlType.SelectedValue == "Comments" ? "Comment " : "Review ") + (newStatus == "Approved" ? "approved" : "removed"),
                          (ddlType.SelectedValue == "Comments" ? "comment" : "review") + " id " + id);
                Util.Show(lblMessage, newStatus == "Approved" ? "Approved." : "Removed.", true);
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "The change could not be saved. Please try again.", false);
            }
            LoadItems();
        }
    }
}
