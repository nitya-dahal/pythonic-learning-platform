using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

namespace Pythonic
{

    public partial class StudentDashboard : SecurePage
    {
        protected override string RequiredRole { get { return "Student"; } }

        protected string ScoreLabelsJson = "[]";
        protected string ScoreValuesJson = "[]";
        protected string MasteryLabelsJson = "[]";
        protected string MasteryValuesJson = "[]";

        private int UserId { get { return (int)Session["UserId"]; } }

        protected void Page_Load(object sender, EventArgs e)
        {
            lblWelcome.Text = Server.HtmlEncode(Session["FullName"] as string ?? "");
            if (IsPostBack) return;

            try
            {
                LoadDashboard();
            }
            catch (SqlException)
            {
                pnlError.Visible = true;
            }
        }

        private void LoadDashboard()
        {

            DataTable topics = Db.GetTable(
                "SELECT t.TopicId, t.Title, COUNT(a.AttemptId) AS Attempts, " +
                "  ISNULL(AVG(CAST(a.Score AS float) * 100 / a.TotalQ), 0) AS AvgPct " +
                "FROM Topics t LEFT JOIN QuizAttempts a ON a.TopicId = t.TopicId AND a.UserId = @u " +
                "GROUP BY t.TopicId, t.Title, t.SortOrder ORDER BY t.SortOrder",
                new SqlParameter("@u", UserId));

            DataTable recent = Db.GetTable(
                "SELECT TOP 10 a.AttemptId, t.Title, a.Score, a.TotalQ, a.TakenAt " +
                "FROM QuizAttempts a JOIN Topics t ON t.TopicId = a.TopicId " +
                "WHERE a.UserId = @u ORDER BY a.TakenAt DESC, a.AttemptId DESC",
                new SqlParameter("@u", UserId));

            int totalAttempts = Convert.ToInt32(Db.GetScalar(
                "SELECT COUNT(*) FROM QuizAttempts WHERE UserId = @u", new SqlParameter("@u", UserId)));

            int xp = Convert.ToInt32(Db.GetScalar(
                "SELECT ISNULL(SUM(best), 0) * 10 FROM " +
                "(SELECT MAX(Score) AS best FROM QuizAttempts WHERE UserId = @u GROUP BY TopicId) x",
                new SqlParameter("@u", UserId)));

            int streak = CalculateStreak();

            lblXp.Text = xp.ToString();
            lblStreak.Text = streak.ToString();
            lblAttempts.Text = totalAttempts.ToString();

            bool hasAttempts = (totalAttempts > 0);
            pnlEmpty.Visible = !hasAttempts;
            pnlCharts.Visible = hasAttempts;

            if (hasAttempts)
            {
                double sum = 0;
                foreach (DataRow r in recent.Rows)
                    sum += Convert.ToDouble(r["Score"]) * 100 / Convert.ToDouble(r["TotalQ"]);
                lblAverage.Text = Math.Round(sum / recent.Rows.Count) + "%";

                BuildChartData(topics, recent);
            }

            int totalLessons = topics.Rows.Count;
            int doneLessons = Convert.ToInt32(Db.GetScalar(
                "SELECT COUNT(*) FROM LessonProgress lp JOIN Topics t ON t.TopicId = lp.TopicId WHERE lp.UserId = @u",
                new SqlParameter("@u", UserId)));
            int pct = totalLessons == 0 ? 0 : (int)Math.Round(doneLessons * 100.0 / totalLessons);
            litProgress.Text =
                "<h3>Lesson progress</h3>" +
                "<div class=\"progress\" role=\"progressbar\" aria-valuemin=\"0\" aria-valuemax=\"100\" aria-valuenow=\"" + pct + "\">" +
                "<div class=\"progress-fill\" style=\"width:" + pct + "%\"></div></div>" +
                "<p class=\"muted\">" + doneLessons + " of " + totalLessons + (totalLessons == 1 ? " lesson" : " lessons") +
                " completed (" + pct + "%)" + (doneLessons == totalLessons && totalLessons > 0 ? " &ndash; amazing work!" : "") + "</p>";

            BuildRevisionList(topics);

            int perfect = Convert.ToInt32(Db.GetScalar(
                "SELECT COUNT(*) FROM QuizAttempts WHERE UserId = @u AND Score = TotalQ", new SqlParameter("@u", UserId)));
            int topicsTried = 0;
            foreach (DataRow r in topics.Rows)
                if (Convert.ToInt32(r["Attempts"]) > 0) topicsTried++;

            DataTable badges = new DataTable();
            badges.Columns.Add("Name", typeof(string));
            badges.Columns.Add("Description", typeof(string));
            badges.Columns.Add("Earned", typeof(bool));
            badges.Rows.Add("First Steps",   "Finish your first quiz",           totalAttempts >= 1);
            badges.Rows.Add("Perfect Score", "Score 100% on a quiz",             perfect >= 1);
            badges.Rows.Add("Explorer",      "Try the quiz for every lesson",     topics.Rows.Count > 0 && topicsTried == topics.Rows.Count);
            badges.Rows.Add("On Fire",       "Learn 3 days in a row",            streak >= 3);
            badges.Rows.Add("Quiz Machine",  "Finish 10 quizzes",                totalAttempts >= 10);
            badges.Rows.Add("Top Scholar",   "Earn 150 XP",                      xp >= 150);
            badges.Rows.Add("Finisher",      "Mark every lesson as complete",    totalLessons > 0 && doneLessons == totalLessons);
            rptBadges.DataSource = badges;
            rptBadges.DataBind();

            rptRecent.DataSource = recent;
            rptRecent.DataBind();
            lblNoRecent.Visible = (recent.Rows.Count == 0);
            rptRecent.Visible = (recent.Rows.Count > 0);

            DataTable leaders = Db.GetTable(
                "SELECT TOP 5 u.UserId, u.FullName, SUM(b.best) * 10 AS XP " +
                "FROM (SELECT UserId, TopicId, MAX(Score) AS best FROM QuizAttempts GROUP BY UserId, TopicId) b " +
                "JOIN Users u ON u.UserId = b.UserId " +
                "WHERE u.Role = 'Student' AND u.IsActive = 1 " +
                "GROUP BY u.UserId, u.FullName ORDER BY XP DESC, u.FullName");
            rptLeaders.DataSource = leaders;
            rptLeaders.DataBind();
            lblNoLeaders.Visible = (leaders.Rows.Count == 0);
            rptLeaders.Visible = (leaders.Rows.Count > 0);
        }

