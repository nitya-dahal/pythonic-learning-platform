using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace Pythonic
{

    public partial class InstructorGenerateQuiz : SecurePage
    {
        protected override string RequiredRole
        {
            get { return "Instructor"; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            pnlSetup.Visible = !Gemini.IsConfigured;
            pnlForm.Visible = Gemini.IsConfigured;

            try
            {
                ddlTopic.DataSource = Db.GetTable("SELECT TopicId, Title FROM Topics ORDER BY SortOrder, TopicId");
                ddlTopic.DataBind();

                int wanted;
                if (int.TryParse(Request.QueryString["topic"], out wanted) && ddlTopic.Items.FindByValue(wanted.ToString()) != null)
                    ddlTopic.SelectedValue = wanted.ToString();
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "The syllabus could not be loaded. Please check the database connection.", false);
            }
        }

        protected void btnGenerate_Click(object sender, EventArgs e)
        {
            lblMessage.Visible = false;

            int topicId, count;
            if (!int.TryParse(ddlTopic.SelectedValue, out topicId) || !int.TryParse(ddlCount.SelectedValue, out count))
            {
                Util.Show(lblMessage, "Please choose a lesson first.", false);
                return;
            }

            try
            {
                DataTable topic = Db.GetTable(
                    "SELECT Title, Description, Content FROM Topics WHERE TopicId = @t",
                    new SqlParameter("@t", topicId));
                if (topic.Rows.Count == 0)
                {
                    Util.Show(lblMessage, "That lesson no longer exists.", false);
                    return;
                }
                DataRow t = topic.Rows[0];

                List<DraftQuestion> draft = Gemini.GenerateQuestions(
                    t["Title"].ToString(),
                    t["Description"].ToString(),
                    t["Content"] == DBNull.Value ? "" : t["Content"].ToString(),
                    count, ddlDifficulty.SelectedValue);

                Session["AiDraft"] = draft;
                Session["AiDraftTopic"] = topicId;
                ShowDraft(draft, topicId);
            }
            catch (GeminiException ex)
            {
                Util.Show(lblMessage, ex.Message, false);
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "The database could not be reached. Please try again.", false);
            }
        }

        private void ShowDraft(List<DraftQuestion> draft, int topicId)
        {
            HashSet<string> existing = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            foreach (DataRow r in Db.GetTable("SELECT QuestionText FROM Questions WHERE TopicId = @t",
                new SqlParameter("@t", topicId)).Rows)
                existing.Add(r["QuestionText"].ToString().Trim());

            DataTable view = new DataTable();
            foreach (string col in new[] { "Question", "OptionA", "OptionB", "OptionC", "OptionD", "Correct", "Difficulty", "Explanation" })
                view.Columns.Add(col, typeof(string));
            view.Columns.Add("Duplicate", typeof(bool));

            foreach (DraftQuestion q in draft)
                view.Rows.Add(q.Question, q.OptionA, q.OptionB, q.OptionC, q.OptionD, q.Correct, q.Difficulty, q.Explanation,
                              existing.Contains(q.Question.Trim()));

            rptDraft.DataSource = view;
            rptDraft.DataBind();
            pnlDraft.Visible = true;
            pnlForm.Visible = false;
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            List<DraftQuestion> draft = Session["AiDraft"] as List<DraftQuestion>;
            int topicId = Session["AiDraftTopic"] is int ? (int)Session["AiDraftTopic"] : 0;

            if (draft == null || topicId == 0)
            {
                pnlDraft.Visible = false;
                pnlForm.Visible = Gemini.IsConfigured;
                Util.Show(lblMessage, "Your draft has expired. Please generate the questions again.", false);
                return;
            }

            int saved = 0;
            try
            {
                foreach (RepeaterItem item in rptDraft.Items)
                {
                    CheckBox keep = (CheckBox)item.FindControl("chkKeep");
                    if (!keep.Checked || item.ItemIndex >= draft.Count) continue;
                    DraftQuestion q = draft[item.ItemIndex];

                    Db.Execute(
                        "INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source) " +
                        "VALUES (@t, @q, @a, @b, @c, @d, @k, @df, @x, 'AI')",
                        new SqlParameter("@t", topicId),
                        new SqlParameter("@q", q.Question),
                        new SqlParameter("@a", q.OptionA),
                        new SqlParameter("@b", q.OptionB),
                        new SqlParameter("@c", q.OptionC),
                        new SqlParameter("@d", q.OptionD),
                        new SqlParameter("@k", q.Correct),
                        new SqlParameter("@df", q.Difficulty),
                        new SqlParameter("@x", string.IsNullOrEmpty(q.Explanation) ? (object)DBNull.Value : q.Explanation));
                    saved++;
                }
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "Sorry, saving stopped part-way (" + saved + " saved). Please check the Questions page.", false);
                return;
            }

            if (saved == 0)
            {
                Util.Show(lblMessage, "Nothing was saved because no question was ticked.", false);
                return;
            }

            Session.Remove("AiDraft");
            Session.Remove("AiDraftTopic");
            Response.Redirect("~/Instructor/Questions.aspx?topic=" + topicId + "&saved=1");
        }

        protected void btnDiscard_Click(object sender, EventArgs e)
        {
            Session.Remove("AiDraft");
            Session.Remove("AiDraftTopic");
            pnlDraft.Visible = false;
            pnlForm.Visible = Gemini.IsConfigured;
            Util.Show(lblMessage, "The draft was discarded.", true);
        }
    }
}
