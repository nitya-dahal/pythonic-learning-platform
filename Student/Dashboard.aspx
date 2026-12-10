<%@ Page Title="Student Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="Pythonic.StudentDashboard" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section">

        <div class="dash-header with-avatar">
            <a runat="server" href="~/Profile.aspx" title="Change your profile picture"><%= Pythonic.Avatar.Img(Session["UserId"], "avatar-lg") %></a>
            <div>
                <h1>Welcome, <asp:Label ID="lblWelcome" runat="server"></asp:Label></h1>
                <p>Here is how your learning is going.</p>
            </div>
        </div>

        <div class="panel progress-panel">
            <asp:Literal ID="litProgress" runat="server"></asp:Literal>
        </div>

        <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert alert-error">
            Your dashboard could not be loaded. Please check the database connection.
        </asp:Panel>

        <div class="stat-row">
            <div class="stat"><strong><asp:Label ID="lblXp" runat="server" Text="0"></asp:Label></strong><span>XP earned</span></div>
            <div class="stat"><strong><asp:Label ID="lblStreak" runat="server" Text="0"></asp:Label></strong><span>Day streak</span></div>
            <div class="stat"><strong><asp:Label ID="lblAttempts" runat="server" Text="0"></asp:Label></strong><span>Quizzes taken</span></div>
            <div class="stat"><strong><asp:Label ID="lblAverage" runat="server" Text="0%"></asp:Label></strong><span>Recent average</span></div>
        </div>

        <asp:Panel ID="pnlEmpty" runat="server" Visible="false" CssClass="wall">
            <h3>Take your first quiz!</h3>
            <p>Your score history and charts will appear here once you finish a quiz.</p>
            <a runat="server" href="~/Topics.aspx" class="btn btn-primary">Choose a lesson</a>
        </asp:Panel>

        <asp:Panel ID="pnlCharts" runat="server" Visible="false">
            <div class="chart-grid">
                <div class="chart-card">
                    <h3>Score history</h3>
                    <div class="chart-box"><canvas id="scoreChart"></canvas></div>
                </div>
                <div class="chart-card">
                    <h3>Lesson mastery</h3>
                    <div class="chart-box"><canvas id="masteryChart"></canvas></div>
                </div>
            </div>
        </asp:Panel>

        <div class="two-col">

            <div class="panel">
                <h3>Recommended revision</h3>
                <asp:Repeater ID="rptRevise" runat="server">
                    <ItemTemplate>
                        <a class="revise-item" href='<%# ResolveUrl("~/Topic.aspx?id=" + Eval("TopicId")) %>'>
                            <strong><%#: Eval("Title") %></strong>
                            <span><%#: Eval("Reason") %></span>
                        </a>
                    </ItemTemplate>
                </asp:Repeater>
                <asp:Label ID="lblAllGood" runat="server" CssClass="muted empty-state" Visible="false"
                    Text="Nothing to revise right now. Great job!"></asp:Label>
            </div>

            <div class="panel">
                <h3>Badges</h3>
                <div class="badge-grid">
                    <asp:Repeater ID="rptBadges" runat="server">
                        <ItemTemplate>
                            <div class='badge <%# (bool)Eval("Earned") ? "earned" : "locked" %>' title='<%#: Eval("Description") %>'>
                                <span class="badge-icon"><%# (bool)Eval("Earned") ? "&#9733;" : "&#9734;" %></span>
                                <strong><%#: Eval("Name") %></strong>
                                <small><%#: Eval("Description") %></small>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </div>
        </div>

        <div class="two-col">

            <div class="panel">
                <h3>Recent quizzes</h3>
                <asp:Repeater ID="rptRecent" runat="server">
                    <HeaderTemplate><table class="table"><thead><tr><th>Lesson</th><th>Score</th><th>Date</th><th></th></tr></thead><tbody></HeaderTemplate>
                    <ItemTemplate>
                        <tr>
                            <td><%#: Eval("Title") %></td>
                            <td><%# Eval("Score") %> / <%# Eval("TotalQ") %></td>
                            <td><%# Eval("TakenAt", "{0:dd MMM yyyy}") %></td>
                            <td><a href='<%# ResolveUrl("~/Student/Result.aspx?attempt=" + Eval("AttemptId")) %>'>View</a></td>
                        </tr>
                    </ItemTemplate>
                    <FooterTemplate></tbody></table></FooterTemplate>
                </asp:Repeater>
                <asp:Label ID="lblNoRecent" runat="server" CssClass="muted empty-state" Visible="false" Text="No quizzes yet."></asp:Label>
            </div>

            <div class="panel">
                <h3>Leaderboard (top 5 by XP)</h3>
                <asp:Repeater ID="rptLeaders" runat="server">
                    <HeaderTemplate><table class="table"><thead><tr><th>#</th><th>Student</th><th>XP</th></tr></thead><tbody></HeaderTemplate>
                    <ItemTemplate>
                        <tr class='<%# IsMe(Eval("UserId")) ? "me" : "" %>'>
                            <td><%# Container.ItemIndex + 1 %></td>
                            <td><span class="who"><%# Pythonic.Avatar.Img(Eval("UserId"), "avatar-sm") %><%#: Eval("FullName") %></span></td>
                            <td><%# Eval("XP") %></td>
                        </tr>
                    </ItemTemplate>
                    <FooterTemplate></tbody></table></FooterTemplate>
                </asp:Repeater>
                <asp:Label ID="lblNoLeaders" runat="server" CssClass="muted empty-state" Visible="false" Text="No scores yet. Be the first!"></asp:Label>
            </div>
        </div>

        <p class="center-text">
            <a runat="server" href="~/Topics.aspx" class="btn btn-green">Browse the syllabus</a>
            <a runat="server" href="~/Profile.aspx" class="btn btn-light">Edit my profile</a>
        </p>
    </section>

    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.js"></script>
    <script>
        (function () {
            if (typeof Chart === "undefined") return;
            if (window.pyChartTheme) pyChartTheme();

            var scoreCanvas = document.getElementById("scoreChart");
            if (scoreCanvas) {
                new Chart(scoreCanvas, {
                    type: "line",
                    data: {
                        labels: <%= ScoreLabelsJson %>,
                        datasets: [{
                            label: "Score %",
                            data: <%= ScoreValuesJson %>,
                            borderColor: "#1A4D94",
                            backgroundColor: "rgba(154, 188, 171, 0.35)",
                            pointBackgroundColor: "#9A5A36",
                            fill: true,
                            tension: 0.3
                        }]
                    },
                    options: {
                        maintainAspectRatio: false,
                        scales: { y: { min: 0, max: 100, ticks: { callback: function (v) { return v + "%"; } } } },
                        plugins: { legend: { display: false } }
                    }
                });
            }

            var masteryCanvas = document.getElementById("masteryChart");
            if (masteryCanvas) {
                new Chart(masteryCanvas, {
                    type: "radar",
                    data: {
                        labels: <%= MasteryLabelsJson %>,
                        datasets: [{
                            label: "Average score %",
                            data: <%= MasteryValuesJson %>,
                            borderColor: "#2F73A8",
                            backgroundColor: "rgba(143, 92, 100, 0.25)",
                            pointBackgroundColor: "#2F73A8"
                        }]
                    },
                    options: {
                        maintainAspectRatio: false,
                        scales: { r: { min: 0, max: 100, ticks: { stepSize: 25, display: false } } },
                        plugins: { legend: { display: false } }
                    }
                });
            }
        })();
    </script>
</asp:Content>
