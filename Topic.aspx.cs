using System;
using System.Data;
using System.Data.SqlClient;

namespace Pythonic
{
    public partial class Topic : System.Web.UI.Page
    {

        private const string PreviewMarker = "<!--more-->";

        private int TopicId
        {
            get
            {
                int id;
                int.TryParse(Request.QueryString["id"], out id);
                return id;
            }
        }
        private int CurrentUserId { get { return (Session["UserId"] as int?) ?? 0; } }
        private string Role { get { return Session["Role"] as string; } }
        private bool IsStudent { get { return Role == "Student"; } }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            try
            {
                if (!LoadTopic())
                {
                    Response.Redirect("~/Topics.aspx");
                    return;
                }
                LoadComments();
                LoadReviews();
                PrepareForms();
            }
            catch (SqlException)
            {
                lblTitle.Text = "Sorry, this lesson could not be loaded.";
            }
        }

        private bool LoadTopic()
        {
            DataTable table = Db.GetTable(
                "SELECT Title, Description, Content FROM Topics WHERE TopicId = @id",
                new SqlParameter("@id", TopicId));
            if (table.Rows.Count == 0) return false;

            DataRow row = table.Rows[0];
            Title = row["Title"].ToString();
            lblTitle.Text = Server.HtmlEncode(row["Title"].ToString());
            lblDesc.Text = Server.HtmlEncode(row["Description"].ToString());

            string content = (row["Content"] == DBNull.Value) ? "" : row["Content"].ToString();
            int cut = content.IndexOf(PreviewMarker);

            if (Role == null)
            {

                content = (cut >= 0) ? content.Substring(0, cut) : "";
                pnlGuestWall.Visible = true;
            }
            else
            {

                content = content.Replace(PreviewMarker, "");
                pnlPlayground.Visible = true;
            }
            litContent.Text = content;

            pnlQuiz.Visible = IsStudent;
            lnkQuiz.NavigateUrl = "~/Student/Quiz.aspx?id=" + TopicId;
            pnlComplete.Visible = IsStudent;
            if (IsStudent) ShowCompleteState();
            pnlCommentForm.Visible = IsStudent;
            pnlReviewForm.Visible = IsStudent;
            pnlCommentGuest.Visible = (Role == null);
            pnlReviewGuest.Visible = (Role == null);
            return true;
        }

        private bool IsComplete()
        {
            return Convert.ToInt32(Db.GetScalar(
                "SELECT COUNT(*) FROM LessonProgress WHERE UserId = @u AND TopicId = @t",
                new SqlParameter("@u", CurrentUserId), new SqlParameter("@t", TopicId))) > 0;
        }

        private void ShowCompleteState()
        {
            bool done = IsComplete();
            lblComplete.Text = done ? "&#10003; You completed this lesson." : "Finished reading? Tick it off to track your progress.";
            btnComplete.Text = done ? "Undo" : "Mark as complete";
            btnComplete.CssClass = done ? "btn btn-light" : "btn btn-green";
        }

        protected void btnComplete_Click(object sender, EventArgs e)
        {
            if (!IsStudent) return;
            try
            {
                if (IsComplete())
                {
                    Db.Execute("DELETE FROM LessonProgress WHERE UserId = @u AND TopicId = @t",
                        new SqlParameter("@u", CurrentUserId), new SqlParameter("@t", TopicId));
                }
                else
                {

                    Db.Execute("INSERT INTO LessonProgress (UserId, TopicId) SELECT @u, TopicId FROM Topics WHERE TopicId = @t",
                        new SqlParameter("@u", CurrentUserId), new SqlParameter("@t", TopicId));
                }
                ShowCompleteState();
            }
            catch (SqlException)
            {
                lblComplete.Text = "Sorry, your progress could not be saved. Please try again.";
            }
        }

