<%@ Page Title="About" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="container section about">
        <div class="page-head">
            <h1>About Pythonic</h1>
            <p>An interactive learning platform for Python programming fundamentals.</p>
        </div>

        <div class="about-grid">
            <article class="about-card">
                <h2>Our mission</h2>
                <p>
                    Pythonic aims to make learning Python programming fundamentals accessible, engaging and
                    measurable by combining structured content, interactive practice and performance tracking
                    within a single platform.
                </p>
            </article>

            <article class="about-card">
                <h2>What you can do here</h2>
                <ul>
                    <li>Learn through structured lessons and auto-graded quizzes.</li>
                    <li>Run Python code directly in your browser with the built-in playground.</li>
                    <li>Track your performance over time and get lesson-based revision tips.</li>
                    <li>Earn XP, streaks and badges, and see how you rank on the leaderboard.</li>
                </ul>
            </article>

            <article class="about-card">
                <h2>Who it is for</h2>
                <ul>
                    <li><strong>Guests</strong> can browse the syllabus and preview lessons.</li>
                    <li><strong>Students</strong> get full lessons, quizzes, comments, reviews and a dashboard.</li>
                    <li><strong>Instructors</strong> manage lessons and quiz questions and see how students are doing.</li>
                    <li><strong>Administrators</strong> look after users, moderation and platform settings.</li>
                </ul>
            </article>

            <article class="about-card">
                <h2>The five lessons</h2>
                <ol>
                    <li>Variables &amp; Data Types</li>
                    <li>Operators &amp; Expressions</li>
                    <li>Control Flow</li>
                    <li>Functions</li>
                    <li>Lists &amp; Basic Data Structures</li>
                </ol>
            </article>
        </div>

        <p class="center-text">
            <a runat="server" href="~/Topics.aspx" class="btn btn-primary">Start learning</a>
        </p>
    </section>
</asp:Content>
