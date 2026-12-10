# Pythonic – Python Learning Web Application

A role-based web platform for learning Python fundamentals. Students work through lessons and quizzes, track their progress, and earn XP, streaks and badges. Instructors build question banks and use AI to generate quizzes. Admins manage users, moderate comments and review activity logs.

Built as a group project for CT050-3-2 Web Applications (APU, 2026).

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

### 1. Requirements
- Visual Studio 2022 (Community is free) with the **ASP.NET and web development** workload
- SQL Server LocalDB (installed with Visual Studio)

### 2. Open the project
Open `Pythonic.slnx` in Visual Studio. NuGet packages are restored automatically on the first build.

### 3. Create the database
Run the SQL scripts in this order (in SQL Server Management Studio or Visual Studio's Query window, connected to `(LocalDB)\MSSQLLocalDB`):

1. `Pythonic_BaseSchema.sql` (creates the database and all tables)
2. `Pythonic_LessonContent.sql` (lesson text and starter quiz questions)
3. `Pythonic_ProgressAndAudit.sql`
4. `Pythonic_AiModeration.sql`

The database is named `PythonicDB`. On first run, the app creates the default accounts (see below).

> **Note:** `Pythonic_BaseSchema.sql` was rebuilt from the application code. If your local database differs, the generated script from your own database is the authority.

### 4. Add your Gemini API key (optional)
AI features need a free key from [Google AI Studio](https://aistudio.google.com/apikey).

Open `Web.config` and paste the key into:

```xml
<add key="GeminiApiKey" value="PASTE_YOUR_KEY_HERE" />
```

Or set an environment variable named `GEMINI_API_KEY` instead, so the key never touches the code. Without a key, the app still runs. Only the AI features are disabled.

**Never commit your real key.** Add `Web.config` changes to `.gitignore` or use the environment variable.

### 5. Run
Press **F5** in Visual Studio.

### Default accounts (local testing only)

| Role | Username | Password |
|---|---|---|
| Admin | `admin` | `Admin@123` |
| Instructor | `instructor` | `Teach@123` |

Change these passwords before deploying anywhere. Register a new account to test the Student role.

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

## Known issues

- The base schema was reconstructed from the code, not exported from a live database. Test it on a clean LocalDB before publishing.
- Uploaded profile pictures are saved to `Uploads/avatars/` and are not tracked by Git.

## My contribution

**Group members:** Wazir Ahmed, Nitya Dahal, Mona, Fedor

**My part:** [Confirm with your group: e.g. Admin module, moderation, audit logging, the Admin video]

The workload was split equally across the group. Other members built [their parts].

## Licence

Academic project for APU coursework. Not licensed for commercial use.
