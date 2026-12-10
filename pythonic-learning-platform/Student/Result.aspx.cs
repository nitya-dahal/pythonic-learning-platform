using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace Pythonic
{
    public partial class Result : SecurePage
    {
        protected override string RequiredRole { get { return "Student"; } }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            int attemptId;
            int.TryParse(Request.QueryString["attempt"], out attemptId);
            int userId = (int)Session["UserId"];

            try
            {

                DataTable attempt = Db.GetTable(
                    "SELECT a.TopicId, t.Title, a.Score, a.TotalQ " +
                    "FROM QuizAttempts a JOIN Topics t ON t.TopicId = a.TopicId " +
                    "WHERE a.AttemptId = @a AND a.UserId = @u",
                    new SqlParameter("@a", attemptId),
                    new SqlParameter("@u", userId));

                if (attempt.Rows.Count == 0)
                {
                    Response.Redirect("~/Student/Dashboard.aspx");
                    return;
                }

                DataRow row = attempt.Rows[0];
                int score = Convert.ToInt32(row["Score"]);
                int total = Convert.ToInt32(row["TotalQ"]);
                int topicId = Convert.ToInt32(row["TopicId"]);
                int percent = (total == 0) ? 0 : (int)Math.Round(score * 100.0 / total);

                lblTopic.Text = Server.HtmlEncode(row["Title"].ToString());
                lblScore.Text = score + " / " + total + " (" + percent + "%)";
                divFill.Style["width"] = percent + "%";

                if (percent >= 80) lblMessage.Text = "Excellent work! You have a strong grasp of this lesson.";
                else if (percent >= 60) lblMessage.Text = "Good effort! A little revision will get you even higher.";
                else lblMessage.Text = "Keep practising. Review the lesson, then try the quiz again.";

                lnkRetake.NavigateUrl = "~/Student/Quiz.aspx?id=" + topicId;
                lnkTopic.NavigateUrl = "~/Topic.aspx?id=" + topicId;

                DataTable answers = Db.GetTable(
                    "SELECT q.QuestionId, q.QuestionText, aa.IsCorrect, q.Explanation, " +
                    "  CASE aa.SelectedOption WHEN 'A' THEN q.OptionA WHEN 'B' THEN q.OptionB WHEN 'C' THEN q.OptionC ELSE q.OptionD END AS YourText, " +
                    "  CASE q.CorrectOption   WHEN 'A' THEN q.OptionA WHEN 'B' THEN q.OptionB WHEN 'C' THEN q.OptionC ELSE q.OptionD END AS CorrectText " +
                    "FROM AttemptAnswers aa JOIN Questions q ON q.QuestionId = aa.QuestionId " +
                    "WHERE aa.AttemptId = @a ORDER BY aa.AnswerId",
                    new SqlParameter("@a", attemptId));
                rptAnswers.DataSource = answers;
                rptAnswers.DataBind();

                int blank = total - answers.Rows.Count;
                if (blank > 0)
                {
                    lblUnanswered.Text = blank + (blank == 1 ? " question was" : " questions were") + " left unanswered and counted as wrong.";
                    lblUnanswered.Visible = true;
                }
            }
            catch (SqlException)
            {
                lblScore.Text = "Sorry, this result could not be loaded.";
            }
        }

        protected void rptAnswers_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName != "Explain") return;

            Label lblAi = (Label)e.Item.FindControl("lblAi");
            int questionId, attemptId;
            int.TryParse(e.CommandArgument.ToString(), out questionId);
            int.TryParse(Request.QueryString["attempt"], out attemptId);
            int userId = (int)Session["UserId"];

            if (!Gemini.IsConfigured)
            {
                Util.Show(lblAi, "The AI helper is not switched on yet. Ask your instructor to add the Gemini key.", false);
                return;
            }

            int used = Session["AiUsed"] is int ? (int)Session["AiUsed"] : 0;
            if (used >= 20)
            {
                Util.Show(lblAi, "You have used all your AI explanations for this session. Please read the lesson instead.", false);
                return;
            }

            try
            {

                DataTable d = Db.GetTable(
                    "SELECT q.QuestionText, q.OptionA, q.OptionB, q.OptionC, q.OptionD, q.CorrectOption, aa.SelectedOption " +
                    "FROM AttemptAnswers aa " +
                    "JOIN QuizAttempts a ON a.AttemptId = aa.AttemptId " +
                    "JOIN Questions q ON q.QuestionId = aa.QuestionId " +
                    "WHERE aa.AttemptId = @a AND aa.QuestionId = @q AND a.UserId = @u AND aa.IsCorrect = 0",
                    new SqlParameter("@a", attemptId),
                    new SqlParameter("@q", questionId),
                    new SqlParameter("@u", userId));
                if (d.Rows.Count == 0)
                {
                    Util.Show(lblAi, "That answer could not be found.", false);
                    return;
                }

                DataRow r = d.Rows[0];
                Session["AiUsed"] = used + 1;
                string text = Gemini.ExplainMistake(
                    r["QuestionText"].ToString(),
                    new string[] { r["OptionA"].ToString(), r["OptionB"].ToString(), r["OptionC"].ToString(), r["OptionD"].ToString() },
                    r["SelectedOption"].ToString().Trim(),
                    r["CorrectOption"].ToString().Trim());

                lblAi.Text = "<strong>&#10024; Gemini says:</strong> " + Server.HtmlEncode(text).Replace("\n", "<br />");
                lblAi.CssClass = "alert alert-ai";
                lblAi.Visible = true;
            }
            catch (GeminiException ex)
            {
                Util.Show(lblAi, ex.Message, false);
            }
            catch (SqlException)
            {
                Util.Show(lblAi, "Sorry, the explanation could not be loaded.", false);
            }
        }
    }
}
