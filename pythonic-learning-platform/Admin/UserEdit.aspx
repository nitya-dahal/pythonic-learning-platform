<%@ Page Title="Add Account" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="UserEdit.aspx.cs" Inherits="Pythonic.AdminUserEdit" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section">

        <div class="toolbar">
            <h1>Add an account</h1>
            <a runat="server" href="~/Admin/Users.aspx" class="btn btn-light">&larr; Back to users</a>
        </div>

        <div class="panel form-panel">
            <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

            <div class="two-col tight">
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtFullName" Text="Full name"></asp:Label>
                    <asp:TextBox ID="txtFullName" runat="server" CssClass="input" MaxLength="100"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtFullName"
                        ErrorMessage="Please enter the full name." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                </div>
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="ddlRole" Text="Role"></asp:Label>
                    <asp:DropDownList ID="ddlRole" runat="server" CssClass="input">
                        <asp:ListItem Value="Instructor" Text="Instructor" Selected="True"></asp:ListItem>
                        <asp:ListItem Value="Student" Text="Student"></asp:ListItem>
                        <asp:ListItem Value="Admin" Text="Admin"></asp:ListItem>
                    </asp:DropDownList>
                </div>
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtUsername" Text="Username"></asp:Label>
                    <asp:TextBox ID="txtUsername" runat="server" CssClass="input" MaxLength="20"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtUsername"
                        ErrorMessage="Please enter a username." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                    <asp:RegularExpressionValidator runat="server" ControlToValidate="txtUsername" ValidationExpression="^[A-Za-z0-9_]{4,20}$"
                        ErrorMessage="4 to 20 letters, numbers or underscores." CssClass="field-error" Display="Dynamic"></asp:RegularExpressionValidator>
                </div>
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtEmail" Text="Email"></asp:Label>
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="input" MaxLength="100"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail"
                        ErrorMessage="Please enter the email." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                    <asp:RegularExpressionValidator runat="server" ControlToValidate="txtEmail" ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                        ErrorMessage="Please enter a valid email address." CssClass="field-error" Display="Dynamic"></asp:RegularExpressionValidator>
                </div>
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtPassword" Text="Temporary password"></asp:Label>
                    <asp:TextBox ID="txtPassword" runat="server" CssClass="input" TextMode="Password" MaxLength="100"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPassword"
                        ErrorMessage="Please enter a password." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                </div>
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtConfirm" Text="Confirm password"></asp:Label>
                    <asp:TextBox ID="txtConfirm" runat="server" CssClass="input" TextMode="Password" MaxLength="100"></asp:TextBox>
                    <asp:CompareValidator runat="server" ControlToValidate="txtConfirm" ControlToCompare="txtPassword"
                        ErrorMessage="The two passwords do not match." CssClass="field-error" Display="Dynamic"></asp:CompareValidator>
                </div>
            </div>
            <p class="muted small">The password needs letters and numbers (minimum length is set in Settings). Tell the person to change it from their profile page after the first login.</p>

            <div class="form-actions">
                <asp:Button ID="btnSave" runat="server" Text="Create account" CssClass="btn btn-primary" OnClick="btnSave_Click" />
                <a runat="server" href="~/Admin/Users.aspx" class="btn btn-light">Cancel</a>
            </div>
        </div>
    </section>
</asp:Content>
