using System;

namespace Pythonic
{
    public class Global : System.Web.HttpApplication
    {

        protected void Application_Start(object sender, EventArgs e)
        {
            Seeder.EnsureDefaultAccounts();
        }
    }
}
