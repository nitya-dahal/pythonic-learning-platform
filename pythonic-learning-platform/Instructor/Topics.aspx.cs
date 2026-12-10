using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace Pythonic
{
    public partial class InstructorTopics : SecurePage
    {
        protected override string RequiredRole
        {
            get { return "Instructor"; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            if (Request.QueryString["saved"] == "1") Util.Show(lblMessage, "Lesson saved.", true);

            LoadTopics();
        }

        private void LoadTopics()
        {
            try
            {
                DataTable table = Db.GetTable(
                    "SELECT t.TopicId, t.Title, t.Description, t.SortOrder, " +
                    "  (SELECT COUNT(*) FROM Questions q WHERE q.TopicId = t.TopicId) AS QCount, " +
                    "  (SELECT COUNT(*) FROM QuizAttempts a WHERE a.TopicId = t.TopicId) AS Attempts, " +
                    "  CASE WHEN t.Content IS NULL OR LEN(t.Content) = 0 THEN 0 ELSE 1 END AS HasLesson " +
                    "FROM Topics t ORDER BY t.SortOrder, t.TopicId");
                rptTopics.DataSource = table;
                rptTopics.DataBind();
                rptTopics.Visible = (table.Rows.Count > 0);
                lblEmpty.Visible = (table.Rows.Count == 0);
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "The syllabus could not be loaded. Please check the database connection.", false);
            }
        }

        protected void rptTopics_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName != "DeleteTopic") return;

            int topicId;
            if (!int.TryParse(e.CommandArgument.ToString(), out topicId)) return;

            try
            {

                Db.Execute(
                    "SET XACT_ABORT ON; BEGIN TRAN; " +
                    "DELETE FROM QuizAttempts WHERE TopicId = @t; " +
                    "DELETE FROM Topics WHERE TopicId = @t; " +
                    "COMMIT;",
                    new SqlParameter("@t", topicId));

                Util.Show(lblMessage, "Lesson deleted.", true);
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "The lesson could not be deleted. Nothing was changed.", false);
            }
            LoadTopics();
        }
    }
}
