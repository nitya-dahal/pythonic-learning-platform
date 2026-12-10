<%@ Page Title="Access Denied" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="AccessDenied.aspx.cs" Inherits="Pythonic.AccessDenied" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="auth-wrap">
        <div class="auth-card center">
            <h1>Access denied</h1>
            <p class="auth-sub">Your account does not have permission to open that page.</p>
            <a runat="server" id="lnkBack" href="~/Default.aspx" class="btn btn-green">Back to my dashboard</a>
        </div>
    </section>
</asp:Content>
