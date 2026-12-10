<%@ Page Title="Register" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="Pythonic.Register" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="auth-wrap">
        <div class="auth-card">
            <img runat="server" src="~/Images/pixel-logo-full.png" class="auth-logo" alt="Pythonic" />
            <h1>Create your account</h1>
            <p class="auth-sub">Join Pythonic and start learning Python today.</p>

            <asp:Label ID="lblMessage" runat="server" CssClass="alert alert-error" Visible="false"></asp:Label>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtFullName" Text="Full name"></asp:Label>
                <asp:TextBox ID="txtFullName" runat="server" CssClass="input" MaxLength="100"></asp:TextBox>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtFullName"
                    ErrorMessage="Please enter your full name." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
            </div>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtUsername" Text="Username"></asp:Label>
                <asp:TextBox ID="txtUsername" runat="server" CssClass="input" MaxLength="20"></asp:TextBox>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtUsername"
                    ErrorMessage="Please choose a username." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                <asp:RegularExpressionValidator runat="server" ControlToValidate="txtUsername"
                    ValidationExpression="^[A-Za-z0-9_]{4,20}$"
                    ErrorMessage="4 to 20 characters: letters, numbers or underscore only."
                    CssClass="field-error" Display="Dynamic"></asp:RegularExpressionValidator>
            </div>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtEmail" Text="Email"></asp:Label>
                <asp:TextBox ID="txtEmail" runat="server" CssClass="input" MaxLength="100" TextMode="Email"></asp:TextBox>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail"
                    ErrorMessage="Please enter your email." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                <asp:RegularExpressionValidator runat="server" ControlToValidate="txtEmail"
                    ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                    ErrorMessage="That does not look like a valid email address."
                    CssClass="field-error" Display="Dynamic"></asp:RegularExpressionValidator>
            </div>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtPassword" Text="Password"></asp:Label>
                <asp:TextBox ID="txtPassword" runat="server" CssClass="input" TextMode="Password"></asp:TextBox>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPassword"
                    ErrorMessage="Please enter a password." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                <asp:RegularExpressionValidator runat="server" ControlToValidate="txtPassword"
                    ValidationExpression="^(?=.*[A-Za-z])(?=.*\d).{8,}$"
                    ErrorMessage="At least 8 characters, with letters and numbers."
                    CssClass="field-error" Display="Dynamic"></asp:RegularExpressionValidator>
            </div>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtConfirm" Text="Confirm password"></asp:Label>
                <asp:TextBox ID="txtConfirm" runat="server" CssClass="input" TextMode="Password"></asp:TextBox>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtConfirm"
                    ErrorMessage="Please confirm your password." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                <asp:CompareValidator runat="server" ControlToValidate="txtConfirm" ControlToCompare="txtPassword"
                    ErrorMessage="The two passwords do not match." CssClass="field-error" Display="Dynamic"></asp:CompareValidator>
            </div>

            <asp:Button ID="btnRegister" runat="server" Text="Create account" CssClass="btn btn-primary btn-block" OnClick="btnRegister_Click" />

            <p class="auth-foot">Already have an account? <a runat="server" href="~/Login.aspx">Login</a></p>
        </div>
    </section>
</asp:Content>
