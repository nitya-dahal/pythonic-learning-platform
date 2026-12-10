<%@ Page Title="Quiz" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Quiz.aspx.cs" Inherits="Pythonic.Quiz" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section quiz-page">

        <asp:Panel ID="pnlEmpty" runat="server" Visible="false" CssClass="notice">
            This lesson does not have any quiz questions yet. Please check back soon.
        </asp:Panel>

        <asp:Panel ID="pnlQuiz" runat="server">

            <div id="quizBox" data-seconds="<%= QuizSeconds %>"
                 data-timeup="<%= hfTimeUp.ClientID %>" data-submit="<%= btnSubmit.ClientID %>">

                <div class="quiz-bar">
                    <div>
                        <h1><asp:Label ID="lblTopic" runat="server"></asp:Label> quiz</h1>
                        <span id="progressText" class="muted">0 answered</span>
                    </div>
                    <div class="timer">Time left: <strong id="timerText">--:--</strong></div>
                </div>
                <div class="progress"><div id="progressFill" class="progress-fill"></div></div>

                <asp:Label ID="lblError" runat="server" CssClass="alert alert-error" Visible="false"></asp:Label>
                <asp:HiddenField ID="hfTimeUp" runat="server" Value="0" />

                <asp:Repeater ID="rptQuiz" runat="server" OnItemDataBound="rptQuiz_ItemDataBound">
                    <ItemTemplate>
                        <article class="quiz-q">
                            <p class="q-num">Question <%# Container.ItemIndex + 1 %></p>
                            <h3><%#: Eval("QuestionText") %></h3>
                            <asp:HiddenField ID="hfQid" runat="server" Value='<%# Eval("QuestionId") %>' />
                            <asp:RadioButtonList ID="rblAnswer" runat="server" CssClass="options" RepeatLayout="UnorderedList"></asp:RadioButtonList>
                        </article>
                    </ItemTemplate>
                </asp:Repeater>

                <asp:Button ID="btnSubmit" runat="server" Text="Submit answers" CssClass="btn btn-primary" OnClick="btnSubmit_Click" />
                <a runat="server" href="~/Topics.aspx" class="btn btn-light">Cancel</a>
            </div>
        </asp:Panel>
    </section>

    <script src="<%= ResolveUrl("~/Scripts/quiz.js") %>"></script>
</asp:Content>
