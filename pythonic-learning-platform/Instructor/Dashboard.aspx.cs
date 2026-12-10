using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

namespace Pythonic
{

    public partial class InstructorDashboard : SecurePage
    {
        protected override string RequiredRole
        {
            get { return "Instructor"; }
        }

        protected string ChartLabelsJson = "[]";
        protected string ChartValuesJson = "[]";

        protected void Page_Load(object sender, EventArgs e)
        {
            lblWelcome.Text = Server.HtmlEncode(Session["FullName"] as string ?? "");
            if (IsPostBack) return;

            if (Gemini.IsConfigured)
            {
                lblGemini.CssClass = "alert alert-success";
                lblGemini.Text = "Gemini AI is set up. You can generate quiz questions.";
            }
            else
            {
                lblGemini.Text = "Gemini AI is not set up yet: add your API key to Web.config to turn on the question generator.";
            }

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

            DataRow s = Db.GetTable(
                "SELECT (SELECT COUNT(*) FROM Topics) AS Topics, " +
                "       (SELECT COUNT(*) FROM Questions) AS Questions, " +
                "       (SELECT COUNT(*) FROM Questions WHERE Source = 'AI') AS AiQuestions, " +
                "       (SELECT COUNT(*) FROM Users WHERE Role = 'Student' AND IsActive = 1) AS Students, " +
                "       (SELECT COUNT(*) FROM QuizAttempts) AS Attempts, " +
                "       (SELECT ISNULL(AVG(CAST(Score AS float) * 100 / TotalQ), 0) FROM QuizAttempts) AS AvgPct").Rows[0];

            lblTopics.Text    = s["Topics"].ToString();
            lblQuestions.Text = s["Questions"].ToString();
            lblAiCount.Text   = s["AiQuestions"].ToString();
            lblStudents.Text  = s["Students"].ToString();
            lblAttempts.Text  = s["Attempts"].ToString();
            lblAvg.Text       = Math.Round(Convert.ToDouble(s["AvgPct"])) + "%";

            DataTable topics = Db.GetTable(
                "SELECT t.Title, ISNULL(AVG(CAST(a.Score AS float) * 100 / a.TotalQ), 0) AS AvgPct " +
                "FROM Topics t LEFT JOIN QuizAttempts a ON a.TopicId = t.TopicId " +
                "GROUP BY t.TopicId, t.Title, t.SortOrder ORDER BY t.SortOrder");

            List<string> labels = new List<string>();
            List<string> values = new List<string>();
            foreach (DataRow r in topics.Rows)
            {
                labels.Add(Util.JsString(r["Title"].ToString()));
                values.Add(Math.Round(Convert.ToDouble(r["AvgPct"])).ToString());
            }
            ChartLabelsJson = "[" + string.Join(",", labels.ToArray()) + "]";
            ChartValuesJson = "[" + string.Join(",", values.ToArray()) + "]";

            DataTable recent = Db.GetTable(
                "SELECT TOP 8 u.FullName, t.Title, a.Score, a.TotalQ, a.TakenAt " +
                "FROM QuizAttempts a " +
                "JOIN Users u ON u.UserId = a.UserId " +
                "JOIN Topics t ON t.TopicId = a.TopicId " +
                "ORDER BY a.TakenAt DESC, a.AttemptId DESC");
            rptRecent.DataSource = recent;
            rptRecent.DataBind();
            rptRecent.Visible = (recent.Rows.Count > 0);
            lblNoRecent.Visible = (recent.Rows.Count == 0);
        }
    }
}
