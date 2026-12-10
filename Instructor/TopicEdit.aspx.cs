using System;
using System.Data;
using System.Data.SqlClient;

namespace Pythonic
{

    public partial class InstructorTopicEdit : SecurePage
    {
        protected override string RequiredRole
        {
            get { return "Instructor"; }
        }

        private int TopicId
        {
            get
            {
                int id;
                int.TryParse(Request.QueryString["id"], out id);
                return id;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            try
            {
                if (TopicId > 0)
                {

                    DataTable table = Db.GetTable(
                        "SELECT Title, Description, Content, SortOrder FROM Topics WHERE TopicId = @id",
                        new SqlParameter("@id", TopicId));
                    if (table.Rows.Count == 0)
                    {
                        Response.Redirect("~/Instructor/Topics.aspx");
                        return;
                    }

                    DataRow row = table.Rows[0];
                    lblHeading.Text = "Edit lesson";
                    txtTitle.Text = row["Title"].ToString();
                    txtDescription.Text = row["Description"].ToString();
                    txtContent.Text = row["Content"] == DBNull.Value ? "" : row["Content"].ToString();
                    txtOrder.Text = row["SortOrder"].ToString();
                }
                else
                {

                    lblHeading.Text = "Add lesson";
                    txtOrder.Text = Convert.ToInt32(Db.GetScalar("SELECT ISNULL(MAX(SortOrder), 0) + 1 FROM Topics")).ToString();
                }
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "The lesson could not be loaded. Please check the database connection.", false);
                btnSave.Enabled = false;
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string title = txtTitle.Text.Trim();
            string description = txtDescription.Text.Trim();
            string content = txtContent.Text.Trim();
            int order = int.Parse(txtOrder.Text.Trim());

            try
            {
                if (TopicId > 0)
                {
                    Db.Execute(
                        "UPDATE Topics SET Title = @t, Description = @d, Content = @c, SortOrder = @o WHERE TopicId = @id",
                        new SqlParameter("@t", title),
                        new SqlParameter("@d", description),
                        new SqlParameter("@c", content.Length == 0 ? (object)DBNull.Value : content),
                        new SqlParameter("@o", order),
                        new SqlParameter("@id", TopicId));
                }
                else
                {
                    Db.Execute(
                        "INSERT INTO Topics (Title, Description, Content, SortOrder, CreatedBy) VALUES (@t, @d, @c, @o, @u)",
                        new SqlParameter("@t", title),
                        new SqlParameter("@d", description),
                        new SqlParameter("@c", content.Length == 0 ? (object)DBNull.Value : content),
                        new SqlParameter("@o", order),
                        new SqlParameter("@u", (int)Session["UserId"]));
                }
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "Sorry, the lesson could not be saved. Please try again.", false);
                return;
            }

            Response.Redirect("~/Instructor/Topics.aspx?saved=1");
        }

        protected void btnPreview_Click(object sender, EventArgs e)
        {
            string content = txtContent.Text;
            int cut = content.IndexOf("<!--more-->");

            if (cut >= 0)
                lblPreviewNote.Text = "Guests see only the part above the <!--more--> marker. Logged-in students see everything.";
            else
                lblPreviewNote.Text = "No <!--more--> marker yet, so guests will see no lesson text, only the sign-up box.";

            lblPreviewNote.Text = Server.HtmlEncode(lblPreviewNote.Text);
            litPreview.Text = content.Replace("<!--more-->", "");
            pnlPreview.Visible = true;
        }
    }
}
