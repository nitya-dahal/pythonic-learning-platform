using System;
using System.Data.SqlClient;

namespace Pythonic
{
    public partial class Register : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {

            string role = Session["Role"] as string;
            if (role != null)
            {
                Response.Redirect(Security.DashboardUrl(role));
            }
        }

        protected void btnRegister_Click(object sender, EventArgs e)
        {

            if (!Page.IsValid) return;

            string fullName = txtFullName.Text.Trim();
            string username = txtUsername.Text.Trim();
            string email    = txtEmail.Text.Trim().ToLower();

            if (!Security.IsPasswordStrong(txtPassword.Text))
            {
                ShowError("Password must be at least " + Security.MinPasswordLength() +
                          " characters and contain both letters and numbers.");
                return;
            }

            try
            {

                int taken = (int)Db.GetScalar(
                    "SELECT COUNT(*) FROM Users WHERE Username = @u OR Email = @e",
                    new SqlParameter("@u", username),
                    new SqlParameter("@e", email));

                if (taken > 0)
                {
                    ShowError("That username or email is already registered.");
                    return;
                }

                Db.Execute(
                    "INSERT INTO Users (FullName, Username, Email, PasswordHash, Role) VALUES (@n, @u, @e, @p, 'Student')",
                    new SqlParameter("@n", fullName),
                    new SqlParameter("@u", username),
                    new SqlParameter("@e", email),
                    new SqlParameter("@p", Security.HashPassword(txtPassword.Text)));

                Response.Redirect("~/Login.aspx?registered=1");
            }
            catch (SqlException)
            {
                ShowError("Sorry, something went wrong while saving your account. Please try again.");
            }
        }

        private void ShowError(string message)
        {
            lblMessage.Text = Server.HtmlEncode(message);
            lblMessage.Visible = true;
        }
    }
}
