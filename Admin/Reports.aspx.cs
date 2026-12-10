using System;
using System.Data;
using System.Data.SqlClient;
using System.Text;

namespace Pythonic
{

    public partial class AdminReports : SecurePage
    {
        protected override string RequiredRole
        {
            get { return "Admin"; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;
            ShowReport();
        }

        protected void ddlReport_SelectedIndexChanged(object sender, EventArgs e)
        {
            ShowReport();
        }

        private void ShowReport()
        {
            try
            {
                DataTable table = BuildReport(ddlReport.SelectedValue);
                lblTitle.Text = Server.HtmlEncode(ddlReport.SelectedItem.Text);
                lblNote.Text = Server.HtmlEncode(Note(ddlReport.SelectedValue));
                litReport.Text = ToHtml(table);
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "The report could not be built. Please check the database connection.", false);
            }
        }

        private static string Note(string report)
        {
            if (report == "Activity") return "One row per student: how much they have used the platform.";
            if (report == "Quiz") return "One row per lesson. Pass rate counts quizzes scored 50% or more.";
            return "A snapshot of the whole platform right now.";
        }

        private static DataTable BuildReport(string report)
        {
            if (report == "Quiz") return QuizReport();
            if (report == "Usage") return UsageReport();
            return ActivityReport();
        }

        private static DataTable NewTable(params string[] columns)
        {
            DataTable t = new DataTable();
            foreach (string c in columns) t.Columns.Add(c, typeof(string));
            return t;
        }

        private static DataTable ActivityReport()
        {
            DataTable src = Db.GetTable(
                "SELECT u.FullName, u.Username, COUNT(a.AttemptId) AS Quizzes, " +
                "  ISNULL(AVG(CAST(a.Score AS float) * 100 / a.TotalQ), 0) AS AvgPct, MAX(a.TakenAt) AS LastQuiz, " +
                "  (SELECT COUNT(*) FROM Comments c WHERE c.UserId = u.UserId) AS Comments, " +
                "  (SELECT COUNT(*) FROM Reviews r WHERE r.UserId = u.UserId) AS Reviews " +
                "FROM Users u LEFT JOIN QuizAttempts a ON a.UserId = u.UserId " +
                "WHERE u.Role = 'Student' GROUP BY u.UserId, u.FullName, u.Username " +
                "ORDER BY COUNT(a.AttemptId) DESC, u.FullName");

            DataTable t = NewTable("Student", "Username", "Quizzes taken", "Average score", "Last quiz", "Comments", "Reviews");
            foreach (DataRow r in src.Rows)
            {
                int quizzes = Convert.ToInt32(r["Quizzes"]);
                t.Rows.Add(r["FullName"].ToString(), r["Username"].ToString(), quizzes.ToString(),
                    quizzes == 0 ? "-" : Math.Round(Convert.ToDouble(r["AvgPct"])) + "%",
                    r["LastQuiz"] == DBNull.Value ? "-" : Convert.ToDateTime(r["LastQuiz"]).ToString("dd MMM yyyy"),
                    r["Comments"].ToString(), r["Reviews"].ToString());
            }
            return t;
        }

        private static DataTable QuizReport()
        {
            DataTable src = Db.GetTable(
                "SELECT t.Title, (SELECT COUNT(*) FROM Questions q WHERE q.TopicId = t.TopicId) AS Questions, " +
                "  COUNT(a.AttemptId) AS Attempts, " +
                "  ISNULL(AVG(CAST(a.Score AS float) * 100 / a.TotalQ), 0) AS AvgPct, " +
                "  ISNULL(AVG(CASE WHEN a.Score * 2 >= a.TotalQ THEN 100.0 ELSE 0 END), 0) AS PassPct " +
                "FROM Topics t LEFT JOIN QuizAttempts a ON a.TopicId = t.TopicId " +
                "GROUP BY t.TopicId, t.Title, t.SortOrder ORDER BY t.SortOrder, t.TopicId");

            DataTable t2 = NewTable("Lesson", "Questions", "Quizzes taken", "Average score", "Pass rate");
            foreach (DataRow r in src.Rows)
            {
                int attempts = Convert.ToInt32(r["Attempts"]);
                t2.Rows.Add(r["Title"].ToString(), r["Questions"].ToString(), attempts.ToString(),
                    attempts == 0 ? "-" : Math.Round(Convert.ToDouble(r["AvgPct"])) + "%",
                    attempts == 0 ? "-" : Math.Round(Convert.ToDouble(r["PassPct"])) + "%");
            }
            return t2;
        }

