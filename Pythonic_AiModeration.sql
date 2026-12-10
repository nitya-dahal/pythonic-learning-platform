USE PythonicDB;
GO

IF COL_LENGTH('dbo.Comments', 'FlagReason') IS NULL
    ALTER TABLE dbo.Comments ADD FlagReason NVARCHAR(200) NULL;
GO

IF COL_LENGTH('dbo.Reviews', 'FlagReason') IS NULL
    ALTER TABLE dbo.Reviews ADD FlagReason NVARCHAR(200) NULL;
GO

SELECT 'Comments' AS TableName, COUNT(*) AS Rows FROM dbo.Comments
UNION ALL SELECT 'Reviews', COUNT(*) FROM dbo.Reviews;
