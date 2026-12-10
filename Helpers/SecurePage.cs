using System;
using System.Web;

namespace Pythonic
{

    public abstract class SecurePage : System.Web.UI.Page
    {

        protected virtual string RequiredRole
        {
            get { return null; }
        }

        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);

            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetNoStore();

            string role = Session["Role"] as string;

            if (role == null)
            {

                bool expired = Session.IsNewSession && Request.Cookies["ASP.NET_SessionId"] != null;
                Response.Redirect(expired ? "~/Login.aspx?expired=1" : "~/Login.aspx?needlogin=1");
                return;
            }

            if (!SessionGuard.StillValid(Context))
            {
                Response.Redirect("~/Login.aspx?deactivated=1");
                return;
            }
            role = Session["Role"] as string;

            if (RequiredRole != null && role != RequiredRole)
            {

                Response.Redirect("~/AccessDenied.aspx");
            }
        }
    }
}
