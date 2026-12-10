<%@ Page Title="Login" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="Pythonic.Login" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="auth-wrap">
        <div class="auth-card">
            <img runat="server" src="~/Images/pixel-logo-full.png" class="auth-logo" alt="Pythonic" />
            <h1>Welcome back</h1>
            <p class="auth-sub">Login to continue your learning.</p>

            <asp:Label ID="lblSuccess" runat="server" CssClass="alert alert-success" Visible="false"></asp:Label>
            <asp:Label ID="lblMessage" runat="server" CssClass="alert alert-error" Visible="false"></asp:Label>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtUsername" Text="Username"></asp:Label>
                <asp:TextBox ID="txtUsername" runat="server" CssClass="input" MaxLength="50"></asp:TextBox>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtUsername"
                    ErrorMessage="Please enter your username." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
            </div>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtPassword" Text="Password"></asp:Label>
                <asp:TextBox ID="txtPassword" runat="server" CssClass="input" TextMode="Password"></asp:TextBox>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPassword"
                    ErrorMessage="Please enter your password." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
            </div>

            <asp:Button ID="btnLogin" runat="server" Text="Login" CssClass="btn btn-primary btn-block" OnClick="btnLogin_Click" />

            <p class="auth-foot"><a runat="server" href="~/ForgotPassword.aspx">Forgot your password?</a></p>
            <p class="auth-foot">New here? <a runat="server" href="~/Register.aspx">Create an account</a></p>
        </div>
    </section>
</asp:Content>
