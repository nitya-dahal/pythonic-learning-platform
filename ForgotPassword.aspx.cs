using System;
using System.Data;
using System.Data.SqlClient;

namespace Pythonic
{
    public partial class ForgotPassword : System.Web.UI.Page
    {
        protected void btnSend_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            try
            {

                DataTable table = Db.GetTable(
                    "SELECT UserId FROM Users WHERE Email = @e AND IsActive = 1",
                    new SqlParameter("@e", txtEmail.Text.Trim().ToLower()));

                if (table.Rows.Count == 1)
                {

                    string token = Security.NewToken();
                    Db.Execute(
                        "UPDATE Users SET ResetToken = @t, ResetTokenExpiry = @x WHERE UserId = @id",
                        new SqlParameter("@t", token),
                        new SqlParameter("@x", DateTime.Now.AddMinutes(30)),
                        new SqlParameter("@id", (int)table.Rows[0]["UserId"]));

                    string link = new Uri(Request.Url, ResolveUrl("~/ResetPassword.aspx") + "?token=" + token).ToString();
                    lnkReset.NavigateUrl = link;
                    pnlDemo.Visible = true;
                }

                lblMessage.Text = "If that email is registered, a reset link has been prepared.";
                lblMessage.Visible = true;
            }
            catch (SqlException)
            {
                lblMessage.Text = "The database could not be reached. Please try again later.";
                lblMessage.Visible = true;
            }
        }
    }
}
