using System;
using System.Data;
using System.Data.SqlClient;
using System.Web;

namespace Pythonic
{

    public static class SessionGuard
    {

        public const int IdleMinutes = 20;

        public static bool StillValid(HttpContext ctx)
        {

            if (ctx.Items["acct-ok"] != null) return (bool)ctx.Items["acct-ok"];

            int? userId = ctx.Session["UserId"] as int?;
            if (!userId.HasValue) return true;

            bool ok = true;
            try
            {
                DataTable t = Db.GetTable(
                    "SELECT IsActive, Role FROM Users WHERE UserId = @u",
                    new SqlParameter("@u", userId.Value));

                if (t.Rows.Count == 0 || !Convert.ToBoolean(t.Rows[0]["IsActive"]))
                {
                    ok = false;
                    ctx.Session.Clear();
                    ctx.Session.Abandon();
                }
                else
                {
                    ctx.Session["Role"] = t.Rows[0]["Role"].ToString();
                }
            }
            catch (SqlException)
            {

            }

            ctx.Items["acct-ok"] = ok;
            return ok;
        }
    }
}
