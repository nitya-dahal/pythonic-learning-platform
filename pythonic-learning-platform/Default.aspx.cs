using System;

namespace Pythonic
{
    public partial class _Default : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {

            if (IsPostBack) return;

            try
            {

                rptTopics.DataSource = Db.GetTable(
                    "SELECT TopicId, Title, Description FROM Topics ORDER BY SortOrder");
                rptTopics.DataBind();

                lblTopics.Text   = Db.GetScalar("SELECT COUNT(*) FROM Topics").ToString();
                lblLearners.Text = Db.GetScalar("SELECT COUNT(*) FROM Users WHERE Role = 'Student'").ToString();
                lblQuizzes.Text  = Db.GetScalar("SELECT COUNT(*) FROM QuizAttempts").ToString();
            }
            catch (Exception)
            {
                pnlError.Visible = true;
            }
        }
    }
}
