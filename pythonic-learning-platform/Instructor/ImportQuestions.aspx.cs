using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Text;
using System.Web;

namespace Pythonic
{

    public partial class InstructorImportQuestions : SecurePage
    {
        private const int MaxBytes = 200 * 1024;
        private const int MaxRows = 200;

        protected override string RequiredRole { get { return "Instructor"; } }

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
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "The lessons could not be loaded. Please check the database connection.", false);
                btnImport.Enabled = false;
            }
        }

        protected void btnTemplate_Click(object sender, EventArgs e)
        {
            StringBuilder csv = new StringBuilder();
            csv.AppendLine("Question,OptionA,OptionB,OptionC,OptionD,Correct,Difficulty,Explanation");
            csv.AppendLine("Which keyword defines a function in Python?,def,func,function,lambda,A,Easy,\"def is short for define, and it starts every function.\"");
            csv.AppendLine("What is len([1, 2, 3])?,2,3,4,Error,B,Easy,A list with three items has length 3.");

            Response.Clear();
            Response.ContentType = "text/csv";
            Response.AddHeader("Content-Disposition", "attachment; filename=pythonic-questions-template.csv");
            Response.ContentEncoding = new UTF8Encoding(true);
            Response.Write(csv.ToString());
            Response.End();
        }

        protected void btnImport_Click(object sender, EventArgs e)
        {
            litReport.Text = "";
            lblMessage.Visible = false;

            int topicId;
            if (!int.TryParse(ddlTopic.SelectedValue, out topicId))
            {
                Util.Show(lblMessage, "Please choose a lesson first.", false);
                return;
            }

            HttpPostedFile file = fuCsv.PostedFile;
            if (file == null || file.ContentLength == 0) { Util.Show(lblMessage, "Please choose a CSV file first.", false); return; }
            if (file.ContentLength > MaxBytes) { Util.Show(lblMessage, "That file is too big. The limit is 200 KB.", false); return; }
            if (!(file.FileName ?? "").ToLowerInvariant().EndsWith(".csv")) { Util.Show(lblMessage, "Please upload a file that ends in .csv.", false); return; }

            string text;
            using (StreamReader reader = new StreamReader(file.InputStream, Encoding.UTF8, true))
                text = reader.ReadToEnd();
            if (text.Length > 0 && text[0] == '﻿') text = text.Substring(1);

            List<List<string>> rows = ParseCsv(text);

            if (rows.Count > 0 && rows[0].Count > 0 && rows[0][0].Trim().Equals("Question", StringComparison.OrdinalIgnoreCase))
                rows.RemoveAt(0);

            if (rows.Count == 0) { Util.Show(lblMessage, "The file has no question rows.", false); return; }
            if (rows.Count > MaxRows) { Util.Show(lblMessage, "Too many rows. Please import at most " + MaxRows + " at a time.", false); return; }

            int imported = 0;
            StringBuilder skipped = new StringBuilder();
            int skippedCount = 0;

            try
            {

                HashSet<string> existing = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                foreach (DataRow r in Db.GetTable("SELECT QuestionText FROM Questions WHERE TopicId = @t", new SqlParameter("@t", topicId)).Rows)
                    existing.Add(r["QuestionText"].ToString().Trim());

                for (int i = 0; i < rows.Count; i++)
                {
                    int line = i + 1;
                    string problem = Check(rows[i], existing);
                    if (problem != null)
                    {
                        skippedCount++;
                        skipped.Append("<tr><td>" + line + "</td><td>" + HttpUtility.HtmlEncode(Shorten(rows[i].Count > 0 ? rows[i][0] : "")) +
                                       "</td><td>" + HttpUtility.HtmlEncode(problem) + "</td></tr>");
                        continue;
                    }

                    List<string> c = rows[i];
                    string explanation = c.Count > 7 ? c[7].Trim() : "";
                    string difficulty = NormaliseDifficulty(c.Count > 6 ? c[6] : "");

                    Db.Execute(
                        "INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source) " +
                        "VALUES (@t, @q, @a, @b, @c, @d, @k, @df, @x, 'Manual')",
                        new SqlParameter("@t", topicId),
                        new SqlParameter("@q", c[0].Trim()),
                        new SqlParameter("@a", c[1].Trim()),
                        new SqlParameter("@b", c[2].Trim()),
                        new SqlParameter("@c", c[3].Trim()),
                        new SqlParameter("@d", c[4].Trim()),
                        new SqlParameter("@k", c[5].Trim().ToUpperInvariant()),
                        new SqlParameter("@df", difficulty),
                        new SqlParameter("@x", explanation.Length == 0 ? (object)DBNull.Value : explanation));
                    existing.Add(c[0].Trim());
                    imported++;
                }
            }
            catch (SqlException)
            {
                Util.Show(lblMessage, "The database could not be reached. " + imported + " question(s) were saved before the problem.", false);
                return;
            }

            Util.Show(lblMessage, imported + " question" + (imported == 1 ? "" : "s") + " imported" +
                      (skippedCount > 0 ? ", " + skippedCount + " skipped." : "."), imported > 0);

            if (skippedCount > 0)
            {
                litReport.Text = "<h3 class=\"spaced\">Skipped rows</h3><div class=\"table-wrap\"><table class=\"table\"><thead><tr><th>Row</th><th>Question</th><th>Why it was skipped</th></tr></thead><tbody>" +
                                 skipped + "</tbody></table></div>";
            }
        }

        private static string Check(List<string> c, HashSet<string> existing)
        {
            if (c.Count < 6) return "Not enough columns (need at least Question, four options and Correct).";

            string q = c[0].Trim();
            if (q.Length == 0) return "The question is empty.";
            if (q.Length > 500) return "The question is longer than 500 characters.";

            string[] options = { c[1].Trim(), c[2].Trim(), c[3].Trim(), c[4].Trim() };
            HashSet<string> seen = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            for (int i = 0; i < 4; i++)
            {
                if (options[i].Length == 0) return "Option " + "ABCD"[i] + " is empty.";
                if (options[i].Length > 200) return "Option " + "ABCD"[i] + " is longer than 200 characters.";
                if (!seen.Add(options[i])) return "Two options are the same.";
            }

            string correct = c[5].Trim().ToUpperInvariant();
            if (correct != "A" && correct != "B" && correct != "C" && correct != "D") return "Correct must be A, B, C or D.";

            string diff = c.Count > 6 ? c[6].Trim() : "";
            if (diff.Length > 0 && NormaliseDifficulty(diff) == null) return "Difficulty must be Easy, Medium or Hard.";

            if (c.Count > 7 && c[7].Trim().Length > 500) return "The explanation is longer than 500 characters.";

            if (existing.Contains(q)) return "This question already exists in the lesson.";
            return null;
        }

        private static string NormaliseDifficulty(string value)
        {
            string v = (value ?? "").Trim().ToLowerInvariant();
            if (v.Length == 0) return "Medium";
            if (v == "easy") return "Easy";
            if (v == "medium") return "Medium";
            if (v == "hard") return "Hard";
            return null;
        }

        private static string Shorten(string s)
        {
            s = (s ?? "").Trim();
            return s.Length > 60 ? s.Substring(0, 60) + "..." : s;
        }

        private static List<List<string>> ParseCsv(string text)
        {
            List<List<string>> rows = new List<List<string>>();
            List<string> row = new List<string>();
            StringBuilder cell = new StringBuilder();
            bool quoted = false;

            for (int i = 0; i < text.Length; i++)
            {
                char ch = text[i];
                if (quoted)
                {
                    if (ch == '"')
                    {
                        if (i + 1 < text.Length && text[i + 1] == '"') { cell.Append('"'); i++; }
                        else quoted = false;
                    }
                    else cell.Append(ch);
                }
                else if (ch == '"' && cell.Length == 0) quoted = true;
                else if (ch == ',') { row.Add(cell.ToString()); cell.Length = 0; }
                else if (ch == '\r') { }
                else if (ch == '\n') { row.Add(cell.ToString()); cell.Length = 0; AddRow(rows, row); row = new List<string>(); }
                else cell.Append(ch);
            }
            row.Add(cell.ToString());
            AddRow(rows, row);
            return rows;
        }

        private static void AddRow(List<List<string>> rows, List<string> row)
        {
            bool blank = true;
            foreach (string c in row) if (c.Trim().Length > 0) blank = false;
            if (!blank) rows.Add(row);
        }
    }
}
