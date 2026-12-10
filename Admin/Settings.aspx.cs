using System;
using System.Data.SqlClient;

namespace Pythonic
{
    public partial class AdminSettings : SecurePage
    {
        protected override string RequiredRole
        {
            get { return "Admin"; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            txtMinPw.Text = Security.MinPasswordLength().ToString();
            txtQuestions.Text = Util.GetIntSetting("QuestionsPerQuiz", 5).ToString();
            chkAuto.Checked = (Util.GetSetting("AutoApproveComments", "0") == "1");
            chkAi.Checked = (Util.GetSetting("AiModeration", "1") == "1") && !chkAuto.Checked;
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            try
            {

                string oldPw = Util.GetSetting("MinPasswordLength", "8");
                string oldQ = Util.GetSetting("QuestionsPerQuiz", "5");
                string oldAuto = Util.GetSetting("AutoApproveComments", "0");
                string oldAi = Util.GetSetting("AiModeration", "1");
                string aiValue = (chkAuto.Checked || !chkAi.Checked) ? "0" : "1";

                Save("MinPasswordLength", int.Parse(txtMinPw.Text.Trim()).ToString());
                Save("QuestionsPerQuiz", int.Parse(txtQuestions.Text.Trim()).ToString());
                Save("AutoApproveComments", chkAuto.Checked ? "1" : "0");
                Save("AiModeration", aiValue);
                Util.Show(lblMessage, "Settings saved.", true);

                System.Text.StringBuilder what = new System.Text.StringBuilder();
                string newPw = int.Parse(txtMinPw.Text.Trim()).ToString();
                string newQ = int.Parse(txtQuestions.Text.Trim()).ToString();
                string newAuto = chkAuto.Checked ? "1" : "0";
                if (oldPw != newPw) what.Append("MinPasswordLength " + oldPw + " to " + newPw + "; ");
                if (oldQ != newQ) what.Append("QuestionsPerQuiz " + oldQ + " to " + newQ + "; ");
                if (oldAuto != newAuto) what.Append("AutoApproveComments " + oldAuto + " to " + newAuto + "; ");
                string newAi = aiValue;
                if (oldAi != newAi) what.Append("AiModeration " + oldAi + " to " + newAi + "; ");
                Audit.Log("Settings changed", what.Length == 0 ? "saved without changes" : what.ToString().TrimEnd(' ', ';'));
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "Sorry, the settings could not be saved. Please try again.", false);
            }
        }

        private static void Save(string key, string value)
        {
            int rows = Db.Execute(
                "UPDATE Settings SET SettingValue = @v WHERE SettingKey = @k",
                new SqlParameter("@v", value), new SqlParameter("@k", key));

            if (rows == 0)
            {
                Db.Execute(
                    "INSERT INTO Settings (SettingKey, SettingValue) VALUES (@k, @v)",
                    new SqlParameter("@k", key), new SqlParameter("@v", value));
            }
        }
    }
}
