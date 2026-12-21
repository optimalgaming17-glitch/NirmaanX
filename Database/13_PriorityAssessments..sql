
USE NirmaanXDB;
GO

-- ============================================
-- NirmaanXDB - TABLE 13
-- PRIORITY ASSESSMENTS
-- File: Database/13_PriorityAssessments.sql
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

-- Create PriorityAssessments table
IF OBJECT_ID(N'dbo.PriorityAssessments', N'U') IS NOT NULL
BEGIN
    PRINT 'PriorityAssessments already exists. No changes made.';
END
ELSE
BEGIN
    CREATE TABLE dbo.PriorityAssessments
    (
        PriorityAssessmentID INT IDENTITY(1,1) NOT NULL,

        RequirementID INT NOT NULL,

        SeverityScore TINYINT NOT NULL,

        UrgencyScore TINYINT NOT NULL,

        SafetyRiskScore TINYINT NOT NULL,

        BeneficiaryScore TINYINT NOT NULL,

        FacilityScore TINYINT NOT NULL,

        TotalScore AS
        (
            CONVERT(INT, SeverityScore)
            + CONVERT(INT, UrgencyScore)
            + CONVERT(INT, SafetyRiskScore)
            + CONVERT(INT, BeneficiaryScore)
            + CONVERT(INT, FacilityScore)
        ) PERSISTED,

        PriorityLevel AS
        (
            CONVERT(NVARCHAR(20),
                CASE
                    WHEN (
                        CONVERT(INT, SeverityScore)
                        + CONVERT(INT, UrgencyScore)
                        + CONVERT(INT, SafetyRiskScore)
                        + CONVERT(INT, BeneficiaryScore)
                        + CONVERT(INT, FacilityScore)
                    ) >= 76 THEN N'Critical'

                    WHEN (
                        CONVERT(INT, SeverityScore)
                        + CONVERT(INT, UrgencyScore)
                        + CONVERT(INT, SafetyRiskScore)
                        + CONVERT(INT, BeneficiaryScore)
                        + CONVERT(INT, FacilityScore)
                    ) >= 51 THEN N'High'

                    WHEN (
                        CONVERT(INT, SeverityScore)
                        + CONVERT(INT, UrgencyScore)
                        + CONVERT(INT, SafetyRiskScore)
                        + CONVERT(INT, BeneficiaryScore)
                        + CONVERT(INT, FacilityScore)
                    ) >= 26 THEN N'Medium'

                    ELSE N'Low'
                END
            )
        ) PERSISTED,

        AssessedBy INT NOT NULL,

        AssessedAt DATETIME2(3) NOT NULL
            CONSTRAINT DF_PriorityAssessments_AssessedAt
            DEFAULT (SYSUTCDATETIME()),

        Remarks NVARCHAR(1000) NULL,

        CONSTRAINT PK_PriorityAssessments
            PRIMARY KEY (PriorityAssessmentID),

        CONSTRAINT FK_PriorityAssessments_Requirements
            FOREIGN KEY (RequirementID)
            REFERENCES dbo.Requirements(RequirementID),

        CONSTRAINT FK_PriorityAssessments_Users
            FOREIGN KEY (AssessedBy)
            REFERENCES dbo.Users(UserID),

        CONSTRAINT CK_PriorityAssessments_Severity
            CHECK (SeverityScore BETWEEN 0 AND 20),

        CONSTRAINT CK_PriorityAssessments_Urgency
            CHECK (UrgencyScore BETWEEN 0 AND 20),

        CONSTRAINT CK_PriorityAssessments_Safety
            CHECK (SafetyRiskScore BETWEEN 0 AND 20),

        CONSTRAINT CK_PriorityAssessments_Beneficiary
            CHECK (BeneficiaryScore BETWEEN 0 AND 20),

        CONSTRAINT CK_PriorityAssessments_Facility
            CHECK (FacilityScore BETWEEN 0 AND 20)
    );

    -- Requirement-wise assessment history
    CREATE INDEX IX_PriorityAssessments_RequirementID
        ON dbo.PriorityAssessments
        (RequirementID, AssessedAt DESC);

    -- Filter by calculated priority
    CREATE INDEX IX_PriorityAssessments_PriorityLevel
        ON dbo.PriorityAssessments
        (PriorityLevel, TotalScore DESC);

    -- Assessor-wise lookup
    CREATE INDEX IX_PriorityAssessments_AssessedBy
        ON dbo.PriorityAssessments(AssessedBy);

    PRINT 'PriorityAssessments created successfully.';
END;
GO

-- ============================================
-- VERIFY TABLE STRUCTURE
-- ============================================

SELECT
    c.name AS ColumnName,
    TYPE_NAME(c.user_type_id) AS DataType,
    c.is_computed AS IsComputed
FROM sys.columns AS c
WHERE c.object_id =
    OBJECT_ID(N'dbo.PriorityAssessments')
ORDER BY c.column_id;
GO

-- Verify foreign keys
SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable
FROM sys.foreign_keys AS fk
WHERE fk.parent_object_id =
    OBJECT_ID(N'dbo.PriorityAssessments');
GO

-- Verify indexes
SELECT
    name AS IndexName,
    is_unique AS IsUnique
FROM sys.indexes
WHERE object_id =
    OBJECT_ID(N'dbo.PriorityAssessments')
  AND name IS NOT NULL;
GO

-- Verify current records
SELECT *
FROM dbo.PriorityAssessments
ORDER BY TotalScore DESC;
GO
