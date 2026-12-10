using System;
using System.Data;
using System.Data.SqlClient;

namespace Pythonic
{
    public partial class Login : System.Web.UI.Page
    {
        private const int MaxAttempts = 5;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            string role = Session["Role"] as string;
            if (role != null)
            {
                Response.Redirect(Security.DashboardUrl(role));
            }

            if (Request.QueryString["registered"] == "1")
                ShowSuccess("Account created! You can now log in.");
            else if (Request.QueryString["reset"] == "1")
                ShowSuccess("Password updated. Please log in with your new password.");
            else if (Request.QueryString["loggedout"] == "1")
                ShowSuccess("You have been logged out.");
            else if (Request.QueryString["deactivated"] == "1")
                ShowError("Your account has been deactivated or removed. Please contact an administrator.");
            else if (Request.QueryString["expired"] == "1")
                ShowError("You were signed out after " + SessionGuard.IdleMinutes + " idle minutes. Please log in again.");
            else if (Request.QueryString["needlogin"] == "1")
                ShowError("Please log in to open that page.");
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            DateTime? lockedUntil = Session["LockedUntil"] as DateTime?;
            if (lockedUntil.HasValue && lockedUntil.Value > DateTime.Now)
            {
                ShowError("Too many failed attempts. Please wait a minute and try again.");
                return;
            }

            try
            {

                DataTable table = Db.GetTable(
                    "SELECT UserId, FullName, Username, PasswordHash, Role, IsActive FROM Users WHERE Username = @u",
                    new SqlParameter("@u", txtUsername.Text.Trim()));

                bool success = false;
                DataRow user = null;

                if (table.Rows.Count == 1)
                {
                    user = table.Rows[0];
                    bool active = (bool)user["IsActive"];
                    success = active && Security.VerifyPassword(txtPassword.Text, user["PasswordHash"].ToString());
                }

                if (!success)
                {

                    int fails = (Session["Fails"] == null) ? 0 : (int)Session["Fails"];
                    fails++;
                    Session["Fails"] = fails;

                    if (fails >= MaxAttempts)
                    {
                        Session["LockedUntil"] = DateTime.Now.AddMinutes(1);
                        Session["Fails"] = 0;
                    }

                    ShowError("Invalid username or password.");
                    return;
                }

                Session.Clear();
                Session.Timeout = SessionGuard.IdleMinutes;
                Session["UserId"]   = (int)user["UserId"];
                Session["Username"] = user["Username"].ToString();
                Session["FullName"] = user["FullName"].ToString();
                Session["Role"]     = user["Role"].ToString();

                if (user["Role"].ToString() == "Admin") Audit.Log("Admin login", user["Username"].ToString());

                Response.Redirect(Security.DashboardUrl(user["Role"].ToString()));
            }
            catch (SqlException)
            {
                ShowError("The database could not be reached. Please try again later.");
            }
        }

        private void ShowError(string message)
        {
            lblMessage.Text = Server.HtmlEncode(message);
            lblMessage.Visible = true;
        }

        private void ShowSuccess(string message)
        {
            lblSuccess.Text = Server.HtmlEncode(message);
            lblSuccess.Visible = true;
        }
    }
}
