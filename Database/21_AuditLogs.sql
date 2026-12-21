
USE NirmaanXDB;
GO

-- ============================================
-- NirmaanXDB - TABLE 21
-- AUDIT LOGS
-- File: Database/21_AuditLogs.sql
-- ============================================

-- Verify parent table
IF OBJECT_ID(N'dbo.Users', N'U') IS NULL
BEGIN
    THROW 50001,
        'Create Users table first.',
        1;
END;
GO

-- Create AuditLogs table
IF OBJECT_ID(N'dbo.AuditLogs', N'U') IS NOT NULL
BEGIN
    PRINT 'AuditLogs already exists. No changes made.';
END
ELSE
BEGIN
    CREATE TABLE dbo.AuditLogs
    (
        AuditLogID BIGINT IDENTITY(1,1) NOT NULL,

        UserID INT NULL,

        ActionType NVARCHAR(50) NOT NULL,

        EntityName NVARCHAR(100) NOT NULL,

        EntityID INT NULL,

        Description NVARCHAR(1000) NULL,

        OldValues NVARCHAR(MAX) NULL,

        NewValues NVARCHAR(MAX) NULL,

        IPAddress VARCHAR(45) NULL,

        ActionStatus NVARCHAR(20) NOT NULL
            CONSTRAINT DF_AuditLogs_ActionStatus
            DEFAULT (N'Success'),

        CreatedAt DATETIME2(3) NOT NULL
            CONSTRAINT DF_AuditLogs_CreatedAt
            DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_AuditLogs
            PRIMARY KEY (AuditLogID),

        CONSTRAINT FK_AuditLogs_Users
            FOREIGN KEY (UserID)
            REFERENCES dbo.Users(UserID),

        CONSTRAINT CK_AuditLogs_ActionType
            CHECK (
                NULLIF(
                    LTRIM(RTRIM(ActionType)), N''
                ) IS NOT NULL
            ),

        CONSTRAINT CK_AuditLogs_EntityName
            CHECK (
                NULLIF(
                    LTRIM(RTRIM(EntityName)), N''
                ) IS NOT NULL
            ),

        CONSTRAINT CK_AuditLogs_ActionStatus
            CHECK (
                ActionStatus IN
                (
                    N'Success',
                    N'Failed'
                )
            ),

        CONSTRAINT CK_AuditLogs_OldValuesJSON
            CHECK (
                OldValues IS NULL
                OR ISJSON(OldValues) = 1
            ),

        CONSTRAINT CK_AuditLogs_NewValuesJSON
            CHECK (
                NewValues IS NULL
                OR ISJSON(NewValues) = 1
            )
    );

    -- Recent audit history
    CREATE INDEX IX_AuditLogs_CreatedAt
        ON dbo.AuditLogs
        (CreatedAt DESC, AuditLogID DESC);

    -- User-wise audit history
    CREATE INDEX IX_AuditLogs_UserID
        ON dbo.AuditLogs
        (UserID, CreatedAt DESC)
        WHERE UserID IS NOT NULL;

    -- Entity-wise audit history
    CREATE INDEX IX_AuditLogs_Entity
        ON dbo.AuditLogs
        (EntityName, EntityID, CreatedAt DESC);

    -- Action-wise audit filtering
    CREATE INDEX IX_AuditLogs_ActionType
        ON dbo.AuditLogs
        (ActionType, CreatedAt DESC);

    PRINT 'AuditLogs created successfully.';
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
  AND TABLE_NAME = 'AuditLogs'
ORDER BY ORDINAL_POSITION;
GO

-- Verify foreign keys
SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable
FROM sys.foreign_keys AS fk
WHERE fk.parent_object_id =
    OBJECT_ID(N'dbo.AuditLogs');
GO

-- Verify indexes
SELECT
    name AS IndexName,
    is_unique AS IsUnique
FROM sys.indexes
WHERE object_id =
    OBJECT_ID(N'dbo.AuditLogs')
  AND name IS NOT NULL;
GO

-- Verify current records
SELECT *
FROM dbo.AuditLogs
ORDER BY CreatedAt DESC, AuditLogID DESC;
GO

