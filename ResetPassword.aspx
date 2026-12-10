<%@ Page Title="Reset Password" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ResetPassword.aspx.cs" Inherits="Pythonic.ResetPassword" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="auth-wrap">
        <div class="auth-card">
            <h1>Choose a new password</h1>

            <asp:Panel ID="pnlInvalid" runat="server" Visible="false">
                <p class="alert alert-error">This reset link is invalid or has expired.</p>
                <p class="auth-foot"><a runat="server" href="~/ForgotPassword.aspx">Request a new link</a></p>
            </asp:Panel>

            <asp:Panel ID="pnlForm" runat="server">
                <asp:Label ID="lblMessage" runat="server" CssClass="alert alert-error" Visible="false"></asp:Label>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtPassword" Text="New password"></asp:Label>
                    <asp:TextBox ID="txtPassword" runat="server" CssClass="input" TextMode="Password"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPassword"
                        ErrorMessage="Please enter a new password." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                    <asp:RegularExpressionValidator runat="server" ControlToValidate="txtPassword"
                        ValidationExpression="^(?=.*[A-Za-z])(?=.*\d).{8,}$"
                        ErrorMessage="At least 8 characters, with letters and numbers."
                        CssClass="field-error" Display="Dynamic"></asp:RegularExpressionValidator>
                </div>

                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtConfirm" Text="Confirm new password"></asp:Label>
                    <asp:TextBox ID="txtConfirm" runat="server" CssClass="input" TextMode="Password"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtConfirm"
                        ErrorMessage="Please confirm your password." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                    <asp:CompareValidator runat="server" ControlToValidate="txtConfirm" ControlToCompare="txtPassword"
                        ErrorMessage="The two passwords do not match." CssClass="field-error" Display="Dynamic"></asp:CompareValidator>
                </div>

                <asp:Button ID="btnReset" runat="server" Text="Update password" CssClass="btn btn-primary btn-block" OnClick="btnReset_Click" />
            </asp:Panel>
        </div>
    </section>
</asp:Content>
