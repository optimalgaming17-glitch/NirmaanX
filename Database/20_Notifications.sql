
USE NirmaanXDB;
GO

-- ============================================
-- NirmaanXDB - TABLE 20
-- NOTIFICATIONS
-- File: Database/20_Notifications.sql
-- ============================================

-- Verify parent table
IF OBJECT_ID(N'dbo.Users', N'U') IS NULL
BEGIN
    THROW 50001,
        'Create Users table first.',
        1;
END;
GO

-- Create Notifications table
IF OBJECT_ID(N'dbo.Notifications', N'U') IS NOT NULL
BEGIN
    PRINT 'Notifications already exists. No changes made.';
END
ELSE
BEGIN
    CREATE TABLE dbo.Notifications
    (
        NotificationID INT IDENTITY(1,1) NOT NULL,

        UserID INT NOT NULL,

        Title NVARCHAR(200) NOT NULL,

        Message NVARCHAR(1000) NOT NULL,

        NotificationType NVARCHAR(30) NOT NULL
            CONSTRAINT DF_Notifications_Type
            DEFAULT (N'General'),

        IsRead BIT NOT NULL
            CONSTRAINT DF_Notifications_IsRead
            DEFAULT (0),

        CreatedAt DATETIME2(3) NOT NULL
            CONSTRAINT DF_Notifications_CreatedAt
            DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_Notifications
            PRIMARY KEY (NotificationID),

        CONSTRAINT FK_Notifications_Users
            FOREIGN KEY (UserID)
            REFERENCES dbo.Users(UserID),

        CONSTRAINT CK_Notifications_Title
            CHECK (
                NULLIF(
                    LTRIM(RTRIM(Title)), N''
                ) IS NOT NULL
            ),

        CONSTRAINT CK_Notifications_Message
            CHECK (
                NULLIF(
                    LTRIM(RTRIM(Message)), N''
                ) IS NOT NULL
            ),

        CONSTRAINT CK_Notifications_Type
            CHECK (
                NotificationType IN
                (
                    N'SchoolApproval',
                    N'Requirement',
                    N'Verification',
                    N'Assignment',
                    N'Support',
                    N'Progress',
                    N'Completion',
                    N'General'
                )
            )
    );

    -- User-wise notification history
    CREATE INDEX IX_Notifications_UserID
        ON dbo.Notifications
        (UserID, CreatedAt DESC);

    -- Fast unread notification lookup
    CREATE INDEX IX_Notifications_Unread
        ON dbo.Notifications
        (UserID, CreatedAt DESC)
        WHERE IsRead = 0;

    -- Notification type filtering
    CREATE INDEX IX_Notifications_Type
        ON dbo.Notifications(NotificationType);

    PRINT 'Notifications created successfully.';
END;
GO

-- ============================================
-- VERIFY TABLE STRUCTURE
-- ============================================

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME = 'Notifications'
ORDER BY ORDINAL_POSITION;
GO

-- Verify foreign keys
SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable
FROM sys.foreign_keys AS fk
WHERE fk.parent_object_id =
    OBJECT_ID(N'dbo.Notifications');
GO

-- Verify indexes
SELECT
    name AS IndexName,
    is_unique AS IsUnique
FROM sys.indexes
WHERE object_id =
    OBJECT_ID(N'dbo.Notifications')
  AND name IS NOT NULL;
GO

-- Verify existing records
SELECT *
FROM dbo.Notifications
ORDER BY CreatedAt DESC;
GO
