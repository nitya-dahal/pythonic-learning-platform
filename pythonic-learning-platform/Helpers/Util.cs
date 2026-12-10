using System;
using System.Text;

namespace Pythonic
{

    public static class Util
    {

        public static string JsString(string text)
        {
            if (text == null) text = "";
            StringBuilder sb = new StringBuilder("\"");
            foreach (char c in text)
            {
                switch (c)
                {
                    case '\\': sb.Append("\\\\"); break;
                    case '"':  sb.Append("\\\""); break;
                    case '\n': sb.Append("\\n");  break;
                    case '\r': break;
                    case '<':  sb.Append("\\u003c"); break;
                    case '>':  sb.Append("\\u003e"); break;
                    case '&':  sb.Append("\\u0026"); break;
                    default:   sb.Append(c); break;
                }
            }
            sb.Append('"');
            return sb.ToString();
        }

        public static string Stars(int rating)
        {
            if (rating < 0) rating = 0;
            if (rating > 5) rating = 5;
            StringBuilder sb = new StringBuilder();
            for (int i = 1; i <= 5; i++)
            {
                sb.Append(i <= rating ? "&#9733;" : "&#9734;");
            }
            return sb.ToString();
        }

        public static string GetSetting(string key, string defaultValue)
        {
            try
            {
                object value = Db.GetScalar(
                    "SELECT SettingValue FROM Settings WHERE SettingKey = @k",
                    new System.Data.SqlClient.SqlParameter("@k", key));
                if (value != null) return value.ToString();
            }
            catch (Exception)
            {

            }
            return defaultValue;
        }

        public static int GetIntSetting(string key, int defaultValue)
        {
            int n;
            return int.TryParse(GetSetting(key, defaultValue.ToString()), out n) ? n : defaultValue;
        }

        public static void Show(System.Web.UI.WebControls.Label label, string message, bool success)
        {
            label.Text = System.Web.HttpUtility.HtmlEncode(message);
            label.CssClass = success ? "alert alert-success" : "alert alert-error";
            label.Visible = true;
        }
    }
}
