
USE NirmaanXDB;
GO

-- ============================================
-- NirmaanXDB - TABLE 11
-- REQUIREMENT STATUS HISTORY
-- File: Database/11_RequirementStatusHistory.sql
-- ============================================

-- Verify required parent tables
IF OBJECT_ID(N'dbo.Requirements', N'U') IS NULL
   OR OBJECT_ID(N'dbo.Users', N'U') IS NULL
BEGIN
    THROW 50001,
        'Create Requirements and Users tables first.',
        1;
END;
GO

-- Create RequirementStatusHistory table
IF OBJECT_ID(N'dbo.RequirementStatusHistory', N'U') IS NOT NULL
BEGIN
    PRINT 'RequirementStatusHistory already exists. No changes made.';
END
ELSE
BEGIN
    CREATE TABLE dbo.RequirementStatusHistory
    (
        HistoryID INT IDENTITY(1,1) NOT NULL,

        RequirementID INT NOT NULL,

        OldStatus NVARCHAR(30) NOT NULL,

        NewStatus NVARCHAR(30) NOT NULL,

        ChangedBy INT NOT NULL,

        Remarks NVARCHAR(1000) NULL,

        ChangedAt DATETIME2(3) NOT NULL
            CONSTRAINT DF_RequirementStatusHistory_ChangedAt
            DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_RequirementStatusHistory
            PRIMARY KEY (HistoryID),

        CONSTRAINT FK_RequirementStatusHistory_Requirements
            FOREIGN KEY (RequirementID)
            REFERENCES dbo.Requirements(RequirementID),

        CONSTRAINT FK_RequirementStatusHistory_Users
            FOREIGN KEY (ChangedBy)
            REFERENCES dbo.Users(UserID),

        CONSTRAINT CK_RequirementStatusHistory_OldStatus
            CHECK (
                OldStatus IN
                (
                    N'Draft',
                    N'Submitted',
                    N'UnderReview',
                    N'ClarificationRequested',
                    N'Verified',
                    N'Rejected',
                    N'Prioritized',
                    N'Assigned',
                    N'InProgress',
                    N'Completed',
                    N'Closed',
                    N'Withdrawn'
                )
            ),

        CONSTRAINT CK_RequirementStatusHistory_NewStatus
            CHECK (
                NewStatus IN
                (
                    N'Draft',
                    N'Submitted',
                    N'UnderReview',
                    N'ClarificationRequested',
                    N'Verified',
                    N'Rejected',
                    N'Prioritized',
                    N'Assigned',
                    N'InProgress',
                    N'Completed',
                    N'Closed',
                    N'Withdrawn'
                )
            ),

        CONSTRAINT CK_RequirementStatusHistory_StatusChange
            CHECK (OldStatus <> NewStatus),

        CONSTRAINT CK_RequirementStatusHistory_Remarks
            CHECK (
                NewStatus NOT IN
                (
                    N'Rejected',
                    N'ClarificationRequested'
                )
                OR NULLIF(
                    LTRIM(RTRIM(Remarks)), N''
                ) IS NOT NULL
            )
    );

    -- Faster requirement timeline lookup
    CREATE INDEX IX_RequirementStatusHistory_RequirementID
        ON dbo.RequirementStatusHistory
        (RequirementID, ChangedAt DESC, HistoryID DESC);

    -- Faster lookup by user
    CREATE INDEX IX_RequirementStatusHistory_ChangedBy
        ON dbo.RequirementStatusHistory(ChangedBy);

    PRINT 'RequirementStatusHistory created successfully.';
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
  AND TABLE_NAME = 'RequirementStatusHistory'
ORDER BY ORDINAL_POSITION;
GO

-- Verify foreign keys
SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable
FROM sys.foreign_keys AS fk
WHERE fk.parent_object_id =
    OBJECT_ID(N'dbo.RequirementStatusHistory');
GO

-- Verify indexes
SELECT
    name AS IndexName,
    is_unique AS IsUnique
FROM sys.indexes
WHERE object_id =
    OBJECT_ID(N'dbo.RequirementStatusHistory')
  AND name IS NOT NULL;
GO

-- Verify current records
SELECT *
FROM dbo.RequirementStatusHistory
ORDER BY ChangedAt DESC, HistoryID DESC;
GO
USE NirmaanXDB;
GO

SELECT
    OBJECT_ID(
        'dbo.RequirementStatusHistory',
        'U'
    ) AS TableObjectID;
GO