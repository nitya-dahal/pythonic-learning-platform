using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace Pythonic
{
    public partial class InstructorQuestions : SecurePage
    {
        protected override string RequiredRole
        {
            get { return "Instructor"; }
        }

        private int SelectedTopic
        {
            get
            {
                int id;
                int.TryParse(ddlTopic.SelectedValue, out id);
                return id;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            try
            {

                ddlTopic.DataSource = Db.GetTable("SELECT TopicId, Title FROM Topics ORDER BY SortOrder, TopicId");
                ddlTopic.DataBind();

                int wanted;
                if (int.TryParse(Request.QueryString["topic"], out wanted) && ddlTopic.Items.FindByValue(wanted.ToString()) != null)
                    ddlTopic.SelectedValue = wanted.ToString();

                if (Request.QueryString["saved"] == "1") Util.Show(lblMessage, "Question saved.", true);
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "The syllabus could not be loaded. Please check the database connection.", false);
                return;
            }
            LoadQuestions();
        }

        protected void ddlTopic_SelectedIndexChanged(object sender, EventArgs e)
        {
            lblMessage.Visible = false;
            LoadQuestions();
        }

        private void LoadQuestions()
        {
            int topicId = SelectedTopic;
            lnkAdd.NavigateUrl = "~/Instructor/QuestionEdit.aspx?topic=" + topicId;
            lnkImport.NavigateUrl = "~/Instructor/ImportQuestions.aspx?topic=" + topicId;
            lnkAi.NavigateUrl = "~/Instructor/GenerateQuiz.aspx?topic=" + topicId;

            if (topicId == 0)
            {
                rptQuestions.Visible = false;
                lblEmpty.Visible = true;
                return;
            }

            try
            {
                DataTable table = Db.GetTable(
                    "SELECT q.QuestionId, q.QuestionText, q.CorrectOption, q.Difficulty, q.Source, " +
                    "  CASE q.CorrectOption WHEN 'A' THEN q.OptionA WHEN 'B' THEN q.OptionB WHEN 'C' THEN q.OptionC ELSE q.OptionD END AS CorrectText, " +
                    "  (SELECT COUNT(*) FROM AttemptAnswers aa WHERE aa.QuestionId = q.QuestionId) AS Answered " +
                    "FROM Questions q WHERE q.TopicId = @t ORDER BY q.QuestionId",
                    new SqlParameter("@t", topicId));

                rptQuestions.DataSource = table;
                rptQuestions.DataBind();
                rptQuestions.Visible = (table.Rows.Count > 0);
                lblEmpty.Visible = (table.Rows.Count == 0);
                lblCount.Text = table.Rows.Count + (table.Rows.Count == 1 ? " question" : " questions");
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "The questions could not be loaded. Please check the database connection.", false);
            }
        }

        protected void rptQuestions_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName != "DeleteQuestion") return;

            int questionId;
            if (!int.TryParse(e.CommandArgument.ToString(), out questionId)) return;

            try
            {

                Db.Execute(
                    "SET XACT_ABORT ON; BEGIN TRAN; " +
                    "DELETE FROM AttemptAnswers WHERE QuestionId = @q; " +
                    "DELETE FROM Questions WHERE QuestionId = @q AND TopicId = @t; " +
                    "COMMIT;",
                    new SqlParameter("@q", questionId),
                    new SqlParameter("@t", SelectedTopic));

                Util.Show(lblMessage, "Question deleted.", true);
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "The question could not be deleted. Nothing was changed.", false);
            }
            LoadQuestions();
        }
    }
}
