using System;
using System.Text;

namespace Pythonic
{
    public partial class SiteMaster : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {

            string role = Session["Role"] as string;
            bool loggedIn = (role != null);

            phGuest.Visible = !loggedIn;
            phUser.Visible  = loggedIn;

            if (loggedIn && !SessionGuard.StillValid(Context))
            {
                Response.Redirect("~/Login.aspx?deactivated=1");
                return;
            }
            role = Session["Role"] as string;

            if (loggedIn)
            {
                litNavAvatar.Text = Avatar.Img(Session["UserId"], "avatar-nav");
                lnkDashboard.HRef = ResolveUrl(Security.DashboardUrl(role));

                lblName.Text = Server.HtmlEncode(Session["FullName"] as string ?? "");

                string menu = BuildSubNav(role);
                pnlSubNav.Visible = (menu.Length > 0);
                litSubNav.Text = menu;
            }
        }

        private string BuildSubNav(string role)
        {
            string[,] links;
            if (role == "Instructor")
            {
                links = new string[,] {
                    { "Overview",     "~/Instructor/Dashboard.aspx" },
                    { "Syllabus",     "~/Instructor/Topics.aspx" },
                    { "Questions",    "~/Instructor/Questions.aspx" },
                    { "AI Generator", "~/Instructor/GenerateQuiz.aspx" },
                    { "Analytics",    "~/Instructor/Analytics.aspx" }
                };
            }
            else if (role == "Student")
            {
                links = new string[,] {
                    { "Dashboard",  "~/Student/Dashboard.aspx" },
                    { "Syllabus",   "~/Topics.aspx" },
                    { "My profile", "~/Profile.aspx" }
                };
            }
            else if (role == "Admin")
            {
                links = new string[,] {
                    { "Overview",   "~/Admin/Dashboard.aspx" },
                    { "Users",      "~/Admin/Users.aspx" },
                    { "Moderation", "~/Admin/Moderation.aspx" },
                    { "Settings",   "~/Admin/Settings.aspx" },
                    { "Reports",    "~/Admin/Reports.aspx" },
                    { "Audit log",  "~/Admin/AuditLog.aspx" }
                };
            }
            else
            {
                return "";
            }

            string current = Request.Path.ToLowerInvariant();

            if (current.EndsWith("/instructor/topicedit.aspx")) current = ResolveUrl("~/Instructor/Topics.aspx").ToLowerInvariant();
            if (current.EndsWith("/instructor/importquestions.aspx")) current = ResolveUrl("~/Instructor/Questions.aspx").ToLowerInvariant();
            if (current.EndsWith("/instructor/questionedit.aspx")) current = ResolveUrl("~/Instructor/Questions.aspx").ToLowerInvariant();
            if (current.EndsWith("/admin/useredit.aspx")) current = ResolveUrl("~/Admin/Users.aspx").ToLowerInvariant();
            if (current.EndsWith("/topic.aspx")) current = ResolveUrl("~/Topics.aspx").ToLowerInvariant();

            StringBuilder html = new StringBuilder();
            for (int i = 0; i < links.GetLength(0); i++)
            {
                string url = ResolveUrl(links[i, 1]);
                bool active = (url.ToLowerInvariant() == current);
                html.Append("<a href=\"" + url + "\"" + (active ? " class=\"active\"" : "") + ">" + links[i, 0] + "</a>");
            }
            return html.ToString();
        }
    }
}
