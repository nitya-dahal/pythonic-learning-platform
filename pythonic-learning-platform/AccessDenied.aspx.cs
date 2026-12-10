using System;

namespace Pythonic
{
    public partial class AccessDenied : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {

            string role = Session["Role"] as string;
            if (role != null)
            {
                lnkBack.HRef = ResolveUrl(Security.DashboardUrl(role));
            }
        }
    }
}
