<%@ Page Title="Import Questions" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ImportQuestions.aspx.cs" Inherits="Pythonic.InstructorImportQuestions" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section">

        <div class="toolbar">
            <div>
                <h1>Import questions from CSV</h1>
                <p class="muted">Add many quiz questions at once from a spreadsheet saved as CSV.</p>
            </div>
            <asp:HyperLink ID="lnkBack" runat="server" CssClass="btn btn-light" NavigateUrl="~/Instructor/Questions.aspx" Text="&larr; Back to questions"></asp:HyperLink>
        </div>

        <div class="panel form-panel">
            <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

            <h3>1. Get the template</h3>
            <p class="muted">Columns: <code>Question, OptionA, OptionB, OptionC, OptionD, Correct, Difficulty, Explanation</code>.
               <em>Correct</em> is A, B, C or D. <em>Difficulty</em> is Easy, Medium or Hard (empty = Medium). <em>Explanation</em> is optional.
               The first row may be a header row.</p>
            <asp:Button ID="btnTemplate" runat="server" Text="Download CSV template" CssClass="btn btn-light" CausesValidation="false" OnClick="btnTemplate_Click" />

            <h3 class="spaced">2. Upload your file</h3>
            <div class="form-group narrow">
                <asp:Label runat="server" AssociatedControlID="ddlTopic" Text="Add the questions to this lesson"></asp:Label>
                <asp:DropDownList ID="ddlTopic" runat="server" CssClass="input" DataTextField="Title" DataValueField="TopicId"></asp:DropDownList>
            </div>
            <div class="form-group">
                <asp:Label runat="server" AssociatedControlID="fuCsv" Text="CSV file (up to 200 KB and 200 rows)"></asp:Label>
                <asp:FileUpload ID="fuCsv" runat="server" CssClass="input" accept=".csv" />
            </div>
            <div class="form-actions">
                <asp:Button ID="btnImport" runat="server" Text="Import questions" CssClass="btn btn-primary" CausesValidation="false" OnClick="btnImport_Click" />
            </div>

            <asp:Literal ID="litReport" runat="server"></asp:Literal>
        </div>
    </section>
</asp:Content>
