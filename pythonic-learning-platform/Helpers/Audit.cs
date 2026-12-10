using System;
using System.Data.SqlClient;
using System.Web;

namespace Pythonic
{

    public static class Audit
    {
        public static void Log(string action, string detail)
        {
            try
            {
                HttpContext ctx = HttpContext.Current;
                int? adminId = (ctx != null && ctx.Session != null) ? ctx.Session["UserId"] as int? : null;
                if (detail != null && detail.Length > 400) detail = detail.Substring(0, 400);

                Db.Execute(
                    "INSERT INTO AuditLog (AdminId, Action, Detail) VALUES (@a, @x, @d)",
                    new SqlParameter("@a", adminId.HasValue ? (object)adminId.Value : DBNull.Value),
                    new SqlParameter("@x", action),
                    new SqlParameter("@d", detail == null ? (object)DBNull.Value : detail));
            }
            catch (Exception)
            {

            }
        }
    }
}
