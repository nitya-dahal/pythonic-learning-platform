# Pythonic – Python Learning Web Application

Pythonic is a role-based web platform for learning Python fundamentals. Students work through lessons and quizzes, track their progress, and earn XP, streaks and badges. Instructors build question banks and use AI to generate quizzes. Admins manage users, moderate comments and review activity logs.

## Screenshots

<p align="center">
  <img src="docs/screenshots/home.png" width="600"><br>
  <em>Home page</em>
</p>
<p align="center">
  <img src="docs/screenshots/home-dark.png" width="600"><br>
  <em>Dark mode</em>
</p>
<p align="center">
  <img src="docs/screenshots/syllabus.png" width="600"><br>
  <em>Syllabus, with lessons and quiz counts</em>
</p>
<p align="center">
  <img src="docs/screenshots/about.png" width="600"><br>
  <em>About page</em>
</p>
<p align="center">
  <img src="docs/screenshots/login.png" width="600"><br>
  <em>Login page</em>
</p>
<p align="center">
  <img src="docs/screenshots/register.png" width="600"><br>
  <em>Registration page (for students) with password strength check</em>
</p>
<p align="center">
  <img src="docs/screenshots/student-dashboard.png" width="600"><br>
  <em>Student dashboard, showing progress, XP, badges and the leaderboard</em>
</p>
<p align="center">
  <img src="docs/screenshots/instructor-dashboard.png" width="600"><br>
  <em>Instructor dashboard, with AI quiz generation and analytics</em>
</p>
<p align="center">
  <img src="docs/screenshots/admin.png" width="600"><br>
  <em>Admin dashboard, with new accounts and quizzes taken</em>
</p>

## Features

**Students**
- Lessons organised by topic, with progress tracking (mark complete)
- Quizzes with instant feedback and an "Explain my mistake" option
- In-browser Python playground
- XP, streaks, badges and a leaderboard
- Revision recommendations based on quiz results

**Instructors**
- Create and edit topics, lessons and questions
- Import quiz questions from CSV
- Generate quiz questions with Google Gemini
- Analytics dashboard with charts

**Admins**
- Manage users and roles
- Moderate comments and reviews (Gemini flags inappropriate content)
- Audit log of key actions
- Site settings and reports

**All users**
- Register, log in, reset password
- Show/hide password
- Profile pictures
- Dark mode

## Tech stack

- ASP.NET Web Forms (C#, .NET Framework 4.8.1)
- SQL Server LocalDB
- Google Gemini API (quiz generation, explanations, moderation)
- Visual Studio Community 2022

## Getting started

### 1. Open the project
Open `Pythonic.slnx` in Visual Studio. NuGet packages are restored automatically on the first build.

### 2. Create the database
Run the SQL scripts in this order:

1. `Pythonic_BaseSchema.sql` (creates the database and all tables)
2. `Pythonic_LessonContent.sql` (lesson text and starter quiz questions)
3. `Pythonic_ProgressAndAudit.sql`
4. `Pythonic_AiModeration.sql`

The database is named `PythonicDB`. On first run, the app creates the default accounts (see below).

### 3. Add your Gemini API key (optional)
AI features need a free key from [Google AI Studio](https://aistudio.google.com/apikey).

Open `Web.config` and paste the key into:

```xml
<add key="GeminiApiKey" value="PASTE_YOUR_KEY_HERE" />
```

Without a key, the app still runs. Only the AI features are disabled.

### 4. Run
Press **F5** in Visual Studio.

### Default accounts:

| Role | Username | Password |
|---|---|---|
| Admin | `admin` | `Admin@123` |
| Instructor | `instructor` | `Teach@123` |

Register a new account to test the Student role. Only Admin can add new Admin or Instructor accounts.

## Project structure

| Folder | Contents |
|---|---|
| `Admin/` | Admin pages: users, moderation, reports, audit log, settings |
| `Instructor/` | Topic and question management, quiz generation, analytics |
| `Student/` | Student dashboard, quiz and results |
| `Helpers/` | Database access, security, Gemini client, avatars, audit logging |
| `Scripts/` | Front-end JavaScript (quiz, playground, topics, UI) |
| `Content/` | Stylesheet |
| `Images/` | Logos, pixel art and avatars |

## Licence

Academic project for APU coursework. Not licensed for commercial use.
