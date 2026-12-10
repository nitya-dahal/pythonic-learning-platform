<%@ Page Title="Student Analytics" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Analytics.aspx.cs" Inherits="Pythonic.InstructorAnalytics" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section">

        <div class="toolbar">
            <div>
                <h1>Student performance</h1>
                <p class="muted">See how a lesson is going and which questions students find hardest.</p>
            </div>
        </div>

        <div class="filter-row">
            <asp:Label runat="server" AssociatedControlID="ddlTopic" Text="Topic:"></asp:Label>
            <asp:DropDownList ID="ddlTopic" runat="server" CssClass="input" AutoPostBack="true"
                DataTextField="Title" DataValueField="TopicId" OnSelectedIndexChanged="ddlTopic_SelectedIndexChanged"></asp:DropDownList>
        </div>

        <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

        <asp:Panel ID="pnlData" runat="server">
            <div class="stat-row">
                <div class="stat"><strong><asp:Label ID="lblAttempts" runat="server"></asp:Label></strong><span>Quizzes taken</span></div>
                <div class="stat"><strong><asp:Label ID="lblStudents" runat="server"></asp:Label></strong><span>Students</span></div>
                <div class="stat"><strong><asp:Label ID="lblAvg" runat="server"></asp:Label></strong><span>Average score</span></div>
                <div class="stat"><strong><asp:Label ID="lblPass" runat="server"></asp:Label></strong><span>Pass rate (50%+)</span></div>
            </div>

            <div class="two-col">
                <div class="panel">
                    <h3>Hardest questions first</h3>
                    <p class="muted small">Percentage of students who answered each question correctly.</p>
                    <asp:Repeater ID="rptQuestions" runat="server">
                        <ItemTemplate>
                            <div class="bar-row">
                                <p><%#: Eval("QuestionText") %></p>
                                <div class="bar"><div class='bar-fill <%# Eval("Cls") %>' style='width: <%# Eval("Pct") %>%'></div></div>
                                <span class="muted small"><%# Eval("Label") %></span>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:Label ID="lblNoQuestions" runat="server" CssClass="muted empty-state" Visible="false" Text="No questions in this lesson yet."></asp:Label>
                </div>

                <div>
                    <div class="panel">
                        <h3>Score spread</h3>
                        <asp:Repeater ID="rptBands" runat="server">
                            <ItemTemplate>
                                <div class="bar-row">
                                    <p><%#: Eval("Band") %> <span class="muted small">(<%# Eval("Count") %>)</span></p>
                                    <div class="bar"><div class="bar-fill" style='width: <%# Eval("Pct") %>%'></div></div>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>

                    <div class="panel">
                        <h3>Students who may need help</h3>
                        <p class="muted small">Average below 60% on this lesson.</p>
                        <asp:Repeater ID="rptWeak" runat="server">
                            <HeaderTemplate><ul class="plain-list"></HeaderTemplate>
                            <ItemTemplate><li><strong><%#: Eval("FullName") %></strong> &middot; <%# Eval("Pct") %>% over <%# Eval("Tries") %> <%# (int)Eval("Tries") == 1 ? "try" : "tries" %></li></ItemTemplate>
                            <FooterTemplate></ul></FooterTemplate>
                        </asp:Repeater>
                        <asp:Label ID="lblNoWeak" runat="server" CssClass="muted empty-state" Visible="false" Text="Nobody is below 60% right now."></asp:Label>
                    </div>
                </div>
            </div>
        </asp:Panel>
    </section>
</asp:Content>