        private void LoadComments()
        {
            DataTable table = Db.GetTable(
                "SELECT c.CommentId, c.UserId, u.FullName, c.Body, c.Status, c.CreatedAt " +
                "FROM Comments c JOIN Users u ON u.UserId = c.UserId " +
                "WHERE c.TopicId = @t AND c.Status <> 'Removed' AND (c.Status = 'Approved' OR c.UserId = @u) " +
                "ORDER BY c.CreatedAt DESC",
                new SqlParameter("@t", TopicId),
                new SqlParameter("@u", CurrentUserId));
            rptComments.DataSource = table;
            rptComments.DataBind();
            lblNoComments.Visible = (table.Rows.Count == 0);
        }

        private void LoadReviews()
        {
            DataTable table = Db.GetTable(
                "SELECT r.UserId, u.FullName, r.Rating, r.ReviewText, r.Status, r.CreatedAt " +
                "FROM Reviews r JOIN Users u ON u.UserId = r.UserId " +
                "WHERE r.TopicId = @t AND r.Status <> 'Removed' AND (r.Status = 'Approved' OR r.UserId = @u) " +
                "ORDER BY r.CreatedAt DESC",
                new SqlParameter("@t", TopicId),
                new SqlParameter("@u", CurrentUserId));
            rptReviews.DataSource = table;
            rptReviews.DataBind();
            lblNoReviews.Visible = (table.Rows.Count == 0);

            DataTable stats = Db.GetTable(
                "SELECT AVG(CAST(Rating AS float)) AS Average, COUNT(*) AS Total FROM Reviews WHERE TopicId = @t AND Status = 'Approved'",
                new SqlParameter("@t", TopicId));
            int total = Convert.ToInt32(stats.Rows[0]["Total"]);
            if (total == 0)
            {
                lblRatingSummary.Text = "No ratings yet";
            }
            else
            {
                double avg = Math.Round(Convert.ToDouble(stats.Rows[0]["Average"]), 1);
                lblRatingSummary.Text = "<span class=\"stars\">" + Util.Stars((int)Math.Round(avg)) + "</span> " +
                                        avg.ToString("0.0") + " / 5 (" + total + (total == 1 ? " review)" : " reviews)");
            }
        }

        private void PrepareForms()
        {
            if (!IsStudent) return;

            DataTable mine = Db.GetTable(
                "SELECT Rating, ReviewText FROM Reviews WHERE TopicId = @t AND UserId = @u",
                new SqlParameter("@t", TopicId),
                new SqlParameter("@u", CurrentUserId));
            if (mine.Rows.Count == 1)
            {
                ddlRating.SelectedValue = mine.Rows[0]["Rating"].ToString();
                txtReview.Text = mine.Rows[0]["ReviewText"] == DBNull.Value ? "" : mine.Rows[0]["ReviewText"].ToString();
                btnReview.Text = "Update review";
                btnDeleteReview.Visible = true;
            }
        }

        protected void btnComment_Click(object sender, EventArgs e)
        {
            if (!IsStudent || !Page.IsValid) return;

            string body = txtComment.Text.Trim();
            if (body.Length == 0) return;
            if (body.Length > 500)
            {
                ShowMessage(lblCommentMsg, "Comments can be at most 500 characters.", false);
                return;
            }

            string reason;
            string status = AutoModerator.Decide(body, out reason);

            Db.Execute(
                "INSERT INTO Comments (TopicId, UserId, Body, Status, FlagReason) VALUES (@t, @u, @b, @s, @f)",
                new SqlParameter("@t", TopicId),
                new SqlParameter("@u", CurrentUserId),
                new SqlParameter("@b", body),
                new SqlParameter("@s", status),
                new SqlParameter("@f", (object)reason ?? DBNull.Value));

            txtComment.Text = "";
            ShowMessage(lblCommentMsg, PostedMessage("comment", status, reason), true);
            LoadComments();
        }

