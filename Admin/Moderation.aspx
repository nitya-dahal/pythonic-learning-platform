<%@ Page Title="Moderation" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Moderation.aspx.cs" Inherits="Pythonic.AdminModeration" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section">

        <div class="toolbar">
            <div>
                <h1>Moderation</h1>
                <p class="muted">Gemini checks new posts. Safe ones appear straight away and flagged ones wait here. Removed items are hidden.</p>
            </div>
        </div>

        <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>
        <p class="muted"><asp:Label ID="lblWaiting" runat="server"></asp:Label></p>

        <div class="filter-row">
            <asp:DropDownList ID="ddlType" runat="server" CssClass="input" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed">
                <asp:ListItem Value="Comments" Text="Comments" Selected="True"></asp:ListItem>
                <asp:ListItem Value="Reviews" Text="Reviews"></asp:ListItem>
            </asp:DropDownList>
            <asp:DropDownList ID="ddlStatus" runat="server" CssClass="input" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed">
                <asp:ListItem Value="Pending" Text="Waiting for approval" Selected="True"></asp:ListItem>
                <asp:ListItem Value="Approved" Text="Approved"></asp:ListItem>
                <asp:ListItem Value="Removed" Text="Removed"></asp:ListItem>
                <asp:ListItem Value="All" Text="All"></asp:ListItem>
            </asp:DropDownList>
        </div>

        <div class="panel">
            <asp:Repeater ID="rptComments" runat="server" OnItemCommand="rptItems_ItemCommand">
                <HeaderTemplate><table class="table"><thead><tr><th>Student</th><th>Lesson</th><th>Comment</th><th>Date</th><th>Status</th><th>Action</th></tr></thead><tbody></HeaderTemplate>
                <ItemTemplate>
                    <tr>
                        <td><%#: Eval("FullName") %></td>
                        <td><%#: Eval("Title") %></td>
                        <td class="cell-text"><%#: Eval("Body") %></td>
                        <td><%# Eval("CreatedAt", "{0:dd MMM yyyy}") %></td>
                        <td><span class='chip <%# StatusChip(Eval("Status")) %>'><%#: Eval("Status") %></span><%# FlagNote(Eval("FlagReason")) %></td>
                        <td class="actions">
                            <asp:LinkButton runat="server" CssClass="btn btn-sm btn-green" CommandName="Approve" CommandArgument='<%# Eval("Id") %>' Text="Approve"
                                Visible='<%# Eval("Status").ToString() != "Approved" %>'></asp:LinkButton>
                            <asp:LinkButton runat="server" CommandName="Remove" CommandArgument='<%# Eval("Id") %>' Text="Remove" CssClass="btn btn-sm btn-danger"
                                Visible='<%# Eval("Status").ToString() != "Removed" %>'></asp:LinkButton>
                        </td>
                    </tr>
                </ItemTemplate>
                <FooterTemplate></tbody></table></FooterTemplate>
            </asp:Repeater>

            <asp:Repeater ID="rptReviews" runat="server" OnItemCommand="rptItems_ItemCommand">
                <HeaderTemplate><table class="table"><thead><tr><th>Student</th><th>Lesson</th><th>Rating</th><th>Review</th><th>Date</th><th>Status</th><th>Action</th></tr></thead><tbody></HeaderTemplate>
                <ItemTemplate>
                    <tr>
                        <td><%#: Eval("FullName") %></td>
                        <td><%#: Eval("Title") %></td>
                        <td class="stars"><%# Pythonic.Util.Stars((int)Eval("Rating")) %></td>
                        <td class="cell-text"><%#: Eval("ReviewText") %></td>
                        <td><%# Eval("CreatedAt", "{0:dd MMM yyyy}") %></td>
                        <td><span class='chip <%# StatusChip(Eval("Status")) %>'><%#: Eval("Status") %></span><%# FlagNote(Eval("FlagReason")) %></td>
                        <td class="actions">
                            <asp:LinkButton runat="server" CssClass="btn btn-sm btn-green" CommandName="Approve" CommandArgument='<%# Eval("Id") %>' Text="Approve"
                                Visible='<%# Eval("Status").ToString() != "Approved" %>'></asp:LinkButton>
                            <asp:LinkButton runat="server" CommandName="Remove" CommandArgument='<%# Eval("Id") %>' Text="Remove" CssClass="btn btn-sm btn-danger"
                                Visible='<%# Eval("Status").ToString() != "Removed" %>'></asp:LinkButton>
                        </td>
                    </tr>
                </ItemTemplate>
                <FooterTemplate></tbody></table></FooterTemplate>
            </asp:Repeater>

            <asp:Label ID="lblEmpty" runat="server" CssClass="muted empty-state" Visible="false" Text="Nothing to show here."></asp:Label>
        </div>
    </section>
</asp:Content>
