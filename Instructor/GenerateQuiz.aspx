<%@ Page Title="AI Question Generator" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="GenerateQuiz.aspx.cs" Inherits="Pythonic.InstructorGenerateQuiz" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section">

        <div class="toolbar">
            <div>
                <h1>AI question generator</h1>
                <p class="muted">Gemini reads a lesson and drafts questions. Nothing is saved until you have reviewed it.</p>
            </div>
        </div>

        <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

        <asp:Panel ID="pnlSetup" runat="server" Visible="false" CssClass="panel">
            <h3>Gemini is not set up yet</h3>
            <p>1. Create a free key at <strong>aistudio.google.com/apikey</strong>.<br />
               2. Open <strong>Web.config</strong> and paste it into the <code>GeminiApiKey</code> setting.<br />
               3. Save the file, then reload this page.</p>
        </asp:Panel>

        <asp:Panel ID="pnlForm" runat="server" CssClass="panel form-panel">
            <h3>1. Choose what to generate</h3>
            <div class="two-col tight">
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="ddlTopic" Text="Topic"></asp:Label>
                    <asp:DropDownList ID="ddlTopic" runat="server" CssClass="input" DataTextField="Title" DataValueField="TopicId"></asp:DropDownList>
                </div>
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="ddlCount" Text="How many questions"></asp:Label>
                    <asp:DropDownList ID="ddlCount" runat="server" CssClass="input">
                        <asp:ListItem Value="3" Text="3"></asp:ListItem>
                        <asp:ListItem Value="5" Text="5" Selected="True"></asp:ListItem>
                        <asp:ListItem Value="8" Text="8"></asp:ListItem>
                        <asp:ListItem Value="10" Text="10"></asp:ListItem>
                    </asp:DropDownList>
                </div>
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="ddlDifficulty" Text="Difficulty"></asp:Label>
                    <asp:DropDownList ID="ddlDifficulty" runat="server" CssClass="input">
                        <asp:ListItem Value="Mix" Text="Mix of levels"></asp:ListItem>
                        <asp:ListItem Value="Easy" Text="Easy"></asp:ListItem>
                        <asp:ListItem Value="Medium" Text="Medium"></asp:ListItem>
                        <asp:ListItem Value="Hard" Text="Hard"></asp:ListItem>
                    </asp:DropDownList>
                </div>
            </div>
            <div class="form-actions">
                <asp:Button ID="btnGenerate" runat="server" Text="Generate with Gemini" CssClass="btn btn-primary"
                    OnClientClick="this.value='Asking Gemini... a few seconds';" OnClick="btnGenerate_Click" UseSubmitBehavior="false" />
            </div>
        </asp:Panel>

        <asp:Panel ID="pnlDraft" runat="server" Visible="false">
            <h2>2. Review the draft</h2>
            <p class="muted">Untick any question you do not want. Kept questions are saved with an <span class="chip chip-plum">AI</span> tag and can still be edited later.</p>

            <asp:Repeater ID="rptDraft" runat="server">
                <ItemTemplate>
                    <article class="draft-card">
                        <div class="draft-top">
                            <asp:CheckBox ID="chkKeep" runat="server" Checked='<%# !(bool)Eval("Duplicate") %>' Text=" Keep this question" />
                            <span class="chip"><%#: Eval("Difficulty") %></span>
                            <asp:PlaceHolder runat="server" Visible='<%# (bool)Eval("Duplicate") %>'>
                                <span class="chip chip-warn">Already in this lesson</span>
                            </asp:PlaceHolder>
                        </div>
                        <h4><%# Container.ItemIndex + 1 %>. <%#: Eval("Question") %></h4>
                        <ul class="opt-list">
                            <li class='<%# Eval("Correct").ToString() == "A" ? "right" : "" %>'><b>A.</b> <%#: Eval("OptionA") %></li>
                            <li class='<%# Eval("Correct").ToString() == "B" ? "right" : "" %>'><b>B.</b> <%#: Eval("OptionB") %></li>
                            <li class='<%# Eval("Correct").ToString() == "C" ? "right" : "" %>'><b>C.</b> <%#: Eval("OptionC") %></li>
                            <li class='<%# Eval("Correct").ToString() == "D" ? "right" : "" %>'><b>D.</b> <%#: Eval("OptionD") %></li>
                        </ul>
                        <p class="explain"><%#: Eval("Explanation") %></p>
                    </article>
                </ItemTemplate>
            </asp:Repeater>

            <div class="form-actions">
                <asp:Button ID="btnSave" runat="server" Text="Save the questions I kept" CssClass="btn btn-green" OnClick="btnSave_Click" />
                <asp:Button ID="btnDiscard" runat="server" Text="Discard draft" CssClass="btn btn-light" OnClick="btnDiscard_Click"
                    OnClientClick="return confirm('Throw away this draft?');" />
            </div>
        </asp:Panel>
    </section>
</asp:Content>
