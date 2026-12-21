
USE NirmaanXDB;
GO

-- ============================================
-- NirmaanXDB - TABLE 19
-- IMPACT RECORDS
-- File: Database/19_ImpactRecords.sql
-- ============================================

-- Verify required parent tables
IF OBJECT_ID(N'dbo.Requirements', N'U') IS NULL
   OR OBJECT_ID(N'dbo.Activities', N'U') IS NULL
   OR OBJECT_ID(N'dbo.Users', N'U') IS NULL
BEGIN
    THROW 50001,
        'Create Requirements, Activities and Users first.',
        1;
END;
GO

-- Create ImpactRecords table
IF OBJECT_ID(N'dbo.ImpactRecords', N'U') IS NOT NULL
BEGIN
    PRINT 'ImpactRecords already exists. No changes made.';
END
ELSE
BEGIN
    CREATE TABLE dbo.ImpactRecords
    (
        ImpactID INT IDENTITY(1,1) NOT NULL,

        RequirementID INT NOT NULL,

        ActivityID INT NULL,

        BeneficiariesReached INT NOT NULL,

        OutcomeDescription NVARCHAR(1500) NOT NULL,

        CompletionDate DATE NOT NULL,

        ImpactRemarks NVARCHAR(1000) NULL,

        RecordedBy INT NOT NULL,

        RecordedAt DATETIME2(3) NOT NULL
            CONSTRAINT DF_ImpactRecords_RecordedAt
            DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_ImpactRecords
            PRIMARY KEY (ImpactID),

        CONSTRAINT FK_ImpactRecords_Requirements
            FOREIGN KEY (RequirementID)
            REFERENCES dbo.Requirements(RequirementID),

        CONSTRAINT FK_ImpactRecords_Activities
            FOREIGN KEY (ActivityID)
            REFERENCES dbo.Activities(ActivityID),

        CONSTRAINT FK_ImpactRecords_Users
            FOREIGN KEY (RecordedBy)
            REFERENCES dbo.Users(UserID),

        CONSTRAINT CK_ImpactRecords_Beneficiaries
            CHECK (BeneficiariesReached > 0),

        CONSTRAINT CK_ImpactRecords_Outcome
            CHECK (
                LEN(LTRIM(RTRIM(OutcomeDescription))) > 0
            )
    );

    -- Requirement-wise impact lookup
    CREATE INDEX IX_ImpactRecords_RequirementID
        ON dbo.ImpactRecords
        (RequirementID, RecordedAt DESC);

    -- Activity-wise impact lookup
    CREATE INDEX IX_ImpactRecords_ActivityID
        ON dbo.ImpactRecords(ActivityID)
        WHERE ActivityID IS NOT NULL;

    -- User-wise impact records
    CREATE INDEX IX_ImpactRecords_RecordedBy
        ON dbo.ImpactRecords(RecordedBy);

    -- Completion date reporting
    CREATE INDEX IX_ImpactRecords_CompletionDate
        ON dbo.ImpactRecords(CompletionDate);

    PRINT 'ImpactRecords created successfully.';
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
  AND TABLE_NAME = 'ImpactRecords'
ORDER BY ORDINAL_POSITION;
GO

-- Verify foreign keys
SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable
FROM sys.foreign_keys AS fk
WHERE fk.parent_object_id =
    OBJECT_ID(N'dbo.ImpactRecords');
GO

-- Verify indexes
SELECT
    name AS IndexName,
    is_unique AS IsUnique
FROM sys.indexes
WHERE object_id =
    OBJECT_ID(N'dbo.ImpactRecords')
  AND name IS NOT NULL;
GO

-- Verify current records
SELECT *
FROM dbo.ImpactRecords
ORDER BY RecordedAt DESC;
GO
