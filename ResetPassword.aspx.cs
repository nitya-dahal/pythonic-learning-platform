using System;
using System.Data.SqlClient;

namespace Pythonic
{
    public partial class ResetPassword : System.Web.UI.Page
    {

        private string Token
        {
            get { return Request.QueryString["token"] ?? ""; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {

            bool valid = false;
            if (Token.Length > 0)
            {
                try
                {
                    valid = (int)Db.GetScalar(
                        "SELECT COUNT(*) FROM Users WHERE ResetToken = @t AND ResetTokenExpiry > GETDATE()",
                        new SqlParameter("@t", Token)) == 1;
                }
                catch (SqlException)
                {
                    valid = false;
                }
            }

            pnlForm.Visible    = valid;
            pnlInvalid.Visible = !valid;
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            if (!Security.IsPasswordStrong(txtPassword.Text))
            {
                lblMessage.Text = Server.HtmlEncode("Password must be at least " + Security.MinPasswordLength() +
                                  " characters and contain both letters and numbers.");
                lblMessage.Visible = true;
                return;
            }

            int changed = Db.Execute(
                "UPDATE Users SET PasswordHash = @p, ResetToken = NULL, ResetTokenExpiry = NULL " +
                "WHERE ResetToken = @t AND ResetTokenExpiry > GETDATE()",
                new SqlParameter("@p", Security.HashPassword(txtPassword.Text)),
                new SqlParameter("@t", Token));

            if (changed == 1)
            {
                Response.Redirect("~/Login.aspx?reset=1");
            }
            else
            {
                pnlForm.Visible = false;
                pnlInvalid.Visible = true;
            }
        }
    }
}
