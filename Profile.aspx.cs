using System;
using System.Data;
using System.Data.SqlClient;

namespace Pythonic
{

    public partial class UserProfile : SecurePage
    {
        private int UserId { get { return (int)Session["UserId"]; } }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                rptPresets.DataSource = new int[] { 1, 2, 3, 4, 5, 6, 7, 8 };
                rptPresets.DataBind();
            }
            if (IsPostBack) return;

            lblUsername.Text = Server.HtmlEncode(Session["Username"] as string ?? "");
            lblRole.Text = Server.HtmlEncode(Session["Role"] as string ?? "");

            try
            {
                DataTable user = Db.GetTable(
                    "SELECT FullName, Email FROM Users WHERE UserId = @u",
                    new SqlParameter("@u", UserId));
                if (user.Rows.Count == 1)
                {
                    txtName.Text = user.Rows[0]["FullName"].ToString();
                    txtEmailShown.Text = user.Rows[0]["Email"].ToString();
                }
            }
            catch (SqlException)
            {
                ShowName("Could not load your details.", false);
            }

            if (Request.QueryString["saved"] == "1") ShowName("Your details were updated.", true);
            if (Request.QueryString["avatar"] == "1") ShowAvatar("Your profile picture was updated.", true);
            if (Request.QueryString["avatar"] == "0") ShowAvatar("Your profile picture was removed.", true);
            if (Request.QueryString["pw"] == "1") ShowPw("Your password was changed.", true);
        }

        protected void btnSaveName_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string name = txtName.Text.Trim();
            if (name.Length == 0) return;

            Db.Execute(
                "UPDATE Users SET FullName = @n WHERE UserId = @u",
                new SqlParameter("@n", name),
                new SqlParameter("@u", UserId));

            Session["FullName"] = name;

            Response.Redirect("~/Profile.aspx?saved=1#details");
        }

        protected void btnChangePw_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string stored = Db.GetScalar(
                "SELECT PasswordHash FROM Users WHERE UserId = @u",
                new SqlParameter("@u", UserId)) as string;

            if (stored == null || !Security.VerifyPassword(txtCurrent.Text, stored))
            {
                ShowPw("Your current password is not correct.", false);
                return;
            }

            if (!Security.IsPasswordStrong(txtNew.Text))
            {
                ShowPw("The new password must be at least " + Security.MinPasswordLength() +
                       " characters and contain both letters and numbers.", false);
                return;
            }

            Db.Execute(
                "UPDATE Users SET PasswordHash = @p WHERE UserId = @u",
                new SqlParameter("@p", Security.HashPassword(txtNew.Text)),
                new SqlParameter("@u", UserId));

            Response.Redirect("~/Profile.aspx?pw=1#password");
        }

        protected void btnUpload_Click(object sender, EventArgs e)
        {
            string problem = Avatar.SaveUpload(UserId, fuAvatar.PostedFile);
            if (problem != null) { ShowAvatar(problem, false); return; }
            Response.Redirect("~/Profile.aspx?avatar=1#picture");
        }

        protected void rptPresets_ItemCommand(object source, System.Web.UI.WebControls.RepeaterCommandEventArgs e)
        {
            int number;
            if (e.CommandName == "Pick" && int.TryParse(e.CommandArgument.ToString(), out number) && Avatar.UsePreset(UserId, number))
                Response.Redirect("~/Profile.aspx?avatar=1#picture");
        }

        protected void btnRemoveAvatar_Click(object sender, EventArgs e)
        {
            Avatar.Remove(UserId);
            Response.Redirect("~/Profile.aspx?avatar=0#picture");
        }

        private void ShowAvatar(string message, bool success)
        {
            lblAvatarMsg.Text = Server.HtmlEncode(message);
            lblAvatarMsg.CssClass = success ? "alert alert-success" : "alert alert-error";
            lblAvatarMsg.Visible = true;
        }

        private void ShowName(string message, bool success)
        {
            lblNameMsg.Text = Server.HtmlEncode(message);
            lblNameMsg.CssClass = success ? "alert alert-success" : "alert alert-error";
            lblNameMsg.Visible = true;
        }

        private void ShowPw(string message, bool success)
        {
            lblPwMsg.Text = Server.HtmlEncode(message);
            lblPwMsg.CssClass = success ? "alert alert-success" : "alert alert-error";
            lblPwMsg.Visible = true;
        }
    }
}
