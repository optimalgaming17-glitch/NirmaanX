
USE NirmaanXDB;
GO

-- ============================================
-- NirmaanXDB - TABLE 08
-- FACILITY ASSESSMENTS
-- File: Database/08_FacilityAssessments.sql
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

-- Create FacilityAssessments table
IF OBJECT_ID(N'dbo.FacilityAssessments', N'U') IS NOT NULL
BEGIN
    PRINT 'FacilityAssessments already exists. No changes made.';
END
ELSE
BEGIN
    CREATE TABLE dbo.FacilityAssessments
    (
        AssessmentID INT IDENTITY(1,1) NOT NULL,

        SchoolID INT NOT NULL,

        FacilityName NVARCHAR(150) NOT NULL,

        ConditionDescription NVARCHAR(1000) NOT NULL,

        ConditionStatus NVARCHAR(30) NOT NULL,

        AssessedBy INT NOT NULL,

        AssessmentDate DATETIME2(3) NOT NULL
            CONSTRAINT DF_FacilityAssessments_AssessmentDate
            DEFAULT (SYSUTCDATETIME()),

        Remarks NVARCHAR(500) NULL,

        CONSTRAINT PK_FacilityAssessments
            PRIMARY KEY (AssessmentID),

        CONSTRAINT FK_FacilityAssessments_Schools
            FOREIGN KEY (SchoolID)
            REFERENCES dbo.Schools(SchoolID),

        CONSTRAINT FK_FacilityAssessments_Users
            FOREIGN KEY (AssessedBy)
            REFERENCES dbo.Users(UserID),

        CONSTRAINT CK_FacilityAssessments_ConditionStatus
            CHECK (
                ConditionStatus IN
                (
                    N'Good',
                    N'NeedsRepair',
                    N'NonFunctional',
                    N'Unavailable',
                    N'Unsafe'
                )
            ),

        CONSTRAINT CK_FacilityAssessments_FacilityName
            CHECK (
                LEN(LTRIM(RTRIM(FacilityName))) > 0
            ),

        CONSTRAINT CK_FacilityAssessments_Description
            CHECK (
                LEN(LTRIM(RTRIM(ConditionDescription))) > 0
            )
    );

    -- Faster school-wise assessment lookup
    CREATE INDEX IX_FacilityAssessments_SchoolID
        ON dbo.FacilityAssessments
        (SchoolID, AssessmentDate DESC);

    -- Faster lookup by assessor
    CREATE INDEX IX_FacilityAssessments_AssessedBy
        ON dbo.FacilityAssessments(AssessedBy);

    PRINT 'FacilityAssessments created successfully.';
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
  AND TABLE_NAME = 'FacilityAssessments'
ORDER BY ORDINAL_POSITION;
GO

-- Verify foreign keys
SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable
FROM sys.foreign_keys AS fk
WHERE fk.parent_object_id =
    OBJECT_ID(N'dbo.FacilityAssessments');
GO

-- Verify indexes
SELECT
    name AS IndexName,
    is_unique AS IsUnique
FROM sys.indexes
WHERE object_id =
    OBJECT_ID(N'dbo.FacilityAssessments')
  AND name IS NOT NULL;
GO

-- Verify existing records
SELECT *
FROM dbo.FacilityAssessments
ORDER BY AssessmentDate DESC;
GO
