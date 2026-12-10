<%@ Page Title="Edit Question" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="QuestionEdit.aspx.cs" Inherits="Pythonic.InstructorQuestionEdit" ValidateRequest="false" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section">

        <div class="toolbar">
            <h1><asp:Label ID="lblHeading" runat="server" Text="Add question"></asp:Label></h1>
            <asp:HyperLink ID="lnkBack" runat="server" CssClass="btn btn-light" Text="&larr; Back to questions"></asp:HyperLink>
        </div>

        <div class="panel form-panel">
            <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

            <div class="form-group narrow">
                <asp:Label runat="server" AssociatedControlID="ddlTopic" Text="Topic"></asp:Label>
                <asp:DropDownList ID="ddlTopic" runat="server" CssClass="input" DataTextField="Title" DataValueField="TopicId"></asp:DropDownList>
            </div>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtQuestion" Text="Question"></asp:Label>
                <asp:TextBox ID="txtQuestion" runat="server" CssClass="input" TextMode="MultiLine" Rows="3" ValidateRequestMode="Disabled"></asp:TextBox>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtQuestion"
                    ErrorMessage="Please enter the question." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                <asp:RegularExpressionValidator runat="server" ControlToValidate="txtQuestion" ValidationExpression="^[\s\S]{0,500}$"
                    ErrorMessage="The question can be at most 500 characters." CssClass="field-error" Display="Dynamic"></asp:RegularExpressionValidator>
            </div>

            <div class="two-col tight">
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtA" Text="Option A"></asp:Label>
                    <asp:TextBox ID="txtA" runat="server" CssClass="input" MaxLength="200" ValidateRequestMode="Disabled"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtA"
                        ErrorMessage="Option A is required." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                </div>
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtB" Text="Option B"></asp:Label>
                    <asp:TextBox ID="txtB" runat="server" CssClass="input" MaxLength="200" ValidateRequestMode="Disabled"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtB"
                        ErrorMessage="Option B is required." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                </div>
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtC" Text="Option C"></asp:Label>
                    <asp:TextBox ID="txtC" runat="server" CssClass="input" MaxLength="200" ValidateRequestMode="Disabled"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtC"
                        ErrorMessage="Option C is required." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                </div>
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtD" Text="Option D"></asp:Label>
                    <asp:TextBox ID="txtD" runat="server" CssClass="input" MaxLength="200" ValidateRequestMode="Disabled"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtD"
                        ErrorMessage="Option D is required." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                    <asp:CustomValidator ID="cvOptions" runat="server" ControlToValidate="txtD" OnServerValidate="cvOptions_ServerValidate"
                        ErrorMessage="The four options must all be different." CssClass="field-error" Display="Dynamic"></asp:CustomValidator>
                </div>
            </div>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="rblCorrect" Text="Correct option"></asp:Label>
                <asp:RadioButtonList ID="rblCorrect" runat="server" RepeatDirection="Horizontal" CssClass="radio-row">
                    <asp:ListItem Value="A" Text="A" Selected="True"></asp:ListItem>
                    <asp:ListItem Value="B" Text="B"></asp:ListItem>
                    <asp:ListItem Value="C" Text="C"></asp:ListItem>
                    <asp:ListItem Value="D" Text="D"></asp:ListItem>
                </asp:RadioButtonList>
            </div>

            <div class="form-group narrow">
                <asp:Label runat="server" AssociatedControlID="ddlDifficulty" Text="Difficulty"></asp:Label>
                <asp:DropDownList ID="ddlDifficulty" runat="server" CssClass="input">
                    <asp:ListItem Value="Easy" Text="Easy"></asp:ListItem>
                    <asp:ListItem Value="Medium" Text="Medium"></asp:ListItem>
                    <asp:ListItem Value="Hard" Text="Hard"></asp:ListItem>
                </asp:DropDownList>
            </div>

            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="txtExplanation" Text="Explanation (shown to students after the quiz, optional)"></asp:Label>
                <asp:TextBox ID="txtExplanation" runat="server" CssClass="input" TextMode="MultiLine" Rows="3" ValidateRequestMode="Disabled"></asp:TextBox>
                <asp:RegularExpressionValidator runat="server" ControlToValidate="txtExplanation" ValidationExpression="^[\s\S]{0,500}$"
                    ErrorMessage="The explanation can be at most 500 characters." CssClass="field-error" Display="Dynamic"></asp:RegularExpressionValidator>
            </div>

            <div class="form-actions">
                <asp:Button ID="btnSave" runat="server" Text="Save question" CssClass="btn btn-primary" OnClick="btnSave_Click" />
                <asp:HyperLink ID="lnkCancel" runat="server" CssClass="btn btn-light" Text="Cancel"></asp:HyperLink>
            </div>
        </div>
    </section>
</asp:Content>
