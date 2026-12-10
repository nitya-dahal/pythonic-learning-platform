<%@ Page Title="Manage Questions" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Questions.aspx.cs" Inherits="Pythonic.InstructorQuestions" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section">

        <div class="toolbar">
            <div>
                <h1>Manage quiz questions</h1>
                <p class="muted">Students get a random set of these each time they take a quiz.</p>
            </div>
            <div class="toolbar-actions">
                <asp:HyperLink ID="lnkAdd" runat="server" CssClass="btn btn-primary" Text="+ Add question"></asp:HyperLink>
                <asp:HyperLink ID="lnkImport" runat="server" CssClass="btn btn-light" Text="Import CSV"></asp:HyperLink>
                <asp:HyperLink ID="lnkAi" runat="server" CssClass="btn btn-green" Text="Generate with Gemini"></asp:HyperLink>
            </div>
        </div>

        <div class="filter-row">
            <asp:Label runat="server" AssociatedControlID="ddlTopic" Text="Topic:"></asp:Label>
            <asp:DropDownList ID="ddlTopic" runat="server" CssClass="input" AutoPostBack="true"
                DataTextField="Title" DataValueField="TopicId" OnSelectedIndexChanged="ddlTopic_SelectedIndexChanged"></asp:DropDownList>
            <span class="muted"><asp:Label ID="lblCount" runat="server"></asp:Label></span>
        </div>

        <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

        <div class="panel">
            <asp:Repeater ID="rptQuestions" runat="server" OnItemCommand="rptQuestions_ItemCommand">
                <HeaderTemplate>
                    <table class="table">
                        <thead><tr><th>#</th><th>Question</th><th>Correct answer</th><th>Level</th><th>Source</th><th>Answered</th><th>Actions</th></tr></thead>
                        <tbody>
                </HeaderTemplate>
                <ItemTemplate>
                    <tr>
                        <td><%# Container.ItemIndex + 1 %></td>
                        <td><%#: Eval("QuestionText") %></td>
                        <td><strong><%#: Eval("CorrectOption") %></strong> &middot; <%#: Eval("CorrectText") %></td>
                        <td><span class="chip"><%#: Eval("Difficulty") %></span></td>
                        <td><span class='chip <%# Eval("Source").ToString() == "AI" ? "chip-plum" : "" %>'><%#: Eval("Source") %></span></td>
                        <td><%# Eval("Answered") %></td>
                        <td class="actions">
                            <a class="btn btn-sm btn-light" href='<%# ResolveUrl("~/Instructor/QuestionEdit.aspx?id=" + Eval("QuestionId")) %>'>Edit</a>
                            <asp:LinkButton runat="server" CommandName="DeleteQuestion" CommandArgument='<%# Eval("QuestionId") %>'
                                CssClass="btn btn-sm btn-danger" Text="Delete"
                                OnClientClick="return confirm('Delete this question? Any student answers to it will be removed too.');"></asp:LinkButton>
                        </td>
                    </tr>
                </ItemTemplate>
                <FooterTemplate></tbody></table></FooterTemplate>
            </asp:Repeater>
            <asp:Label ID="lblEmpty" runat="server" CssClass="muted empty-state" Visible="false"
                Text="This lesson has no questions yet. Add one yourself, or let Gemini draft some."></asp:Label>
        </div>
    </section>
</asp:Content>