        private int CalculateStreak()
        {
            DataTable days = Db.GetTable(
                "SELECT DISTINCT CAST(TakenAt AS date) AS D FROM QuizAttempts WHERE UserId = @u ORDER BY D DESC",
                new SqlParameter("@u", UserId));
            if (days.Rows.Count == 0) return 0;

            DateTime latest = ((DateTime)days.Rows[0]["D"]).Date;
            DateTime expected;
            if (latest == DateTime.Today) expected = DateTime.Today;
            else if (latest == DateTime.Today.AddDays(-1)) expected = DateTime.Today.AddDays(-1);
            else return 0;

            int streak = 0;
            foreach (DataRow row in days.Rows)
            {
                if (((DateTime)row["D"]).Date == expected)
                {
                    streak++;
                    expected = expected.AddDays(-1);
                }
                else break;
            }
            return streak;
        }

        private void BuildChartData(DataTable topics, DataTable recent)
        {

            List<string> labels = new List<string>();
            List<string> values = new List<string>();
            for (int i = recent.Rows.Count - 1; i >= 0; i--)
            {
                DataRow r = recent.Rows[i];
                labels.Add(Util.JsString(Convert.ToDateTime(r["TakenAt"]).ToString("dd MMM")));
                values.Add(Math.Round(Convert.ToDouble(r["Score"]) * 100 / Convert.ToDouble(r["TotalQ"])).ToString());
            }
            ScoreLabelsJson = "[" + string.Join(",", labels.ToArray()) + "]";
            ScoreValuesJson = "[" + string.Join(",", values.ToArray()) + "]";

            List<string> tLabels = new List<string>();
            List<string> tValues = new List<string>();
            foreach (DataRow r in topics.Rows)
            {
                tLabels.Add(Util.JsString(r["Title"].ToString()));
                tValues.Add(Math.Round(Convert.ToDouble(r["AvgPct"])).ToString());
            }
            MasteryLabelsJson = "[" + string.Join(",", tLabels.ToArray()) + "]";
            MasteryValuesJson = "[" + string.Join(",", tValues.ToArray()) + "]";
        }

        private void BuildRevisionList(DataTable topics)
        {
            DataTable list = new DataTable();
            list.Columns.Add("TopicId", typeof(int));
            list.Columns.Add("Title", typeof(string));
            list.Columns.Add("Reason", typeof(string));

            DataRow[] weak = topics.Select("Attempts > 0 AND AvgPct < 70", "AvgPct ASC");
            foreach (DataRow r in weak)
                list.Rows.Add(r["TopicId"], r["Title"], "Your average is " + Math.Round(Convert.ToDouble(r["AvgPct"])) + "%. Review the lesson and retry the quiz.");

            DataRow[] notStarted = topics.Select("Attempts = 0");
            foreach (DataRow r in notStarted)
                list.Rows.Add(r["TopicId"], r["Title"], "Not started yet. Read the lesson and take the quiz.");

            rptRevise.DataSource = list;
            rptRevise.DataBind();
            lblAllGood.Visible = (list.Rows.Count == 0);
        }

        protected bool IsMe(object userId)
        {
            return Convert.ToInt32(userId) == UserId;
        }
    }
}
