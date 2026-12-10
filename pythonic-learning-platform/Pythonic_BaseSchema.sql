/* ============================================================
   Pythonic – base schema
   Run this FIRST, before the other Pythonic_*.sql scripts.
   Reconstructed from the application code. Safe to re-run:
   every object is only created if it does not already exist.
   ============================================================ */

IF DB_ID(N'PythonicDB') IS NULL
    CREATE DATABASE PythonicDB;
GO
USE PythonicDB;
GO

/* ---------- Users ---------- */
IF OBJECT_ID(N'dbo.Users', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Users (
        UserId            INT IDENTITY(1,1) PRIMARY KEY,
        FullName          NVARCHAR(100) NOT NULL,
        Username          NVARCHAR(50)  NOT NULL CONSTRAINT UQ_Users_Username UNIQUE,
        Email             NVARCHAR(150) NOT NULL,
        PasswordHash      NVARCHAR(200) NOT NULL,
        Role              NVARCHAR(20)  NOT NULL
            CONSTRAINT CK_Users_Role CHECK (Role IN (N'Student', N'Instructor', N'Admin')),
        IsActive          BIT           NOT NULL CONSTRAINT DF_Users_Active DEFAULT (1),
        CreatedAt         DATETIME      NOT NULL CONSTRAINT DF_Users_CreatedAt DEFAULT (GETDATE()),
        ResetToken        NVARCHAR(100) NULL,
        ResetTokenExpiry  DATETIME      NULL
    );
END
GO

/* ---------- Topics (shown to users as "Syllabus" / "lessons") ---------- */
IF OBJECT_ID(N'dbo.Topics', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Topics (
        TopicId      INT IDENTITY(1,1) PRIMARY KEY,
        Title        NVARCHAR(100)  NOT NULL,
        Description  NVARCHAR(300)  NULL,
        Content      NVARCHAR(MAX)  NULL,
        SortOrder    INT            NOT NULL CONSTRAINT UQ_Topics_SortOrder UNIQUE,
        CreatedBy    INT            NULL CONSTRAINT FK_Topics_CreatedBy REFERENCES dbo.Users(UserId)
    );
END
GO

/* Starter lessons. Titles are placeholders: match them to your own
   Topics table if yours differ. Lesson text is added by
   Pythonic_LessonContent.sql. */
IF NOT EXISTS (SELECT 1 FROM dbo.Topics)
BEGIN
    INSERT INTO dbo.Topics (Title, Description, SortOrder) VALUES
        (N'Variables and Data Types', N'Store and label values', 1),
        (N'Operators and Expressions', N'Do maths and comparisons', 2),
        (N'Control Flow', N'Make decisions and repeat code', 3),
        (N'Functions', N'Reuse code with named blocks', 4),
        (N'Lists and Collections', N'Store many values in one place', 5);
END
GO

/* ---------- Questions (quiz bank) ---------- */
IF OBJECT_ID(N'dbo.Questions', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Questions (
        QuestionId     INT IDENTITY(1,1) PRIMARY KEY,
        TopicId        INT            NOT NULL CONSTRAINT FK_Questions_Topic REFERENCES dbo.Topics(TopicId) ON DELETE CASCADE,
        QuestionText   NVARCHAR(500)  NOT NULL,
        OptionA        NVARCHAR(200)  NOT NULL,
        OptionB        NVARCHAR(200)  NOT NULL,
        OptionC        NVARCHAR(200)  NOT NULL,
        OptionD        NVARCHAR(200)  NOT NULL,
        CorrectOption  CHAR(1)        NOT NULL
            CONSTRAINT CK_Questions_Correct CHECK (CorrectOption IN ('A','B','C','D')),
        Difficulty     NVARCHAR(10)   NULL
            CONSTRAINT CK_Questions_Difficulty CHECK (Difficulty IN (N'Easy', N'Medium', N'Hard') OR Difficulty IS NULL),
        Explanation    NVARCHAR(500)  NULL,
        Source         NVARCHAR(10)   NOT NULL CONSTRAINT DF_Questions_Source DEFAULT (N'Manual')
            CONSTRAINT CK_Questions_Source CHECK (Source IN (N'Manual', N'CSV', N'AI'))
    );
END
GO

/* ---------- Quiz attempts and answers ---------- */
IF OBJECT_ID(N'dbo.QuizAttempts', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.QuizAttempts (
        AttemptId  INT IDENTITY(1,1) PRIMARY KEY,
        UserId     INT      NOT NULL CONSTRAINT FK_QuizAttempts_User  REFERENCES dbo.Users(UserId) ON DELETE CASCADE,
        TopicId    INT      NOT NULL CONSTRAINT FK_QuizAttempts_Topic REFERENCES dbo.Topics(TopicId) ON DELETE CASCADE,
        Score      INT      NOT NULL,
        TotalQ     INT      NOT NULL,
        TakenAt    DATETIME NOT NULL CONSTRAINT DF_QuizAttempts_At DEFAULT (GETDATE())
    );
END
GO

IF OBJECT_ID(N'dbo.AttemptAnswers', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.AttemptAnswers (
        AnswerId       INT IDENTITY(1,1) PRIMARY KEY,
        AttemptId      INT     NOT NULL CONSTRAINT FK_AttemptAnswers_Attempt REFERENCES dbo.QuizAttempts(AttemptId) ON DELETE CASCADE,
        QuestionId     INT     NOT NULL CONSTRAINT FK_AttemptAnswers_Question REFERENCES dbo.Questions(QuestionId),
        SelectedOption CHAR(1) NULL,
        IsCorrect      BIT     NOT NULL
    );
END
GO

/* ---------- Reviews (course feedback, moderated) ---------- */
IF OBJECT_ID(N'dbo.Reviews', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Reviews (
        ReviewId    INT IDENTITY(1,1) PRIMARY KEY,
        TopicId     INT            NOT NULL CONSTRAINT FK_Reviews_Topic REFERENCES dbo.Topics(TopicId) ON DELETE CASCADE,
        UserId      INT            NOT NULL CONSTRAINT FK_Reviews_User  REFERENCES dbo.Users(UserId)   ON DELETE CASCADE,
        Rating      INT            NOT NULL CONSTRAINT CK_Reviews_Rating CHECK (Rating BETWEEN 1 AND 5),
        ReviewText  NVARCHAR(1000) NULL,
        Status      NVARCHAR(20)   NOT NULL CONSTRAINT DF_Reviews_Status DEFAULT (N'Pending')
            CONSTRAINT CK_Reviews_Status CHECK (Status IN (N'Pending', N'Approved', N'Removed')),
        FlagReason  NVARCHAR(200)  NULL,
        CreatedAt   DATETIME       NOT NULL CONSTRAINT DF_Reviews_CreatedAt DEFAULT (GETDATE())
    );
END
GO

/* ---------- Comments (moderated) ---------- */
IF OBJECT_ID(N'dbo.Comments', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Comments (
        CommentId   INT IDENTITY(1,1) PRIMARY KEY,
        TopicId     INT            NOT NULL CONSTRAINT FK_Comments_Topic REFERENCES dbo.Topics(TopicId) ON DELETE CASCADE,
        UserId      INT            NOT NULL CONSTRAINT FK_Comments_User  REFERENCES dbo.Users(UserId)   ON DELETE CASCADE,
        Body        NVARCHAR(1000) NOT NULL,
        Status      NVARCHAR(20)   NOT NULL CONSTRAINT DF_Comments_Status DEFAULT (N'Pending')
            CONSTRAINT CK_Comments_Status CHECK (Status IN (N'Pending', N'Approved', N'Removed')),
        FlagReason  NVARCHAR(200)  NULL,
        CreatedAt   DATETIME       NOT NULL CONSTRAINT DF_Comments_CreatedAt DEFAULT (GETDATE())
    );
END
GO

/* ---------- Settings (admin-editable key/value pairs) ---------- */
IF OBJECT_ID(N'dbo.Settings', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Settings (
        SettingKey   NVARCHAR(50)  NOT NULL PRIMARY KEY,
        SettingValue NVARCHAR(200) NOT NULL
    );
END
GO

SELECT 'Users' AS TableName, COUNT(*) AS Rows FROM dbo.Users
UNION ALL SELECT 'Topics', COUNT(*) FROM dbo.Topics
UNION ALL SELECT 'Questions', COUNT(*) FROM dbo.Questions;
GO
