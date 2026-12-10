using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace Pythonic
{
    public partial class AdminAuditLog : SecurePage
    {
        protected override string RequiredRole { get { return "Admin"; } }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;
            try
            {

                ddlAction.Items.Add(new ListItem("All actions", ""));
                foreach (DataRow r in Db.GetTable("SELECT DISTINCT Action FROM AuditLog ORDER BY Action").Rows)
                    ddlAction.Items.Add(r["Action"].ToString());
            }
            catch (SqlException) { }
            LoadLog();
        }

        protected void Filter_Changed(object sender, EventArgs e)
        {
            LoadLog();
        }

        private void LoadLog()
        {
            try
            {
                DataTable table = Db.GetTable(
                    "SELECT TOP 200 l.AuditId, l.CreatedAt, u.FullName, l.Action, l.Detail " +
                    "FROM AuditLog l LEFT JOIN Users u ON u.UserId = l.AdminId " +
                    "WHERE (@a = '' OR l.Action = @a) ORDER BY l.AuditId DESC",
                    new SqlParameter("@a", ddlAction.SelectedValue));

                rptLog.DataSource = table;
                rptLog.DataBind();
                rptLog.Visible = (table.Rows.Count > 0);
                lblEmpty.Visible = (table.Rows.Count == 0);
                lblCount.Text = table.Rows.Count + (table.Rows.Count == 1 ? " entry" : " entries");
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "The log could not be loaded. Please check the database connection.", false);
            }
        }
    }
}
