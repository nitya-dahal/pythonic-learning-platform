<%@ Page Title="Manage Syllabus" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Topics.aspx.cs" Inherits="Pythonic.InstructorTopics" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section">

        <div class="toolbar">
            <div>
                <h1>Manage syllabus</h1>
                <p class="muted">Each lesson has its own quiz questions.</p>
            </div>
            <a runat="server" href="~/Instructor/TopicEdit.aspx" class="btn btn-primary">+ Add new lesson</a>
        </div>

        <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

        <div class="panel">
            <asp:Repeater ID="rptTopics" runat="server" OnItemCommand="rptTopics_ItemCommand">
                <HeaderTemplate>
                    <table class="table">
                        <thead><tr><th>#</th><th>Lesson</th><th>Questions</th><th>Content</th><th>Quiz attempts</th><th>Actions</th></tr></thead>
                        <tbody>
                </HeaderTemplate>
                <ItemTemplate>
                    <tr>
                        <td><%# Eval("SortOrder") %></td>
                        <td><strong><%#: Eval("Title") %></strong><br /><span class="muted"><%#: Eval("Description") %></span></td>
                        <td><%# Eval("QCount") %></td>
                        <td><span class='chip <%# Convert.ToInt32(Eval("HasLesson")) == 1 ? "" : "chip-gold" %>'><%# Convert.ToInt32(Eval("HasLesson")) == 1 ? "Ready" : "Empty" %></span></td>
                        <td><%# Eval("Attempts") %></td>
                        <td class="actions">
                            <a class="btn btn-sm btn-light" href='<%# ResolveUrl("~/Instructor/TopicEdit.aspx?id=" + Eval("TopicId")) %>'>Edit</a>
                            <a class="btn btn-sm btn-green" href='<%# ResolveUrl("~/Instructor/Questions.aspx?topic=" + Eval("TopicId")) %>'>Questions</a>
                            <asp:LinkButton runat="server" CommandName="DeleteTopic" CommandArgument='<%# Eval("TopicId") %>'
                                CssClass="btn btn-sm btn-danger" Text="Delete"
                                OnClientClick="return confirm('Delete this lesson? This also deletes its content, questions, comments, reviews and ALL student quiz results for it. This cannot be undone.');"></asp:LinkButton>
                        </td>
                    </tr>
                </ItemTemplate>
                <FooterTemplate></tbody></table></FooterTemplate>
            </asp:Repeater>
            <asp:Label ID="lblEmpty" runat="server" CssClass="muted empty-state" Visible="false" Text="There are no lessons yet. Click &quot;Add new lesson&quot; to create the first one."></asp:Label>
        </div>
    </section>
</asp:Content>
