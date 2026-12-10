<%@ Page Title="Quiz Result" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Result.aspx.cs" Inherits="Pythonic.Result" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section result-page">

        <div class="result-hero">
            <p class="muted"><asp:Label ID="lblTopic" runat="server"></asp:Label></p>
            <h1><asp:Label ID="lblScore" runat="server"></asp:Label></h1>
            <div class="progress big"><div id="divFill" runat="server" class="progress-fill"></div></div>
            <p class="result-msg"><asp:Label ID="lblMessage" runat="server"></asp:Label></p>
            <asp:Label ID="lblUnanswered" runat="server" CssClass="notice" Visible="false"></asp:Label>
            <div class="result-actions">
                <asp:HyperLink ID="lnkRetake" runat="server" CssClass="btn btn-primary" Text="Retake quiz"></asp:HyperLink>
                <asp:HyperLink ID="lnkTopic" runat="server" CssClass="btn btn-green" Text="Review the lesson"></asp:HyperLink>
                <a runat="server" href="~/Student/Dashboard.aspx" class="btn btn-light">My dashboard</a>
            </div>
        </div>

        <h2>Your answers</h2>
        <asp:Repeater ID="rptAnswers" runat="server" OnItemCommand="rptAnswers_ItemCommand">
            <ItemTemplate>
                <article class='answer <%# (bool)Eval("IsCorrect") ? "is-correct" : "is-wrong" %>'>
                    <p class="answer-status"><%# (bool)Eval("IsCorrect") ? "&#10003; Correct" : "&#10007; Not quite" %></p>
                    <h3><%#: Eval("QuestionText") %></h3>
                    <p><strong>Your answer:</strong> <%#: Eval("YourText") %></p>
                    <asp:PlaceHolder runat="server" Visible='<%# !(bool)Eval("IsCorrect") %>'>
                        <p><strong>Correct answer:</strong> <%#: Eval("CorrectText") %></p>
                        <p>
                            <asp:LinkButton runat="server" CssClass="btn btn-sm btn-plum" CommandName="Explain"
                                CommandArgument='<%# Eval("QuestionId") %>' Text="Explain my mistake"></asp:LinkButton>
                        </p>
                        <asp:Label ID="lblAi" runat="server" Visible="false"></asp:Label>
                    </asp:PlaceHolder>
                    <p class="explain"><%#: Eval("Explanation") %></p>
                </article>
            </ItemTemplate>
        </asp:Repeater>
    </section>
</asp:Content>
