
USE NirmaanXDB;
GO

-- ============================================
-- NirmaanXDB - TABLE 06
-- SCHOOL APPROVAL HISTORY
-- File: Database/06_SchoolApprovalHistory.sql
-- ============================================

-- Verify required parent tables
IF OBJECT_ID(N'dbo.Schools', N'U') IS NULL
   OR OBJECT_ID(N'dbo.Users', N'U') IS NULL
BEGIN
    THROW 50001,
        'Create Schools and Users tables first.',
        1;
END;
GO

-- Create SchoolApprovalHistory table
IF OBJECT_ID(N'dbo.SchoolApprovalHistory', N'U') IS NOT NULL
BEGIN
    PRINT 'SchoolApprovalHistory already exists. No changes made.';
END
ELSE
BEGIN
    CREATE TABLE dbo.SchoolApprovalHistory
    (
        ApprovalHistoryID INT IDENTITY(1,1) NOT NULL,

        SchoolID INT NOT NULL,

        OldStatus NVARCHAR(30) NULL,

        NewStatus NVARCHAR(30) NOT NULL,

        ReviewedBy INT NOT NULL,

        ReviewRemarks NVARCHAR(1000) NULL,

        ReviewedAt DATETIME2(3) NOT NULL
            CONSTRAINT DF_SchoolApprovalHistory_ReviewedAt
            DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_SchoolApprovalHistory
            PRIMARY KEY (ApprovalHistoryID),

        CONSTRAINT FK_SchoolApprovalHistory_Schools
            FOREIGN KEY (SchoolID)
            REFERENCES dbo.Schools(SchoolID),

        CONSTRAINT FK_SchoolApprovalHistory_Users
            FOREIGN KEY (ReviewedBy)
            REFERENCES dbo.Users(UserID),

        CONSTRAINT CK_SchoolApprovalHistory_OldStatus
            CHECK (
                OldStatus IS NULL
                OR OldStatus IN
                (
                    N'Pending',
                    N'Approved',
                    N'Rejected',
                    N'ChangesRequested'
                )
            ),

        CONSTRAINT CK_SchoolApprovalHistory_NewStatus
            CHECK (
                NewStatus IN
                (
                    N'Pending',
                    N'Approved',
                    N'Rejected',
                    N'ChangesRequested'
                )
            ),

        CONSTRAINT CK_SchoolApprovalHistory_Remarks
            CHECK (
                NewStatus NOT IN
                (
                    N'Rejected',
                    N'ChangesRequested'
                )
                OR NULLIF(
                    LTRIM(RTRIM(ReviewRemarks)), N''
                ) IS NOT NULL
            )
    );

    -- Faster approval history lookup by school
    CREATE INDEX IX_SchoolApprovalHistory_SchoolID
        ON dbo.SchoolApprovalHistory
        (SchoolID, ReviewedAt DESC);

    -- Faster lookup of reviews by administrator
    CREATE INDEX IX_SchoolApprovalHistory_ReviewedBy
        ON dbo.SchoolApprovalHistory(ReviewedBy);

    PRINT 'SchoolApprovalHistory created successfully.';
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
  AND TABLE_NAME = 'SchoolApprovalHistory'
ORDER BY ORDINAL_POSITION;
GO

-- Verify foreign keys
SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable
FROM sys.foreign_keys AS fk
WHERE fk.parent_object_id =
    OBJECT_ID(N'dbo.SchoolApprovalHistory');
GO

-- Verify indexes
SELECT
    name AS IndexName,
    is_unique AS IsUnique
FROM sys.indexes
WHERE object_id =
    OBJECT_ID(N'dbo.SchoolApprovalHistory')
  AND name IS NOT NULL;
GO

-- Verify current records
SELECT *
FROM dbo.SchoolApprovalHistory
ORDER BY ReviewedAt DESC;
GO
