<%@ Page Title="Edit Lesson" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="TopicEdit.aspx.cs" Inherits="Pythonic.InstructorTopicEdit" ValidateRequest="false" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section">

        <div class="toolbar">
            <h1><asp:Label ID="lblHeading" runat="server" Text="Add lesson"></asp:Label></h1>
            <a runat="server" href="~/Instructor/Topics.aspx" class="btn btn-light">&larr; Back to syllabus</a>
        </div>

        <div class="panel form-panel">
            <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtTitle" Text="Title"></asp:Label>
                <asp:TextBox ID="txtTitle" runat="server" CssClass="input" MaxLength="100"></asp:TextBox>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtTitle"
                    ErrorMessage="Please enter a title." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
            </div>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtDescription" Text="Short description (shown on the lesson card)"></asp:Label>
                <asp:TextBox ID="txtDescription" runat="server" CssClass="input" MaxLength="300"></asp:TextBox>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtDescription"
                    ErrorMessage="Please enter a short description." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
            </div>

            <div class="form-group narrow">
                <asp:Label runat="server" AssociatedControlID="txtOrder" Text="Display order"></asp:Label>
                <asp:TextBox ID="txtOrder" runat="server" CssClass="input" MaxLength="2"></asp:TextBox>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtOrder"
                    ErrorMessage="Please enter a number." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                <asp:RangeValidator runat="server" ControlToValidate="txtOrder" Type="Integer" MinimumValue="1" MaximumValue="99"
                    ErrorMessage="Use a whole number from 1 to 99." CssClass="field-error" Display="Dynamic"></asp:RangeValidator>
            </div>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtContent" Text="Lesson content (HTML)"></asp:Label>
                <asp:TextBox ID="txtContent" runat="server" CssClass="input code" TextMode="MultiLine" Rows="16" ValidateRequestMode="Disabled"></asp:TextBox>
                <p class="hint">
                    Use tags like <code>&lt;p&gt;</code>, <code>&lt;h3&gt;</code>, <code>&lt;ul&gt;&lt;li&gt;</code>, <code>&lt;strong&gt;</code> and
                    <code>&lt;pre&gt;&lt;code&gt;...&lt;/code&gt;&lt;/pre&gt;</code> for Python examples (each example gets a &quot;Try it&quot; button).
                    Put <code>&lt;!--more--&gt;</code> where the free preview for guests should end.
                </p>
            </div>

            <div class="form-actions">
                <asp:Button ID="btnSave" runat="server" Text="Save lesson" CssClass="btn btn-primary" OnClick="btnSave_Click" />
                <asp:Button ID="btnPreview" runat="server" Text="Preview lesson" CssClass="btn btn-green" CausesValidation="false" OnClick="btnPreview_Click" />
                <a runat="server" href="~/Instructor/Topics.aspx" class="btn btn-light">Cancel</a>
            </div>
        </div>

        <asp:Panel ID="pnlPreview" runat="server" Visible="false" CssClass="block">
            <h2>Preview</h2>
            <p class="muted"><asp:Label ID="lblPreviewNote" runat="server"></asp:Label></p>
            <article class="lesson"><asp:Literal ID="litPreview" runat="server"></asp:Literal></article>
        </asp:Panel>
    </section>
</asp:Content>
