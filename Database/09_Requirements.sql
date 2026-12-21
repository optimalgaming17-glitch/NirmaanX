
USE NirmaanXDB;
GO

-- ============================================
-- NirmaanXDB - TABLE 09
-- REQUIREMENTS
-- File: Database/09_Requirements.sql
-- ============================================

-- Verify parent tables
IF OBJECT_ID(N'dbo.Schools', N'U') IS NULL
   OR OBJECT_ID(N'dbo.RequirementCategories', N'U') IS NULL
   OR OBJECT_ID(N'dbo.Users', N'U') IS NULL
BEGIN
    THROW 50001,
        'Create Schools, RequirementCategories and Users first.',
        1;
END;
GO

-- Create Requirements table
IF OBJECT_ID(N'dbo.Requirements', N'U') IS NOT NULL
BEGIN
    PRINT 'Requirements table already exists. No changes made.';
END
ELSE
BEGIN
    CREATE TABLE dbo.Requirements
    (
        RequirementID INT IDENTITY(1,1) NOT NULL,

        SchoolID INT NOT NULL,

        CategoryID INT NOT NULL,

        SubmittedBy INT NOT NULL,

        Title NVARCHAR(200) NOT NULL,

        Description NVARCHAR(MAX) NOT NULL,

        Severity NVARCHAR(20) NOT NULL,

        Urgency NVARCHAR(20) NOT NULL,

        BeneficiaryCount INT NOT NULL,

        RequirementStatus NVARCHAR(30) NOT NULL
            CONSTRAINT DF_Requirements_Status
            DEFAULT (N'Draft'),

        SubmittedAt DATETIME2(3) NULL,

        CreatedAt DATETIME2(3) NOT NULL
            CONSTRAINT DF_Requirements_CreatedAt
            DEFAULT (SYSUTCDATETIME()),

        UpdatedAt DATETIME2(3) NULL,

        RowVersion ROWVERSION NOT NULL,

        CONSTRAINT PK_Requirements
            PRIMARY KEY (RequirementID),

        CONSTRAINT FK_Requirements_Schools
            FOREIGN KEY (SchoolID)
            REFERENCES dbo.Schools(SchoolID),

        CONSTRAINT FK_Requirements_Categories
            FOREIGN KEY (CategoryID)
            REFERENCES dbo.RequirementCategories(CategoryID),

        CONSTRAINT FK_Requirements_Users
            FOREIGN KEY (SubmittedBy)
            REFERENCES dbo.Users(UserID),

        CONSTRAINT CK_Requirements_Title
            CHECK (
                LEN(LTRIM(RTRIM(Title))) > 0
            ),

        CONSTRAINT CK_Requirements_Description
            CHECK (
                LEN(LTRIM(RTRIM(Description))) > 0
            ),

        CONSTRAINT CK_Requirements_Severity
            CHECK (
                Severity IN
                (
                    N'Low',
                    N'Medium',
                    N'High',
                    N'Critical'
                )
            ),

        CONSTRAINT CK_Requirements_Urgency
            CHECK (
                Urgency IN
                (
                    N'Low',
                    N'Medium',
                    N'High',
                    N'Immediate'
                )
            ),

        CONSTRAINT CK_Requirements_Beneficiaries
            CHECK (BeneficiaryCount > 0),

        CONSTRAINT CK_Requirements_Status
            CHECK (
                RequirementStatus IN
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

        CONSTRAINT CK_Requirements_SubmittedAt
            CHECK (
                (
                    RequirementStatus = N'Draft'
                    AND SubmittedAt IS NULL
                )
                OR
                (
                    RequirementStatus <> N'Draft'
                    AND SubmittedAt IS NOT NULL
                )
            )
    );

    -- School-wise requirement lookup
    CREATE INDEX IX_Requirements_SchoolID
        ON dbo.Requirements
        (SchoolID, CreatedAt DESC);

    -- Filter requirements by status
    CREATE INDEX IX_Requirements_Status
        ON dbo.Requirements(RequirementStatus);

    -- Filter by category
    CREATE INDEX IX_Requirements_CategoryID
        ON dbo.Requirements(CategoryID);

    -- User-wise submitted requirements
    CREATE INDEX IX_Requirements_SubmittedBy
        ON dbo.Requirements(SubmittedBy);

    PRINT 'Requirements table created successfully.';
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
  AND TABLE_NAME = 'Requirements'
ORDER BY ORDINAL_POSITION;
GO

-- Verify foreign keys
SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable
FROM sys.foreign_keys AS fk
WHERE fk.parent_object_id =
    OBJECT_ID(N'dbo.Requirements');
GO

-- Verify indexes
SELECT
    name AS IndexName,
    is_unique AS IsUnique
FROM sys.indexes
WHERE object_id =
    OBJECT_ID(N'dbo.Requirements')
  AND name IS NOT NULL;
GO

-- Verify current records
SELECT *
FROM dbo.Requirements
ORDER BY CreatedAt DESC;
GO
