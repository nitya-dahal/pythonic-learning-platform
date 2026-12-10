USE PythonicDB;
GO

IF OBJECT_ID(N'dbo.LessonProgress', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.LessonProgress (
        UserId      INT      NOT NULL,
        TopicId     INT      NOT NULL,
        CompletedAt DATETIME NOT NULL CONSTRAINT DF_LessonProgress_At DEFAULT (GETDATE()),
        CONSTRAINT PK_LessonProgress PRIMARY KEY (UserId, TopicId),
        CONSTRAINT FK_LessonProgress_User  FOREIGN KEY (UserId)  REFERENCES dbo.Users(UserId)   ON DELETE CASCADE,
        CONSTRAINT FK_LessonProgress_Topic FOREIGN KEY (TopicId) REFERENCES dbo.Topics(TopicId) ON DELETE CASCADE
    );
END
GO

IF OBJECT_ID(N'dbo.AuditLog', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.AuditLog (
        AuditId   INT IDENTITY(1,1) PRIMARY KEY,
        AdminId   INT           NULL,
        Action    NVARCHAR(60)  NOT NULL,
        Detail    NVARCHAR(400) NULL,
        CreatedAt DATETIME      NOT NULL CONSTRAINT DF_AuditLog_At DEFAULT (GETDATE())
    );
END
GO

SELECT 'LessonProgress' AS TableName, COUNT(*) AS Rows FROM dbo.LessonProgress
UNION ALL SELECT 'AuditLog', COUNT(*) FROM dbo.AuditLog;
GO
