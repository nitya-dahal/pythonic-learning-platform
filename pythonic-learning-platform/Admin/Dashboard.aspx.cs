using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

namespace Pythonic
{

    public partial class AdminDashboard : SecurePage
    {
        protected override string RequiredRole
        {
            get { return "Admin"; }
        }

        protected string ChartLabelsJson = "[]";
        protected string ChartValuesJson = "[]";

        protected void Page_Load(object sender, EventArgs e)
        {
            lblWelcome.Text = Server.HtmlEncode(Session["FullName"] as string ?? "");
            if (IsPostBack) return;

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
            DateTime weekAgo = DateTime.Today.AddDays(-6);

            DataRow s = Db.GetTable(
                "SELECT (SELECT COUNT(*) FROM Users) AS Users, " +
                "       (SELECT COUNT(*) FROM Users WHERE Role = 'Student') AS Students, " +
                "       (SELECT COUNT(*) FROM Users WHERE Role = 'Instructor') AS Instructors, " +
                "       (SELECT COUNT(*) FROM Comments WHERE Status = 'Pending') AS PendingComments, " +
                "       (SELECT COUNT(*) FROM Reviews WHERE Status = 'Pending') AS PendingReviews, " +
                "       (SELECT COUNT(*) FROM QuizAttempts WHERE TakenAt >= @w) AS Week",
                new SqlParameter("@w", weekAgo)).Rows[0];

            int pendingComments = Convert.ToInt32(s["PendingComments"]);
            int pendingReviews = Convert.ToInt32(s["PendingReviews"]);

            lblUsers.Text = s["Users"].ToString();
            lblStudents.Text = s["Students"].ToString();
            lblInstructors.Text = s["Instructors"].ToString();
            lblPendingCount.Text = (pendingComments + pendingReviews).ToString();
            lblWeek.Text = s["Week"].ToString();

            if (pendingComments + pendingReviews > 0)
            {
                lblPending.Text = Server.HtmlEncode(pendingComments + (pendingComments == 1 ? " comment and " : " comments and ") +
                                  pendingReviews + (pendingReviews == 1 ? " review are" : " reviews are") + " waiting for approval. ");
                pnlPending.Visible = true;
            }

            DataTable times = Db.GetTable("SELECT TakenAt FROM QuizAttempts WHERE TakenAt >= @w", new SqlParameter("@w", weekAgo));
            int[] perDay = new int[7];
            foreach (DataRow r in times.Rows)
            {
                int index = (int)(((DateTime)r["TakenAt"]).Date - weekAgo).TotalDays;
                if (index >= 0 && index < 7) perDay[index]++;
            }

            List<string> labels = new List<string>();
            List<string> values = new List<string>();
            for (int i = 0; i < 7; i++)
            {
                labels.Add(Util.JsString(weekAgo.AddDays(i).ToString("ddd d")));
                values.Add(perDay[i].ToString());
            }
            ChartLabelsJson = "[" + string.Join(",", labels.ToArray()) + "]";
            ChartValuesJson = "[" + string.Join(",", values.ToArray()) + "]";

            rptNew.DataSource = Db.GetTable(
                "SELECT TOP 6 FullName, Username, Role, CreatedAt FROM Users ORDER BY CreatedAt DESC, UserId DESC");
            rptNew.DataBind();
        }
    }
}