        private static DataTable UsageReport()
        {
            DateTime week = DateTime.Today.AddDays(-7);
            DateTime month = DateTime.Today.AddDays(-30);

            DataRow s = Db.GetTable(
                "SELECT (SELECT COUNT(*) FROM Users WHERE Role = 'Student') AS Students, " +
                "  (SELECT COUNT(*) FROM Users WHERE Role = 'Instructor') AS Instructors, " +
                "  (SELECT COUNT(*) FROM Users WHERE Role = 'Admin') AS Admins, " +
                "  (SELECT COUNT(*) FROM Users WHERE IsActive = 0) AS Deactivated, " +
                "  (SELECT COUNT(*) FROM Users WHERE CreatedAt >= @w) AS NewWeek, " +
                "  (SELECT COUNT(*) FROM Users WHERE CreatedAt >= @m) AS NewMonth, " +
                "  (SELECT COUNT(*) FROM Topics) AS Topics, " +
                "  (SELECT COUNT(*) FROM Questions) AS Questions, " +
                "  (SELECT COUNT(*) FROM Questions WHERE Source = 'AI') AS AiQuestions, " +
                "  (SELECT COUNT(*) FROM QuizAttempts) AS Quizzes, " +
                "  (SELECT COUNT(*) FROM QuizAttempts WHERE TakenAt >= @w) AS QuizzesWeek, " +
                "  (SELECT COUNT(*) FROM Comments WHERE Status = 'Pending') AS CPending, " +
                "  (SELECT COUNT(*) FROM Comments WHERE Status = 'Approved') AS CApproved, " +
                "  (SELECT COUNT(*) FROM Comments WHERE Status = 'Removed') AS CRemoved, " +
                "  (SELECT COUNT(*) FROM Reviews WHERE Status = 'Pending') AS RPending, " +
                "  (SELECT COUNT(*) FROM Reviews WHERE Status = 'Approved') AS RApproved, " +
                "  (SELECT COUNT(*) FROM Reviews WHERE Status = 'Removed') AS RRemoved, " +
                "  (SELECT ISNULL(AVG(CAST(Rating AS float)), 0) FROM Reviews WHERE Status = 'Approved') AS AvgRating",
                new SqlParameter("@w", week), new SqlParameter("@m", month)).Rows[0];

            DataTable t = NewTable("Measure", "Value");
            Action<string, object> add = delegate (string name, object value) { t.Rows.Add(name, Convert.ToString(value)); };

            add("Students", s["Students"]);
            add("Instructors", s["Instructors"]);
            add("Admins", s["Admins"]);
            add("Deactivated accounts", s["Deactivated"]);
            add("New accounts, last 7 days", s["NewWeek"]);
            add("New accounts, last 30 days", s["NewMonth"]);
            add("Lessons", s["Topics"]);
            add("Quiz questions", s["Questions"]);
            add("  of which written by AI", s["AiQuestions"]);
            add("Quizzes taken, all time", s["Quizzes"]);
            add("Quizzes taken, last 7 days", s["QuizzesWeek"]);
            add("Comments waiting / approved / removed", s["CPending"] + " / " + s["CApproved"] + " / " + s["CRemoved"]);
            add("Reviews waiting / approved / removed", s["RPending"] + " / " + s["RApproved"] + " / " + s["RRemoved"]);
            double rating = Convert.ToDouble(s["AvgRating"]);
            add("Average approved rating", rating == 0 ? "-" : rating.ToString("0.0") + " / 5");
            return t;
        }

        private static string ToHtml(DataTable t)
        {
            StringBuilder sb = new StringBuilder("<div class=\"table-scroll\"><table class=\"table\"><thead><tr>");
            foreach (DataColumn c in t.Columns) sb.Append("<th>" + System.Web.HttpUtility.HtmlEncode(c.ColumnName) + "</th>");
            sb.Append("</tr></thead><tbody>");
            foreach (DataRow r in t.Rows)
            {
                sb.Append("<tr>");
                foreach (object cell in r.ItemArray) sb.Append("<td>" + System.Web.HttpUtility.HtmlEncode(Convert.ToString(cell)) + "</td>");
                sb.Append("</tr>");
            }
            if (t.Rows.Count == 0) sb.Append("<tr><td colspan=\"" + t.Columns.Count + "\" class=\"muted\">No data yet.</td></tr>");
            sb.Append("</tbody></table></div>");
            return sb.ToString();
        }

        protected void btnCsv_Click(object sender, EventArgs e)
        {
            DataTable t;
            try
            {
                t = BuildReport(ddlReport.SelectedValue);
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "The report could not be built. Please check the database connection.", false);
                return;
            }

            StringBuilder csv = new StringBuilder();
            csv.AppendLine(Line(t.Columns));
            foreach (DataRow r in t.Rows) csv.AppendLine(Line(r.ItemArray));

            Audit.Log("Report exported", ddlReport.SelectedValue + " report as CSV");

            Response.Clear();
            Response.ContentType = "text/csv";
            Response.AddHeader("Content-Disposition", "attachment; filename=pythonic-" + ddlReport.SelectedValue.ToLower() + "-report.csv");
            Response.ContentEncoding = new UTF8Encoding(true);
            Response.Write(csv.ToString());
            Response.End();
        }

        private static string Line(System.Collections.ICollection cells)
        {
            StringBuilder sb = new StringBuilder();
            foreach (object cell in cells)
            {
                string text = (cell is DataColumn) ? ((DataColumn)cell).ColumnName : Convert.ToString(cell);

                if (text.Length > 0 && (text[0] == '-' ? (text.Length > 1 && !char.IsDigit(text[1])) : "=+@".IndexOf(text[0]) >= 0)) text = "'" + text;
                if (sb.Length > 0) sb.Append(',');
                sb.Append('"' + text.Replace("\"", "\"\"") + '"');
            }
            return sb.ToString();
        }
    }
}
