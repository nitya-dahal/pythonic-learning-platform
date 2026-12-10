<%@ Page Title="Audit Log" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="AuditLog.aspx.cs" Inherits="Pythonic.AdminAuditLog" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section">

        <div class="toolbar">
            <div>
                <h1>Audit log</h1>
                <p class="muted">A record of what administrators have done. It shows the latest 200 entries and cannot be edited.</p>
            </div>
        </div>

        <div class="filter-row">
            <asp:Label runat="server" AssociatedControlID="ddlAction" Text="Action:"></asp:Label>
            <asp:DropDownList ID="ddlAction" runat="server" CssClass="input" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed"></asp:DropDownList>
            <span class="muted"><asp:Label ID="lblCount" runat="server"></asp:Label></span>
        </div>

        <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

        <div class="panel">
            <asp:Repeater ID="rptLog" runat="server">
                <HeaderTemplate>
                    <table class="table">
                        <thead><tr><th>When</th><th>Admin</th><th>Action</th><th>Details</th></tr></thead>
                        <tbody>
                </HeaderTemplate>
                <ItemTemplate>
                    <tr>
                        <td><%# Eval("CreatedAt", "{0:dd MMM yyyy, HH:mm}") %></td>
                        <td><%#: Eval("FullName") %></td>
                        <td><span class="chip"><%#: Eval("Action") %></span></td>
                        <td><%#: Eval("Detail") %></td>
                    </tr>
                </ItemTemplate>
                <FooterTemplate></tbody></table></FooterTemplate>
            </asp:Repeater>
            <asp:Label ID="lblEmpty" runat="server" CssClass="muted empty-state" Visible="false" Text="Nothing has been logged yet."></asp:Label>
        </div>
    </section>
</asp:Content>
