
USE NirmaanXDB;
GO

-- ============================================
-- NirmaanXDB - TABLE 16
-- SUPPORT COMMITMENTS
-- File: Database/16_SupportCommitments.sql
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

-- Create SupportCommitments table
IF OBJECT_ID(N'dbo.SupportCommitments', N'U') IS NOT NULL
BEGIN
    PRINT 'SupportCommitments already exists. No changes made.';
END
ELSE
BEGIN
    CREATE TABLE dbo.SupportCommitments
    (
        SupportID INT IDENTITY(1,1) NOT NULL,

        RequirementID INT NOT NULL,

        SupporterUserID INT NOT NULL,

        SupportType NVARCHAR(30) NOT NULL,

        Description NVARCHAR(1000) NOT NULL,

        CommitmentStatus NVARCHAR(30) NOT NULL
            CONSTRAINT DF_SupportCommitments_Status
            DEFAULT (N'Proposed'),

        CommitmentDate DATETIME2(3) NOT NULL
            CONSTRAINT DF_SupportCommitments_Date
            DEFAULT (SYSUTCDATETIME()),

        Remarks NVARCHAR(1000) NULL,

        CONSTRAINT PK_SupportCommitments
            PRIMARY KEY (SupportID),

        CONSTRAINT FK_SupportCommitments_Requirements
            FOREIGN KEY (RequirementID)
            REFERENCES dbo.Requirements(RequirementID),

        CONSTRAINT FK_SupportCommitments_Users
            FOREIGN KEY (SupporterUserID)
            REFERENCES dbo.Users(UserID),

        CONSTRAINT CK_SupportCommitments_Type
            CHECK (
                SupportType IN
                (
                    N'Materials',
                    N'Equipment',
                    N'Furniture',
                    N'Services',
                    N'Financial',
                    N'Other'
                )
            ),

        CONSTRAINT CK_SupportCommitments_Status
            CHECK (
                CommitmentStatus IN
                (
                    N'Proposed',
                    N'Accepted',
                    N'InProgress',
                    N'Fulfilled',
                    N'Cancelled',
                    N'Rejected'
                )
            ),

        CONSTRAINT CK_SupportCommitments_Description
            CHECK (
                LEN(LTRIM(RTRIM(Description))) > 0
            ),

        CONSTRAINT CK_SupportCommitments_Remarks
            CHECK (
                CommitmentStatus NOT IN
                (
                    N'Cancelled',
                    N'Rejected'
                )
                OR NULLIF(
                    LTRIM(RTRIM(Remarks)), N''
                ) IS NOT NULL
            )
    );

    -- Requirement-wise support commitments
    CREATE INDEX IX_SupportCommitments_RequirementID
        ON dbo.SupportCommitments
        (RequirementID, CommitmentDate DESC);

    -- Supporter-wise commitments
    CREATE INDEX IX_SupportCommitments_SupporterUserID
        ON dbo.SupportCommitments(SupporterUserID);

    -- Filter commitments by status
    CREATE INDEX IX_SupportCommitments_Status
        ON dbo.SupportCommitments(CommitmentStatus);

    PRINT 'SupportCommitments created successfully.';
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
  AND TABLE_NAME = 'SupportCommitments'
ORDER BY ORDINAL_POSITION;
GO

-- Verify foreign keys
SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable
FROM sys.foreign_keys AS fk
WHERE fk.parent_object_id =
    OBJECT_ID(N'dbo.SupportCommitments');
GO

-- Verify indexes
SELECT
    name AS IndexName,
    is_unique AS IsUnique
FROM sys.indexes
WHERE object_id =
    OBJECT_ID(N'dbo.SupportCommitments')
  AND name IS NOT NULL;
GO

-- Verify existing records
SELECT *
FROM dbo.SupportCommitments
ORDER BY CommitmentDate DESC;
GO
