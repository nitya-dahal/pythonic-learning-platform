using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace Pythonic
{
    public partial class AdminUsers : SecurePage
    {
        protected override string RequiredRole
        {
            get { return "Admin"; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            if (Request.QueryString["saved"] == "1") Util.Show(lblMessage, "Account created.", true);
            LoadUsers();
        }

        protected void Filter_Changed(object sender, EventArgs e)
        {
            lblMessage.Visible = false;
            LoadUsers();
        }

        private void LoadUsers()
        {
            string search = txtSearch.Text.Trim();
            try
            {
                DataTable table = Db.GetTable(
                    "SELECT UserId, FullName, Username, Email, Role, IsActive, CreatedAt FROM Users " +
                    "WHERE (@r = '' OR Role = @r) " +
                    "  AND (@s = '' OR FullName LIKE @like OR Username LIKE @like OR Email LIKE @like) " +
                    "ORDER BY CASE Role WHEN 'Admin' THEN 0 WHEN 'Instructor' THEN 1 ELSE 2 END, FullName",
                    new SqlParameter("@r", ddlRole.SelectedValue),
                    new SqlParameter("@s", search),
                    new SqlParameter("@like", "%" + search + "%"));

                rptUsers.DataSource = table;
                rptUsers.DataBind();
                rptUsers.Visible = (table.Rows.Count > 0);
                lblEmpty.Visible = (table.Rows.Count == 0);
                lblCount.Text = table.Rows.Count + (table.Rows.Count == 1 ? " account" : " accounts");
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "The accounts could not be loaded. Please check the database connection.", false);
            }
        }

        protected void rptUsers_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int userId;
            if (!int.TryParse(e.CommandArgument.ToString(), out userId)) return;

            string sql;
            string done;
            if (e.CommandName == "Toggle")
            {
                sql = "UPDATE Users SET IsActive = CASE WHEN IsActive = 1 THEN 0 ELSE 1 END WHERE UserId = @u AND Role <> 'Admin'";
                done = "The account status was changed.";
            }
            else if (e.CommandName == "Role")
            {
                sql = "UPDATE Users SET Role = CASE Role WHEN 'Student' THEN 'Instructor' ELSE 'Student' END WHERE UserId = @u AND Role <> 'Admin'";
                done = "The account role was changed.";
            }
            else
            {
                return;
            }

            try
            {

                DataTable before = Db.GetTable("SELECT Username, Role, IsActive FROM Users WHERE UserId = @u AND Role <> 'Admin'",
                    new SqlParameter("@u", userId));

                int changed = Db.Execute(sql, new SqlParameter("@u", userId));
                Util.Show(lblMessage, done, true);

                if (changed > 0 && before.Rows.Count == 1)
                {
                    string who = before.Rows[0]["Username"] + " (id " + userId + ")";
                    if (e.CommandName == "Toggle")
                        Audit.Log(Convert.ToBoolean(before.Rows[0]["IsActive"]) ? "User deactivated" : "User activated", who);
                    else
                        Audit.Log("Role changed", who + ": " + before.Rows[0]["Role"] + " to " + (before.Rows[0]["Role"].ToString() == "Student" ? "Instructor" : "Student"));
                }
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "The change could not be saved. Please try again.", false);
            }
            LoadUsers();
        }
    }
}
