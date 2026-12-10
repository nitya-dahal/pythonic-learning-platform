<%@ Page Title="Syllabus" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Topics.aspx.cs" Inherits="Pythonic.Topics" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section">
        <div class="page-head">
            <h1>Python Fundamentals</h1>
            <p>Pick a lesson to read it, try code in your browser, and test yourself with a quiz.</p>
            <input type="search" id="topicSearch" class="input search-box" placeholder="Search lessons..." aria-label="Search lessons" />
        </div>

        <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert alert-error">
            The syllabus could not be loaded. Please check the database connection.
        </asp:Panel>

        <div class="topic-grid">
            <asp:Repeater ID="rptTopics" runat="server">
                <ItemTemplate>
                    <a href='Topic.aspx?id=<%# Eval("TopicId") %>' class='topic-card<%# Convert.ToInt32(Eval("Done")) > 0 ? " done" : "" %>' data-search='<%#: (Eval("Title") + " " + Eval("Description")).ToLower() %>'>
                        <img class="pixel-icon" src='<%# ResolveUrl("~/Images/pixel/icon" + (Convert.ToInt32(Eval("TopicId")) % 6 + 1) + ".png") %>' alt="" />
                        <h3><%#: Eval("Title") %></h3>
                        <p><%#: Eval("Description") %></p>
                        <div class="chips">
                            <span class="chip"><%# Eval("QCount") %> questions</span>
                            <span class="chip chip-gold">&#9733; <%# FormatRating(Eval("AvgRating")) %></span>
                            <%# DoneChip(Eval("Done")) %>
                            <%# BestChip(Eval("BestPct")) %>
                        </div>
                    </a>
                </ItemTemplate>
            </asp:Repeater>
        </div>

        <p id="noResults" class="notice" style="display:none;">No lessons match your search.</p>
    </section>

    <script src="<%= ResolveUrl("~/Scripts/topics.js") %>"></script>
</asp:Content>
