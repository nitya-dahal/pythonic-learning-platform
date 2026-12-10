<%@ Page Title="My Profile" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Profile.aspx.cs" Inherits="Pythonic.UserProfile" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section">
        <div class="page-head">
            <h1>My profile</h1>
            <p>Signed in as <strong><asp:Label ID="lblUsername" runat="server"></asp:Label></strong>
               (<asp:Label ID="lblRole" runat="server"></asp:Label>)</p>
        </div>

        <div class="auth-card wide avatar-card" id="picture">
            <h2>Profile picture</h2>
            <asp:Label ID="lblAvatarMsg" runat="server" CssClass="alert alert-success" Visible="false"></asp:Label>
            <div class="avatar-row">
                <%= Pythonic.Avatar.Img(Session["UserId"], "avatar-xl") %>
                <div class="avatar-upload">
                    <asp:Label runat="server" AssociatedControlID="fuAvatar" Text="Upload your own (JPG or PNG, up to 2 MB)"></asp:Label>
                    <asp:FileUpload ID="fuAvatar" runat="server" CssClass="input" accept=".jpg,.jpeg,.png" />
                    <div class="form-actions">
                        <asp:Button ID="btnUpload" runat="server" Text="Upload picture" CssClass="btn btn-green" CausesValidation="false" OnClick="btnUpload_Click" />
                        <asp:Button ID="btnRemoveAvatar" runat="server" Text="Remove picture" CssClass="btn btn-light" CausesValidation="false" OnClick="btnRemoveAvatar_Click" />
                    </div>
                </div>
            </div>
            <p class="muted">...or pick a pixel avatar:</p>
            <div class="preset-grid">
                <asp:Repeater ID="rptPresets" runat="server" OnItemCommand="rptPresets_ItemCommand">
                    <ItemTemplate>
                        <asp:ImageButton runat="server" CssClass="preset" CommandName="Pick" CommandArgument='<%# Container.DataItem %>'
                            ImageUrl='<%# "~/Images/avatars/pixel" + Container.DataItem + ".png" %>'
                            AlternateText='<%# "Pixel avatar " + Container.DataItem %>' CausesValidation="false" />
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>

        <div class="two-col">

            <div class="auth-card wide" id="details">
                <h2>Your details</h2>
                <asp:Label ID="lblNameMsg" runat="server" CssClass="alert alert-success" Visible="false"></asp:Label>
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtName" Text="Full name"></asp:Label>
                    <asp:TextBox ID="txtName" runat="server" CssClass="input" MaxLength="100"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtName" ValidationGroup="name"
                        ErrorMessage="Your name cannot be empty." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                </div>
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtEmailShown" Text="Email (cannot be changed)"></asp:Label>
                    <asp:TextBox ID="txtEmailShown" runat="server" CssClass="input" ReadOnly="true"></asp:TextBox>
                </div>
                <asp:Button ID="btnSaveName" runat="server" Text="Save changes" CssClass="btn btn-green" ValidationGroup="name" OnClick="btnSaveName_Click" />
            </div>

            <div class="auth-card wide" id="password">
                <h2>Change password</h2>
                <asp:Label ID="lblPwMsg" runat="server" CssClass="alert alert-error" Visible="false"></asp:Label>
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtCurrent" Text="Current password"></asp:Label>
                    <asp:TextBox ID="txtCurrent" runat="server" CssClass="input" TextMode="Password"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtCurrent" ValidationGroup="pw"
                        ErrorMessage="Please enter your current password." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                </div>
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtNew" Text="New password"></asp:Label>
                    <asp:TextBox ID="txtNew" runat="server" CssClass="input" TextMode="Password"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtNew" ValidationGroup="pw"
                        ErrorMessage="Please enter a new password." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                    <asp:RegularExpressionValidator runat="server" ControlToValidate="txtNew" ValidationGroup="pw"
                        ValidationExpression="^(?=.*[A-Za-z])(?=.*\d).{8,}$"
                        ErrorMessage="At least 8 characters, with letters and numbers."
                        CssClass="field-error" Display="Dynamic"></asp:RegularExpressionValidator>
                </div>
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtConfirm" Text="Confirm new password"></asp:Label>
                    <asp:TextBox ID="txtConfirm" runat="server" CssClass="input" TextMode="Password"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtConfirm" ValidationGroup="pw"
                        ErrorMessage="Please confirm the new password." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                    <asp:CompareValidator runat="server" ControlToValidate="txtConfirm" ControlToCompare="txtNew" ValidationGroup="pw"
                        ErrorMessage="The two passwords do not match." CssClass="field-error" Display="Dynamic"></asp:CompareValidator>
                </div>
                <asp:Button ID="btnChangePw" runat="server" Text="Change password" CssClass="btn btn-primary" ValidationGroup="pw" OnClick="btnChangePw_Click" />
            </div>
        </div>
    </section>
</asp:Content>
