using System;
using System.Data;
using System.Data.SqlClient;

namespace Pythonic
{
    public partial class InstructorAnalytics : SecurePage
    {
        protected override string RequiredRole
        {
            get { return "Instructor"; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            try
            {
                ddlTopic.DataSource = Db.GetTable("SELECT TopicId, Title FROM Topics ORDER BY SortOrder, TopicId");
                ddlTopic.DataBind();
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "The syllabus could not be loaded. Please check the database connection.", false);
                pnlData.Visible = false;
                return;
            }
            LoadAnalytics();
        }

        protected void ddlTopic_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadAnalytics();
        }

        private void LoadAnalytics()
        {
            int topicId;
            if (!int.TryParse(ddlTopic.SelectedValue, out topicId))
            {
                pnlData.Visible = false;
                Util.Show(lblMessage, "There are no lessons yet.", false);
                return;
            }

            try
            {
                SqlParameter t = new SqlParameter("@t", topicId);

                DataRow s = Db.GetTable(
                    "SELECT COUNT(*) AS Attempts, COUNT(DISTINCT UserId) AS Students, " +
                    "  ISNULL(AVG(CAST(Score AS float) * 100 / TotalQ), 0) AS AvgPct, " +
                    "  ISNULL(AVG(CASE WHEN Score * 2 >= TotalQ THEN 100.0 ELSE 0 END), 0) AS PassPct " +
                    "FROM QuizAttempts WHERE TopicId = @t AND TotalQ > 0", t).Rows[0];

                int attempts = Convert.ToInt32(s["Attempts"]);
                lblAttempts.Text = attempts.ToString();
                lblStudents.Text = s["Students"].ToString();
                lblAvg.Text = attempts == 0 ? "-" : Math.Round(Convert.ToDouble(s["AvgPct"])) + "%";
                lblPass.Text = attempts == 0 ? "-" : Math.Round(Convert.ToDouble(s["PassPct"])) + "%";

                DataTable qs = Db.GetTable(
                    "SELECT q.QuestionText, COUNT(aa.AnswerId) AS Answered, " +
                    "  SUM(CASE WHEN aa.IsCorrect = 1 THEN 1 ELSE 0 END) AS RightCount " +
                    "FROM Questions q LEFT JOIN AttemptAnswers aa ON aa.QuestionId = q.QuestionId " +
                    "WHERE q.TopicId = @t GROUP BY q.QuestionId, q.QuestionText " +
                    "ORDER BY CASE WHEN COUNT(aa.AnswerId) = 0 THEN 1 ELSE 0 END, " +
                    "  CAST(SUM(CASE WHEN aa.IsCorrect = 1 THEN 1 ELSE 0 END) AS float) / NULLIF(COUNT(aa.AnswerId), 0), q.QuestionId",
                    new SqlParameter("@t", topicId));

                DataTable qView = new DataTable();
                qView.Columns.Add("QuestionText", typeof(string));
                qView.Columns.Add("Pct", typeof(int));
                qView.Columns.Add("Cls", typeof(string));
                qView.Columns.Add("Label", typeof(string));
                foreach (DataRow r in qs.Rows)
                {
                    int answered = Convert.ToInt32(r["Answered"]);
                    int right = r["RightCount"] == DBNull.Value ? 0 : Convert.ToInt32(r["RightCount"]);
                    if (answered == 0)
                    {
                        qView.Rows.Add(r["QuestionText"].ToString(), 0, "", "not answered yet");
                        continue;
                    }
                    int pct = (int)Math.Round(right * 100.0 / answered);
                    qView.Rows.Add(r["QuestionText"].ToString(), pct, pct < 50 ? "weak" : "", pct + "% correct (" + right + "/" + answered + ")");
                }
                rptQuestions.DataSource = qView;
                rptQuestions.DataBind();
                lblNoQuestions.Visible = (qView.Rows.Count == 0);

                DataRow b = Db.GetTable(
                    "SELECT " +
                    "  ISNULL(SUM(CASE WHEN Score * 100.0 / TotalQ < 40 THEN 1 ELSE 0 END), 0) AS B1, " +
                    "  ISNULL(SUM(CASE WHEN Score * 100.0 / TotalQ >= 40 AND Score * 100.0 / TotalQ < 60 THEN 1 ELSE 0 END), 0) AS B2, " +
                    "  ISNULL(SUM(CASE WHEN Score * 100.0 / TotalQ >= 60 AND Score * 100.0 / TotalQ < 80 THEN 1 ELSE 0 END), 0) AS B3, " +
                    "  ISNULL(SUM(CASE WHEN Score * 100.0 / TotalQ >= 80 THEN 1 ELSE 0 END), 0) AS B4 " +
                    "FROM QuizAttempts WHERE TopicId = @t AND TotalQ > 0",
                    new SqlParameter("@t", topicId)).Rows[0];

                string[] names = { "Below 40%", "40 - 59%", "60 - 79%", "80% and above" };
                DataTable bands = new DataTable();
                bands.Columns.Add("Band", typeof(string));
                bands.Columns.Add("Count", typeof(int));
                bands.Columns.Add("Pct", typeof(int));
                for (int i = 0; i < 4; i++)
                {
                    int n = Convert.ToInt32(b["B" + (i + 1)]);
                    bands.Rows.Add(names[i], n, attempts == 0 ? 0 : (int)Math.Round(n * 100.0 / attempts));
                }
                rptBands.DataSource = bands;
                rptBands.DataBind();

                DataTable weak = Db.GetTable(
                    "SELECT TOP 5 u.FullName, COUNT(*) AS Tries, " +
                    "  CAST(ROUND(AVG(CAST(a.Score AS float) * 100 / a.TotalQ), 0) AS int) AS Pct " +
                    "FROM QuizAttempts a JOIN Users u ON u.UserId = a.UserId " +
                    "WHERE a.TopicId = @t AND a.TotalQ > 0 GROUP BY u.UserId, u.FullName " +
                    "HAVING AVG(CAST(a.Score AS float) * 100 / a.TotalQ) < 60 ORDER BY 3, u.FullName",
                    new SqlParameter("@t", topicId));
                rptWeak.DataSource = weak;
                rptWeak.DataBind();
                rptWeak.Visible = (weak.Rows.Count > 0);
                lblNoWeak.Visible = (weak.Rows.Count == 0);
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "The analytics could not be loaded. Please check the database connection.", false);
            }
        }
    }
}