        protected void rptComments_ItemCommand(object source, System.Web.UI.WebControls.RepeaterCommandEventArgs e)
        {
            if (!IsStudent || e.CommandName != "DeleteComment") return;

            int commentId;
            if (int.TryParse(e.CommandArgument.ToString(), out commentId))
            {

                Db.Execute(
                    "DELETE FROM Comments WHERE CommentId = @c AND UserId = @u AND TopicId = @t",
                    new SqlParameter("@c", commentId),
                    new SqlParameter("@u", CurrentUserId),
                    new SqlParameter("@t", TopicId));
            }
            LoadComments();
        }

        protected void btnReview_Click(object sender, EventArgs e)
        {
            if (!IsStudent || !Page.IsValid) return;

            string text = txtReview.Text.Trim();
            if (text.Length > 500)
            {
                ShowMessage(lblReviewMsg, "Reviews can be at most 500 characters.", false);
                return;
            }

            int rating = int.Parse(ddlRating.SelectedValue);
            string reason;
            string status = AutoModerator.Decide(text, out reason);

            int existing = (int)Db.GetScalar(
                "SELECT COUNT(*) FROM Reviews WHERE TopicId = @t AND UserId = @u",
                new SqlParameter("@t", TopicId),
                new SqlParameter("@u", CurrentUserId));

            if (existing > 0)
            {

                Db.Execute(
                    "UPDATE Reviews SET Rating = @r, ReviewText = @x, Status = @s, FlagReason = @f, CreatedAt = GETDATE() WHERE TopicId = @t AND UserId = @u",
                    new SqlParameter("@r", rating),
                    new SqlParameter("@x", text),
                    new SqlParameter("@s", status),
                    new SqlParameter("@f", (object)reason ?? DBNull.Value),
                    new SqlParameter("@t", TopicId),
                    new SqlParameter("@u", CurrentUserId));
            }
            else
            {

                Db.Execute(
                    "INSERT INTO Reviews (TopicId, UserId, Rating, ReviewText, Status, FlagReason) VALUES (@t, @u, @r, @x, @s, @f)",
                    new SqlParameter("@t", TopicId),
                    new SqlParameter("@u", CurrentUserId),
                    new SqlParameter("@r", rating),
                    new SqlParameter("@x", text),
                    new SqlParameter("@s", status),
                    new SqlParameter("@f", (object)reason ?? DBNull.Value));
            }

            btnReview.Text = "Update review";
            btnDeleteReview.Visible = true;
            ShowMessage(lblReviewMsg, PostedMessage("review", status, reason), true);
            LoadReviews();
        }

        protected void btnDeleteReview_Click(object sender, EventArgs e)
        {
            if (!IsStudent) return;

            Db.Execute(
                "DELETE FROM Reviews WHERE TopicId = @t AND UserId = @u",
                new SqlParameter("@t", TopicId),
                new SqlParameter("@u", CurrentUserId));

            ddlRating.SelectedValue = "5";
            txtReview.Text = "";
            btnReview.Text = "Save review";
            btnDeleteReview.Visible = false;
            ShowMessage(lblReviewMsg, "Your review was deleted.", true);
            LoadReviews();
        }

        private static string PostedMessage(string kind, string status, string reason)
        {
            if (status == "Approved") return kind == "comment" ? "Comment posted." : "Review saved.";
            if (!string.IsNullOrEmpty(reason) && reason != "AI check unavailable")
                return "Your " + kind + " was flagged by the automatic check and is waiting for an admin to review it.";
            return "Thanks! Your " + kind + " will appear once it is approved.";
        }

        protected bool IsMine(object userId)
        {
            return Convert.ToInt32(userId) == CurrentUserId && CurrentUserId != 0;
        }

        protected string Stars(object rating)
        {
            return Util.Stars(Convert.ToInt32(rating));
        }

        private void ShowMessage(System.Web.UI.WebControls.Label label, string message, bool success)
        {
            label.Text = Server.HtmlEncode(message);
            label.CssClass = success ? "alert alert-success" : "alert alert-error";
            label.Visible = true;
        }
    }
}
