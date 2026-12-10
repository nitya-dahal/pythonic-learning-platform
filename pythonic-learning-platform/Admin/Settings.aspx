<%@ Page Title="Platform Settings" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Settings.aspx.cs" Inherits="Pythonic.AdminSettings" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section">

        <div class="toolbar">
            <div>
                <h1>Platform settings</h1>
                <p class="muted">Changes apply straight away to the whole platform.</p>
            </div>
        </div>

        <div class="panel form-panel">
            <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

            <div class="form-group narrow">
                <asp:Label runat="server" AssociatedControlID="txtMinPw" Text="Minimum password length"></asp:Label>
                <asp:TextBox ID="txtMinPw" runat="server" CssClass="input" MaxLength="2"></asp:TextBox>
                <span class="muted small">Between 8 and 20. Used when people register or change their password.</span>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtMinPw"
                    ErrorMessage="Please enter a number." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                <asp:RangeValidator runat="server" ControlToValidate="txtMinPw" Type="Integer" MinimumValue="8" MaximumValue="20"
                    ErrorMessage="Enter a whole number from 8 to 20." CssClass="field-error" Display="Dynamic"></asp:RangeValidator>
            </div>

            <div class="form-group narrow">
                <asp:Label runat="server" AssociatedControlID="txtQuestions" Text="Questions per quiz"></asp:Label>
                <asp:TextBox ID="txtQuestions" runat="server" CssClass="input" MaxLength="2"></asp:TextBox>
                <span class="muted small">Between 3 and 20. A lesson with fewer questions simply uses all of them.</span>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtQuestions"
                    ErrorMessage="Please enter a number." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                <asp:RangeValidator runat="server" ControlToValidate="txtQuestions" Type="Integer" MinimumValue="3" MaximumValue="20"
                    ErrorMessage="Enter a whole number from 3 to 20." CssClass="field-error" Display="Dynamic"></asp:RangeValidator>
            </div>

            <div class="form-group">
                <asp:CheckBox ID="chkAi" runat="server" Text=" Let Gemini check new comments and reviews" />
                <span class="muted small" style="display:block;">When on, safe posts appear straight away and only the ones Gemini flags wait in Moderation. When off, every post waits for you.</span>
            </div>

            <div class="form-group">
                <asp:CheckBox ID="chkAuto" runat="server" Text=" Publish everything immediately (skip all moderation)" />
                <span class="muted small" style="display:block;">Turning this on switches the Gemini check off, because nothing is held back.</span>
            </div>

            <div class="form-actions">
                <asp:Button ID="btnSave" runat="server" Text="Save settings" CssClass="btn btn-primary" OnClick="btnSave_Click" />
            </div>
        </div>
    </section>

    <script>
        (function () {
            var skip = document.getElementById("<%= chkAuto.ClientID %>");
            var ai = document.getElementById("<%= chkAi.ClientID %>");
            if (!skip || !ai) return;
            function sync() {
                if (skip.checked) ai.checked = false;
                ai.disabled = skip.checked;
                ai.parentNode.style.opacity = skip.checked ? "0.5" : "1";
            }
            skip.addEventListener("change", sync);
            sync();
        })();
    </script>
</asp:Content>
