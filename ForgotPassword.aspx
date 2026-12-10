<%@ Page Title="Forgot Password" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ForgotPassword.aspx.cs" Inherits="Pythonic.ForgotPassword" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="auth-wrap">
        <div class="auth-card">
            <h1>Forgot your password?</h1>
            <p class="auth-sub">Enter the email you registered with and we will prepare a reset link.</p>

            <asp:Label ID="lblMessage" runat="server" CssClass="alert alert-success" Visible="false"></asp:Label>

            <asp:Panel ID="pnlDemo" runat="server" Visible="false" CssClass="alert alert-demo">
                <strong>Your reset link is ready.</strong><br />
                <asp:HyperLink ID="lnkReset" runat="server" Text="Open the reset link"></asp:HyperLink>
                (valid for 30 minutes)
            </asp:Panel>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtEmail" Text="Registered email"></asp:Label>
                <asp:TextBox ID="txtEmail" runat="server" CssClass="input" MaxLength="100" TextMode="Email"></asp:TextBox>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail"
                    ErrorMessage="Please enter your email." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                <asp:RegularExpressionValidator runat="server" ControlToValidate="txtEmail"
                    ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                    ErrorMessage="That does not look like a valid email address."
                    CssClass="field-error" Display="Dynamic"></asp:RegularExpressionValidator>
            </div>

            <asp:Button ID="btnSend" runat="server" Text="Get reset link" CssClass="btn btn-primary btn-block" OnClick="btnSend_Click" />

            <p class="auth-foot"><a runat="server" href="~/Login.aspx">Back to login</a></p>
        </div>
    </section>
</asp:Content>
