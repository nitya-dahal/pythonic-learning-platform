<%@ Page Title="System Reports" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Reports.aspx.cs" Inherits="Pythonic.AdminReports" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section">

        <div class="toolbar">
            <div>
                <h1>System reports</h1>
                <p class="muted">Pick a report to see it here, or download it as a CSV file for Excel.</p>
            </div>
        </div>

        <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

        <div class="filter-row">
            <asp:Label runat="server" AssociatedControlID="ddlReport" Text="Report:"></asp:Label>
            <asp:DropDownList ID="ddlReport" runat="server" CssClass="input" AutoPostBack="true" OnSelectedIndexChanged="ddlReport_SelectedIndexChanged">
                <asp:ListItem Value="Activity" Text="User activity" Selected="True"></asp:ListItem>
                <asp:ListItem Value="Quiz" Text="Quiz performance by lesson"></asp:ListItem>
                <asp:ListItem Value="Usage" Text="Platform usage"></asp:ListItem>
            </asp:DropDownList>
            <asp:Button ID="btnCsv" runat="server" Text="Download CSV" CssClass="btn btn-green btn-sm" OnClick="btnCsv_Click" CausesValidation="false" />
        </div>

        <div class="panel">
            <h3><asp:Label ID="lblTitle" runat="server"></asp:Label></h3>
            <p class="muted small"><asp:Label ID="lblNote" runat="server"></asp:Label></p>
            <asp:Literal ID="litReport" runat="server"></asp:Literal>
        </div>
    </section>
</asp:Content>
