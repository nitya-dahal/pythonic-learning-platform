using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace Pythonic
{

    public partial class InstructorQuestionEdit : SecurePage
    {
        protected override string RequiredRole
        {
            get { return "Instructor"; }
        }

        private int QuestionId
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
            if (IsPostBack) return;

            try
            {
                ddlTopic.DataSource = Db.GetTable("SELECT TopicId, Title FROM Topics ORDER BY SortOrder, TopicId");
                ddlTopic.DataBind();

                if (QuestionId > 0)
                {

                    DataTable table = Db.GetTable(
                        "SELECT TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation " +
                        "FROM Questions WHERE QuestionId = @id",
                        new SqlParameter("@id", QuestionId));
                    if (table.Rows.Count == 0)
                    {
                        Response.Redirect("~/Instructor/Questions.aspx");
                        return;
                    }

                    DataRow row = table.Rows[0];
                    lblHeading.Text = "Edit question";
                    ddlTopic.SelectedValue = row["TopicId"].ToString();
                    txtQuestion.Text = row["QuestionText"].ToString();
                    txtA.Text = row["OptionA"].ToString();
                    txtB.Text = row["OptionB"].ToString();
                    txtC.Text = row["OptionC"].ToString();
                    txtD.Text = row["OptionD"].ToString();
                    rblCorrect.SelectedValue = row["CorrectOption"].ToString().Trim();
                    ddlDifficulty.SelectedValue = row["Difficulty"].ToString();
                    txtExplanation.Text = row["Explanation"] == DBNull.Value ? "" : row["Explanation"].ToString();
                }
                else
                {

                    lblHeading.Text = "Add question";
                    int wanted;
                    if (int.TryParse(Request.QueryString["topic"], out wanted) && ddlTopic.Items.FindByValue(wanted.ToString()) != null)
                        ddlTopic.SelectedValue = wanted.ToString();
                }
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "The form could not be loaded. Please check the database connection.", false);
                btnSave.Enabled = false;
            }

            string back = "~/Instructor/Questions.aspx?topic=" + ddlTopic.SelectedValue;
            lnkBack.NavigateUrl = back;
            lnkCancel.NavigateUrl = back;
        }

        protected void cvOptions_ServerValidate(object source, ServerValidateEventArgs args)
        {
            HashSet<string> seen = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            string[] options = { txtA.Text.Trim(), txtB.Text.Trim(), txtC.Text.Trim(), txtD.Text.Trim() };

            args.IsValid = true;
            foreach (string option in options)
            {
                if (option.Length > 0 && !seen.Add(option)) args.IsValid = false;
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            int topicId = int.Parse(ddlTopic.SelectedValue);
            string explanation = txtExplanation.Text.Trim();

            try
            {
                if (QuestionId > 0)
                {
                    Db.Execute(
                        "UPDATE Questions SET TopicId = @t, QuestionText = @q, OptionA = @a, OptionB = @b, OptionC = @c, OptionD = @d, " +
                        "CorrectOption = @k, Difficulty = @df, Explanation = @x WHERE QuestionId = @id",
                        Parameters(topicId, explanation, new SqlParameter("@id", QuestionId)));
                }
                else
                {
                    Db.Execute(
                        "INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source) " +
                        "VALUES (@t, @q, @a, @b, @c, @d, @k, @df, @x, 'Manual')",
                        Parameters(topicId, explanation));
                }
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "Sorry, the question could not be saved. Please try again.", false);
                return;
            }

            Response.Redirect("~/Instructor/Questions.aspx?topic=" + topicId + "&saved=1");
        }

        private SqlParameter[] Parameters(int topicId, string explanation, params SqlParameter[] extra)
        {
            List<SqlParameter> list = new List<SqlParameter>();
            list.Add(new SqlParameter("@t", topicId));
            list.Add(new SqlParameter("@q", txtQuestion.Text.Trim()));
            list.Add(new SqlParameter("@a", txtA.Text.Trim()));
            list.Add(new SqlParameter("@b", txtB.Text.Trim()));
            list.Add(new SqlParameter("@c", txtC.Text.Trim()));
            list.Add(new SqlParameter("@d", txtD.Text.Trim()));
            list.Add(new SqlParameter("@k", rblCorrect.SelectedValue));
            list.Add(new SqlParameter("@df", ddlDifficulty.SelectedValue));
            list.Add(new SqlParameter("@x", explanation.Length == 0 ? (object)DBNull.Value : explanation));
            list.AddRange(extra);
            return list.ToArray();
        }
    }
}
