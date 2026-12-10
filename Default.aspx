<%@ Page Title="Home" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="Pythonic._Default" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <section class="hero">
        <div class="container hero-grid">
            <div>
                <h1>Learn Python, <span>one small step</span> at a time.</h1>
                <p>
                    Pythonic makes Python fundamentals accessible, engaging and measurable.
                    Read short lessons, practise with auto-graded quizzes, and watch your progress grow.
                </p>
                <div class="hero-actions">
                    <a runat="server" href="~/Register.aspx" class="btn btn-primary">Get started free</a>
                    <a runat="server" href="~/Topics.aspx" class="btn btn-outline">Browse the syllabus</a>
                </div>
            </div>

            <div class="code-window" aria-hidden="true">
                <div class="code-top"><i></i><i></i><i></i></div>
<pre><span class="c-cm"># your first Pythonic lesson</span>
<span class="c-kw">def</span> <span class="c-fn">greet</span>(name):
    <span class="c-kw">return</span> <span class="c-str">"Hello, "</span> + name

<span class="c-kw">for</span> i <span class="c-kw">in</span> <span class="c-fn">range</span>(<span class="c-num">3</span>):
    <span class="c-fn">print</span>(<span class="c-fn">greet</span>(<span class="c-str">"learner"</span>))</pre>
            </div>
        </div>
    </section>

    <div class="container">
        <section class="stats">
            <div class="stat"><strong><asp:Label ID="lblTopics" runat="server" Text="0"></asp:Label></strong><span>Lessons</span></div>
            <div class="stat"><strong><asp:Label ID="lblLearners" runat="server" Text="0"></asp:Label></strong><span>Learners</span></div>
            <div class="stat"><strong><asp:Label ID="lblQuizzes" runat="server" Text="0"></asp:Label></strong><span>Quizzes taken</span></div>
        </section>

        <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="notice">
            The database could not be reached. Check that PythonicDB exists and the
            connection string in Web.config is correct.
        </asp:Panel>
    </div>

    <section class="section">
        <div class="container">
            <div class="section-title">
                <h2>Five lessons. One clear path.</h2>
                <p>Each lesson comes with a 5-question quiz, a discussion and reviews.</p>
            </div>
            <div class="topic-grid">
                <asp:Repeater ID="rptTopics" runat="server">
                    <ItemTemplate>
                        <a class="topic-card" href='<%# ResolveUrl("~/Topic.aspx?id=" + Eval("TopicId")) %>'>
                            <img class="pixel-icon" src='<%# ResolveUrl("~/Images/pixel/icon" + (Convert.ToInt32(Eval("TopicId")) % 6 + 1) + ".png") %>' alt="" />
                            <h3><%#: Eval("Title") %></h3>
                            <p><%#: Eval("Description") %></p>
                        </a>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>
    </section>

    <section class="section">
        <div class="container">
            <div class="showcase">
                <div>
                    <h2>See it in action</h2>
                    <p>Write a little Python, run it in your browser, and watch the answer appear.
                       No installing, no setup &ndash; just learning.</p>
                </div>
                <div class="code-window live" role="img" aria-label="Animated example: typing two lines of Python and seeing the output">
                    <div class="code-top"><i></i><i></i><i></i></div>
<pre id="typeDemo"></pre>
                </div>
            </div>
        </div>
    </section>

    <section class="section">
        <div class="container">
            <div class="section-title">
                <h2>How Pythonic works</h2>
            </div>
            <div class="steps">
                <div class="step"><h3>1. Learn</h3><p>Read clear lessons and try code right in your browser.</p></div>
                <div class="step"><h3>2. Practise</h3><p>Take quizzes that are graded instantly, with explanations.</p></div>
                <div class="step"><h3>3. Track</h3><p>See your scores, weak spots and what to revise next.</p></div>
            </div>
        </div>
    </section>
<script>
(function () {
    var el = document.getElementById("typeDemo");
    if (!el) return;
    var code = 'name = "learner"\nprint("Hello, " + name)';
    var out = "\n>>> Hello, learner";
    var cursor = '<span class="cursor"></span>';
    function esc(t) { return t.replace(/&/g, "&amp;").replace(/</g, "&lt;"); }
    if (window.matchMedia && matchMedia("(prefers-reduced-motion: reduce)").matches) {
        el.innerHTML = esc(code) + '<span class="out">' + esc(out) + '</span>';
        return;
    }
    var i = 0;
    function type() {
        if (i <= code.length) {
            el.innerHTML = esc(code.substring(0, i)) + cursor;
            i++; setTimeout(type, 70);
        } else {
            setTimeout(function () {
                el.innerHTML = esc(code) + '<span class="out">' + esc(out) + '</span>' + cursor;
                setTimeout(function () { i = 0; type(); }, 2500);
            }, 500);
        }
    }
    type();
})();
</script>
</asp:Content>
