<%@ Page Title="Admin Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="Pythonic.AdminDashboard" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section">

        <div class="dash-header">
            <h1>Welcome, <asp:Label ID="lblWelcome" runat="server"></asp:Label></h1>
            <p>Your control room: accounts, moderation, settings and reports.</p>
        </div>

        <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert alert-error">
            The dashboard could not be loaded. Please check the database connection.
        </asp:Panel>

        <asp:Panel ID="pnlPending" runat="server" Visible="false" CssClass="alert alert-demo">
            <asp:Label ID="lblPending" runat="server"></asp:Label>
            <a runat="server" href="~/Admin/Moderation.aspx"><strong>Review now &rarr;</strong></a>
        </asp:Panel>

        <div class="stat-row">
            <div class="stat"><strong><asp:Label ID="lblUsers" runat="server" Text="0"></asp:Label></strong><span>Total users</span></div>
            <div class="stat"><strong><asp:Label ID="lblStudents" runat="server" Text="0"></asp:Label></strong><span>Students</span></div>
            <div class="stat"><strong><asp:Label ID="lblInstructors" runat="server" Text="0"></asp:Label></strong><span>Instructors</span></div>
            <div class="stat"><strong><asp:Label ID="lblPendingCount" runat="server" Text="0"></asp:Label></strong><span>Waiting for moderation</span></div>
            <div class="stat"><strong><asp:Label ID="lblWeek" runat="server" Text="0"></asp:Label></strong><span>Quizzes this week</span></div>
        </div>

        <div class="chart-grid">
            <div class="chart-card">
                <h3>Quizzes taken, last 7 days</h3>
                <div class="chart-box"><canvas id="weekChart"></canvas></div>
            </div>
            <div class="panel">
                <h3>Quick actions</h3>
                <a class="revise-item" runat="server" href="~/Admin/Users.aspx"><strong>Manage user accounts</strong><span>Add accounts, deactivate users, change roles.</span></a>
                <a class="revise-item" runat="server" href="~/Admin/Moderation.aspx"><strong>Moderate comments and reviews</strong><span>Approve or remove what students post.</span></a>
                <a class="revise-item" runat="server" href="~/Admin/Settings.aspx"><strong>Platform settings</strong><span>Password length, quiz size, comment approval.</span></a>
                <a class="revise-item" runat="server" href="~/Admin/Reports.aspx"><strong>System reports</strong><span>User activity, quiz performance and usage, with CSV export.</span></a>
            </div>
        </div>

        <div class="panel" style="margin-top:1.2rem;">
            <h3>Newest accounts</h3>
            <asp:Repeater ID="rptNew" runat="server">
                <HeaderTemplate><table class="table"><thead><tr><th>Name</th><th>Username</th><th>Role</th><th>Joined</th></tr></thead><tbody></HeaderTemplate>
                <ItemTemplate>
                    <tr>
                        <td><%#: Eval("FullName") %></td>
                        <td><%#: Eval("Username") %></td>
                        <td><span class="chip"><%#: Eval("Role") %></span></td>
                        <td><%# Eval("CreatedAt", "{0:dd MMM yyyy, h:mm tt}") %></td>
                    </tr>
                </ItemTemplate>
                <FooterTemplate></tbody></table></FooterTemplate>
            </asp:Repeater>
        </div>
    </section>

    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.js"></script>
    <script>
        (function () {
            var canvas = document.getElementById("weekChart");
            if (typeof Chart === "undefined" || !canvas) return;
            if (window.pyChartTheme) pyChartTheme();
            new Chart(canvas, {
                type: "bar",
                data: {
                    labels: <%= ChartLabelsJson %>,
                    datasets: [{ label: "Quizzes", data: <%= ChartValuesJson %>, backgroundColor: "#1A4D94", borderRadius: 6 }]
                },
                options: {
                    maintainAspectRatio: false,
                    scales: { y: { beginAtZero: true, ticks: { precision: 0 } } },
                    plugins: { legend: { display: false } }
                }
            });
        })();
    </script>
</asp:Content>
