<%@ Page Title="Manage Users" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Users.aspx.cs" Inherits="Pythonic.AdminUsers" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section">

        <div class="toolbar">
            <div>
                <h1>User accounts</h1>
                <p class="muted">Students register themselves. Instructor and admin accounts are created here.</p>
            </div>
            <div class="toolbar-actions">
                <a runat="server" href="~/Admin/UserEdit.aspx" class="btn btn-primary">+ Add account</a>
            </div>
        </div>

        <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

        <div class="filter-row">
            <asp:TextBox ID="txtSearch" runat="server" CssClass="input" placeholder="Search name, username or email" MaxLength="50"></asp:TextBox>
            <asp:DropDownList ID="ddlRole" runat="server" CssClass="input" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed">
                <asp:ListItem Value="" Text="All roles"></asp:ListItem>
                <asp:ListItem Value="Student" Text="Students"></asp:ListItem>
                <asp:ListItem Value="Instructor" Text="Instructors"></asp:ListItem>
                <asp:ListItem Value="Admin" Text="Admins"></asp:ListItem>
            </asp:DropDownList>
            <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-green btn-sm" OnClick="Filter_Changed" CausesValidation="false" />
            <span class="muted"><asp:Label ID="lblCount" runat="server"></asp:Label></span>
        </div>

        <div class="panel">
            <asp:Repeater ID="rptUsers" runat="server" OnItemCommand="rptUsers_ItemCommand">
                <HeaderTemplate>
                    <table class="table">
                        <thead><tr><th>Name</th><th>Username</th><th>Email</th><th>Role</th><th>Status</th><th>Joined</th><th>Actions</th></tr></thead>
                        <tbody>
                </HeaderTemplate>
                <ItemTemplate>
                    <tr>
                        <td><%#: Eval("FullName") %></td>
                        <td><%#: Eval("Username") %></td>
                        <td><%#: Eval("Email") %></td>
                        <td><span class="chip"><%#: Eval("Role") %></span></td>
                        <td><span class='chip <%# (bool)Eval("IsActive") ? "chip-ok" : "chip-off" %>'><%# (bool)Eval("IsActive") ? "Active" : "Deactivated" %></span></td>
                        <td><%# Eval("CreatedAt", "{0:dd MMM yyyy}") %></td>
                        <td class="actions">
                            <asp:PlaceHolder runat="server" Visible='<%# Eval("Role").ToString() != "Admin" %>'>
                                <asp:LinkButton runat="server" CommandName="Toggle" CommandArgument='<%# Eval("UserId") %>'
                                    CssClass='<%# (bool)Eval("IsActive") ? "btn btn-sm btn-danger" : "btn btn-sm btn-green" %>'
                                    Text='<%# (bool)Eval("IsActive") ? "Deactivate" : "Activate" %>'
                                    OnClientClick="return confirm('Change this account\'s status?');"></asp:LinkButton>
                                <asp:LinkButton runat="server" CssClass="btn btn-sm btn-light" CommandName="Role" CommandArgument='<%# Eval("UserId") %>'
                                    Text='<%# Eval("Role").ToString() == "Student" ? "Make instructor" : "Make student" %>'
                                    OnClientClick="return confirm('Change this account\'s role?');"></asp:LinkButton>
                            </asp:PlaceHolder>
                            <asp:PlaceHolder runat="server" Visible='<%# Eval("Role").ToString() == "Admin" %>'>
                                <span class="muted small">protected</span>
                            </asp:PlaceHolder>
                        </td>
                    </tr>
                </ItemTemplate>
                <FooterTemplate></tbody></table></FooterTemplate>
            </asp:Repeater>
            <asp:Label ID="lblEmpty" runat="server" CssClass="muted empty-state" Visible="false" Text="No accounts match your search."></asp:Label>
        </div>
    </section>
</asp:Content>
