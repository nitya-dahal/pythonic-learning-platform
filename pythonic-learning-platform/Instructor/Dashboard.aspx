<%@ Page Title="Instructor Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="Pythonic.InstructorDashboard" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section">

        <div class="dash-header">
            <h1>Welcome, <asp:Label ID="lblWelcome" runat="server"></asp:Label></h1>
            <p>Manage the lessons and quizzes, and see how your students are doing.</p>
        </div>

        <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert alert-error">
            The dashboard could not be loaded. Please check the database connection.
        </asp:Panel>

        <div class="stat-row">
            <div class="stat"><strong><asp:Label ID="lblTopics" runat="server" Text="0"></asp:Label></strong><span>Lessons</span></div>
            <div class="stat"><strong><asp:Label ID="lblQuestions" runat="server" Text="0"></asp:Label></strong><span>Questions (<asp:Label ID="lblAiCount" runat="server" Text="0"></asp:Label> by AI)</span></div>
            <div class="stat"><strong><asp:Label ID="lblStudents" runat="server" Text="0"></asp:Label></strong><span>Students</span></div>
            <div class="stat"><strong><asp:Label ID="lblAttempts" runat="server" Text="0"></asp:Label></strong><span>Quizzes taken</span></div>
            <div class="stat"><strong><asp:Label ID="lblAvg" runat="server" Text="0%"></asp:Label></strong><span>Average score</span></div>
        </div>

        <asp:Label ID="lblGemini" runat="server" CssClass="alert alert-demo"></asp:Label>

        <div class="chart-grid">
            <div class="chart-card">
                <h3>Average score by lesson</h3>
                <div class="chart-box"><canvas id="topicChart"></canvas></div>
            </div>
            <div class="panel">
                <h3>Quick actions</h3>
                <a class="revise-item" runat="server" href="~/Instructor/Topics.aspx"><strong>Manage syllabus</strong><span>Add, edit or delete lessons.</span></a>
                <a class="revise-item" runat="server" href="~/Instructor/Questions.aspx"><strong>Manage quiz questions</strong><span>Write, edit or remove questions for each lesson.</span></a>
                <a class="revise-item" runat="server" href="~/Instructor/GenerateQuiz.aspx"><strong>Generate questions with Gemini</strong><span>Let AI draft questions, then review them before saving.</span></a>
                <a class="revise-item" runat="server" href="~/Instructor/Analytics.aspx"><strong>Student analytics</strong><span>See average scores and the questions students find hardest.</span></a>
            </div>
        </div>

        <div class="panel" style="margin-top:1.2rem;">
            <h3>Recent quiz activity</h3>
            <asp:Repeater ID="rptRecent" runat="server">
                <HeaderTemplate><table class="table"><thead><tr><th>Student</th><th>Lesson</th><th>Score</th><th>Date</th></tr></thead><tbody></HeaderTemplate>
                <ItemTemplate>
                    <tr>
                        <td><%#: Eval("FullName") %></td>
                        <td><%#: Eval("Title") %></td>
                        <td><%# Eval("Score") %> / <%# Eval("TotalQ") %></td>
                        <td><%# Eval("TakenAt", "{0:dd MMM yyyy, h:mm tt}") %></td>
                    </tr>
                </ItemTemplate>
                <FooterTemplate></tbody></table></FooterTemplate>
            </asp:Repeater>
            <asp:Label ID="lblNoRecent" runat="server" CssClass="muted empty-state" Visible="false" Text="No quizzes have been taken yet."></asp:Label>
        </div>
    </section>

    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.js"></script>
    <script>
        (function () {
            var canvas = document.getElementById("topicChart");
            if (typeof Chart === "undefined" || !canvas) return;
            if (window.pyChartTheme) pyChartTheme();
            new Chart(canvas, {
                type: "bar",
                data: {
                    labels: <%= ChartLabelsJson %>,
                    datasets: [{
                        label: "Average score %",
                        data: <%= ChartValuesJson %>,
                        backgroundColor: ["#1A4D94", "#9CC3D8", "#D5A25E", "#9A5A36", "#2F73A8"],
                        borderRadius: 6
                    }]
                },
                options: {
                    maintainAspectRatio: false,
                    scales: { y: { min: 0, max: 100, ticks: { callback: function (v) { return v + "%"; } } } },
                    plugins: { legend: { display: false } }
                }
            });
        })();
    </script>
</asp:Content>
