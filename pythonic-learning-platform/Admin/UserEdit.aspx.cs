using System;
using System.Data.SqlClient;

namespace Pythonic
{

    public partial class AdminUserEdit : SecurePage
    {
        protected override string RequiredRole
        {
            get { return "Admin"; }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string fullName = txtFullName.Text.Trim();
            string username = txtUsername.Text.Trim();
            string email = txtEmail.Text.Trim().ToLower();
            string role = ddlRole.SelectedValue;

            if (role != "Student" && role != "Instructor" && role != "Admin") return;

            if (!Security.IsPasswordStrong(txtPassword.Text))
            {
                Util.Show(lblMessage, "The password must be at least " + Security.MinPasswordLength() +
                          " characters and contain both letters and numbers.", false);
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
                    Util.Show(lblMessage, "That username or email is already used by another account.", false);
                    return;
                }

                Db.Execute(
                    "INSERT INTO Users (FullName, Username, Email, PasswordHash, Role) VALUES (@n, @u, @e, @p, @r)",
                    new SqlParameter("@n", fullName),
                    new SqlParameter("@u", username),
                    new SqlParameter("@e", email),
                    new SqlParameter("@p", Security.HashPassword(txtPassword.Text)),
                    new SqlParameter("@r", role));
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "Sorry, the account could not be created. Please try again.", false);
                return;
            }

            Audit.Log("Account created", username + " as " + role);

            Response.Redirect("~/Admin/Users.aspx?saved=1");
        }
    }
}
