using System;
using System.Data.SqlClient;

namespace Pythonic
{
    public partial class Topics : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            int userId = (Session["UserId"] as int?) ?? 0;

            try
            {

                rptTopics.DataSource = Db.GetTable(
                    "SELECT t.TopicId, t.Title, t.Description, " +
                    "  (SELECT COUNT(*) FROM Questions q WHERE q.TopicId = t.TopicId) AS QCount, " +
                    "  (SELECT AVG(CAST(r.Rating AS float)) FROM Reviews r WHERE r.TopicId = t.TopicId AND r.Status = 'Approved') AS AvgRating, " +
                    "  (SELECT MAX(CAST(a.Score AS float) * 100 / a.TotalQ) FROM QuizAttempts a WHERE a.TopicId = t.TopicId AND a.UserId = @u) AS BestPct, " +
                    "  (SELECT COUNT(*) FROM LessonProgress lp WHERE lp.TopicId = t.TopicId AND lp.UserId = @u) AS Done " +
                    "FROM Topics t ORDER BY t.SortOrder",
                    new SqlParameter("@u", userId));
                rptTopics.DataBind();
            }
            catch (SqlException)
            {
                pnlError.Visible = true;
            }
        }

        protected string FormatRating(object value)
        {
            if (value == null || value == DBNull.Value) return "No ratings yet";
            return Math.Round(Convert.ToDouble(value), 1).ToString("0.0") + " / 5";
        }

        protected string DoneChip(object value)
        {
            if (value == null || value == DBNull.Value || Convert.ToInt32(value) == 0) return "";
            return "<span class=\"chip chip-done\">&#10003; Completed</span>";
        }

        protected string BestChip(object value)
        {
            if (value == null || value == DBNull.Value) return "";
            return "<span class=\"chip chip-plum\">Best: " + Math.Round(Convert.ToDouble(value)) + "%</span>";
        }
    }
}
