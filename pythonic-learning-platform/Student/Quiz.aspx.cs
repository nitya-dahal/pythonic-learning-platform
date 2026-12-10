using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Text;
using System.Web.UI.WebControls;

namespace Pythonic
{
    public partial class Quiz : SecurePage
    {
        protected override string RequiredRole { get { return "Student"; } }

        protected int QuizSeconds = 300;

        private int TopicId
        {
            get
            {
                int id;
                int.TryParse(Request.QueryString["id"], out id);
                return id;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack)
            {

                QuizSeconds = Math.Max(rptQuiz.Items.Count, 1) * 60;
                return;
            }

            try
            {
                DataTable topic = Db.GetTable(
                    "SELECT Title FROM Topics WHERE TopicId = @t",
                    new SqlParameter("@t", TopicId));
                if (topic.Rows.Count == 0)
                {
                    Response.Redirect("~/Topics.aspx");
                    return;
                }
                lblTopic.Text = Server.HtmlEncode(topic.Rows[0]["Title"].ToString());

                int howMany = Util.GetIntSetting("QuestionsPerQuiz", 5);

                DataTable questions = Db.GetTable(
                    "SELECT TOP (@n) QuestionId, QuestionText, OptionA, OptionB, OptionC, OptionD " +
                    "FROM Questions WHERE TopicId = @t ORDER BY NEWID()",
                    new SqlParameter("@n", howMany),
                    new SqlParameter("@t", TopicId));

                if (questions.Rows.Count == 0)
                {
                    pnlQuiz.Visible = false;
                    pnlEmpty.Visible = true;
                    return;
                }

                QuizSeconds = questions.Rows.Count * 60;
                rptQuiz.DataSource = questions;
                rptQuiz.DataBind();
            }
            catch (SqlException)
            {
                pnlQuiz.Visible = false;
                pnlEmpty.Visible = true;
            }
        }

        protected void rptQuiz_ItemDataBound(object sender, RepeaterItemEventArgs e)
        {
            if (e.Item.ItemType != ListItemType.Item && e.Item.ItemType != ListItemType.AlternatingItem) return;

            DataRowView row = (DataRowView)e.Item.DataItem;
            RadioButtonList options = (RadioButtonList)e.Item.FindControl("rblAnswer");

            options.Items.Add(new ListItem(row["OptionA"].ToString(), "A"));
            options.Items.Add(new ListItem(row["OptionB"].ToString(), "B"));
            options.Items.Add(new ListItem(row["OptionC"].ToString(), "C"));
            options.Items.Add(new ListItem(row["OptionD"].ToString(), "D"));
        }

        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            bool timeUp = (hfTimeUp.Value == "1");
            int total = rptQuiz.Items.Count;

            int unanswered = 0;
            foreach (RepeaterItem item in rptQuiz.Items)
            {
                RadioButtonList rbl = (RadioButtonList)item.FindControl("rblAnswer");
                if (rbl.SelectedValue == "") unanswered++;
            }
            if (unanswered > 0 && !timeUp)
            {
                lblError.Text = "Please answer all " + total + " questions before submitting (" + unanswered + " left).";
                lblError.Visible = true;
                return;
            }

            int userId = (int)Session["UserId"];
            int score = 0;
            List<string[]> answers = new List<string[]>();

            try
            {

                foreach (RepeaterItem item in rptQuiz.Items)
                {
                    HiddenField hf = (HiddenField)item.FindControl("hfQid");
                    RadioButtonList rbl = (RadioButtonList)item.FindControl("rblAnswer");

                    int questionId;
                    if (!int.TryParse(hf.Value, out questionId)) continue;
                    if (rbl.SelectedValue == "") continue;

                    object correct = Db.GetScalar(
                        "SELECT CorrectOption FROM Questions WHERE QuestionId = @q AND TopicId = @t",
                        new SqlParameter("@q", questionId),
                        new SqlParameter("@t", TopicId));
                    if (correct == null) continue;

                    bool isCorrect = (rbl.SelectedValue == correct.ToString().Trim());
                    if (isCorrect) score++;
                    answers.Add(new string[] { questionId.ToString(), rbl.SelectedValue, isCorrect ? "1" : "0" });
                }

                int attemptId = Convert.ToInt32(Db.GetScalar(
                    "INSERT INTO QuizAttempts (UserId, TopicId, Score, TotalQ) OUTPUT INSERTED.AttemptId VALUES (@u, @t, @s, @n)",
                    new SqlParameter("@u", userId),
                    new SqlParameter("@t", TopicId),
                    new SqlParameter("@s", score),
                    new SqlParameter("@n", total)));

                if (answers.Count > 0)
                {
                    StringBuilder sql = new StringBuilder("INSERT INTO AttemptAnswers (AttemptId, QuestionId, SelectedOption, IsCorrect) VALUES ");
                    List<SqlParameter> ps = new List<SqlParameter>();
                    ps.Add(new SqlParameter("@a", attemptId));

                    for (int i = 0; i < answers.Count; i++)
                    {
                        if (i > 0) sql.Append(", ");
                        sql.Append("(@a, @q" + i + ", @s" + i + ", @c" + i + ")");
                        ps.Add(new SqlParameter("@q" + i, int.Parse(answers[i][0])));
                        ps.Add(new SqlParameter("@s" + i, answers[i][1]));
                        ps.Add(new SqlParameter("@c" + i, answers[i][2] == "1"));
                    }
                    Db.Execute(sql.ToString(), ps.ToArray());
                }

                Response.Redirect("~/Student/Result.aspx?attempt=" + attemptId);
            }
            catch (SqlException)
            {
                lblError.Text = "Sorry, your answers could not be saved. Please try again.";
                lblError.Visible = true;
            }
        }
    }
}
