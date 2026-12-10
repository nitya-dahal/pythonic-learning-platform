<%@ Page Title="Lesson" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Topic.aspx.cs" Inherits="Pythonic.Topic" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section lesson-page">

        <p class="crumbs"><a runat="server" href="~/Topics.aspx">&larr; Full syllabus</a></p>

        <header class="lesson-head">
            <h1><asp:Label ID="lblTitle" runat="server"></asp:Label></h1>
            <p><asp:Label ID="lblDesc" runat="server"></asp:Label></p>
            <p class="rating-line"><asp:Label ID="lblRatingSummary" runat="server"></asp:Label></p>
        </header>

        <article class="lesson">
            <asp:Literal ID="litContent" runat="server"></asp:Literal>
        </article>

        <asp:Panel ID="pnlComplete" runat="server" Visible="false" CssClass="complete-box">
            <asp:Label ID="lblComplete" runat="server" CssClass="muted"></asp:Label>
            <asp:Button ID="btnComplete" runat="server" Text="Mark as complete" CssClass="btn btn-green" CausesValidation="false" OnClick="btnComplete_Click" />
        </asp:Panel>

        <asp:Panel ID="pnlGuestWall" runat="server" Visible="false" CssClass="wall">
            <h3>Want to read the rest?</h3>
            <p>Create a free account to unlock the full lesson, the Python playground, quizzes and your progress dashboard.</p>
            <a runat="server" href="~/Register.aspx" class="btn btn-primary">Create a free account</a>
            <a runat="server" href="~/Login.aspx" class="btn btn-green">Login</a>
        </asp:Panel>

        <asp:Panel ID="pnlPlayground" runat="server" Visible="false">
            <section class="playground" id="playground">
                <h3>Try it yourself</h3>
                <p class="hint">Type Python below and press Run. Use the <em>Try it</em> buttons in the lesson to load an example.</p>
                <textarea id="pyCode" class="code-input" rows="8" spellcheck="false">print("Hello, Pythonic!")</textarea>
                <div class="play-actions">
                    <button type="button" id="pyRun" class="btn btn-green">&#9654; Run</button>
                    <button type="button" id="pyClear" class="btn btn-light">Clear output</button>
                    <span id="pyStatus" class="status"></span>
                </div>
                <pre id="pyOutput" class="code-output" aria-live="polite"></pre>
            </section>
        </asp:Panel>

        <asp:Panel ID="pnlQuiz" runat="server" Visible="false" CssClass="quiz-cta">
            <div>
                <h3>Ready to test yourself?</h3>
                <p>Answer the quiz and get your score straight away, with an explanation for every question.</p>
            </div>
            <asp:HyperLink ID="lnkQuiz" runat="server" CssClass="btn btn-primary" Text="Take the quiz"></asp:HyperLink>
        </asp:Panel>

        <section class="block">
            <h2>Discussion</h2>

            <asp:Panel ID="pnlCommentForm" runat="server" Visible="false">
                <asp:Label ID="lblCommentMsg" runat="server" CssClass="alert alert-success" Visible="false"></asp:Label>
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtComment" Text="Add a comment"></asp:Label>
                    <asp:TextBox ID="txtComment" runat="server" CssClass="input" TextMode="MultiLine" Rows="3"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtComment" ValidationGroup="comment"
                        ErrorMessage="Please write something before posting." CssClass="field-error" Display="Dynamic"></asp:RequiredFieldValidator>
                </div>
                <asp:Button ID="btnComment" runat="server" Text="Post comment" CssClass="btn btn-green" ValidationGroup="comment" OnClick="btnComment_Click" />
            </asp:Panel>

            <asp:Panel ID="pnlCommentGuest" runat="server" Visible="false" CssClass="notice">
                <a runat="server" href="~/Login.aspx">Login</a> as a student to join the discussion.
            </asp:Panel>

            <asp:Repeater ID="rptComments" runat="server" OnItemCommand="rptComments_ItemCommand">
                <ItemTemplate>
                    <div class="comment">
                        <div class="comment-top">
                            <%# Pythonic.Avatar.Img(Eval("UserId"), "avatar-sm") %>
                            <strong><%#: Eval("FullName") %></strong>
                            <span class="muted"><%# Eval("CreatedAt", "{0:dd MMM yyyy, h:mm tt}") %></span>
                            <asp:Label runat="server" CssClass="chip" Text="Awaiting approval" Visible='<%# Eval("Status").ToString() == "Pending" %>'></asp:Label>
                            <asp:LinkButton runat="server" CommandName="DeleteComment" CommandArgument='<%# Eval("CommentId") %>'
                                CssClass="btn btn-sm btn-danger comment-delete" Text="Delete" Visible='<%# IsMine(Eval("UserId")) %>'
                                OnClientClick="return confirm('Delete this comment?');"></asp:LinkButton>
                        </div>
                        <p><%#: Eval("Body") %></p>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
            <asp:Label ID="lblNoComments" runat="server" CssClass="muted" Text="No comments yet. Be the first!" Visible="false"></asp:Label>
        </section>

        <section class="block">
            <h2>Ratings &amp; reviews</h2>

            <asp:Panel ID="pnlReviewForm" runat="server" Visible="false">
                <asp:Label ID="lblReviewMsg" runat="server" CssClass="alert alert-success" Visible="false"></asp:Label>
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="ddlRating" Text="Your rating"></asp:Label>
                    <asp:DropDownList ID="ddlRating" runat="server" CssClass="input">
                        <asp:ListItem Value="5" Text="5 - Excellent"></asp:ListItem>
                        <asp:ListItem Value="4" Text="4 - Good"></asp:ListItem>
                        <asp:ListItem Value="3" Text="3 - Okay"></asp:ListItem>
                        <asp:ListItem Value="2" Text="2 - Poor"></asp:ListItem>
                        <asp:ListItem Value="1" Text="1 - Very poor"></asp:ListItem>
                    </asp:DropDownList>
                </div>
                <div class="form-group">
                    <asp:Label runat="server" AssociatedControlID="txtReview" Text="Your review (optional)"></asp:Label>
                    <asp:TextBox ID="txtReview" runat="server" CssClass="input" TextMode="MultiLine" Rows="3"></asp:TextBox>
                </div>
                <asp:Button ID="btnReview" runat="server" Text="Save review" CssClass="btn btn-green" ValidationGroup="review" OnClick="btnReview_Click" />
                <asp:Button ID="btnDeleteReview" runat="server" Text="Delete my review" CssClass="btn btn-danger" Visible="false"
                    CausesValidation="false" OnClick="btnDeleteReview_Click" OnClientClick="return confirm('Delete your review?');" />
            </asp:Panel>

            <asp:Panel ID="pnlReviewGuest" runat="server" Visible="false" CssClass="notice">
                <a runat="server" href="~/Login.aspx">Login</a> as a student to rate this lesson.
            </asp:Panel>

            <asp:Repeater ID="rptReviews" runat="server">
                <ItemTemplate>
                    <div class="comment">
                        <div class="comment-top">
                            <%# Pythonic.Avatar.Img(Eval("UserId"), "avatar-sm") %>
                            <strong><%#: Eval("FullName") %></strong>
                            <span class="stars"><%# Stars(Eval("Rating")) %></span>
                            <span class="muted"><%# Eval("CreatedAt", "{0:dd MMM yyyy}") %></span>
                            <asp:Label runat="server" CssClass="chip" Text="Awaiting approval" Visible='<%# Eval("Status").ToString() == "Pending" %>'></asp:Label>
                        </div>
                        <p><%#: Eval("ReviewText") %></p>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
            <asp:Label ID="lblNoReviews" runat="server" CssClass="muted" Text="No reviews yet." Visible="false"></asp:Label>
        </section>
    </section>

    <script src="<%= ResolveUrl("~/Scripts/playground.js") %>"></script>
</asp:Content>
