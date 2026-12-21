
USE NirmaanXDB;
GO

-- ============================================
-- NirmaanXDB - TABLE 12
-- VERIFICATIONS
-- File: Database/12_Verifications.sql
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

-- Create Verifications table
IF OBJECT_ID(N'dbo.Verifications', N'U') IS NOT NULL
BEGIN
    PRINT 'Verifications already exists. No changes made.';
END
ELSE
BEGIN
    CREATE TABLE dbo.Verifications
    (
        VerificationID INT IDENTITY(1,1) NOT NULL,

        RequirementID INT NOT NULL,

        VerifiedBy INT NOT NULL,

        VerificationStatus NVARCHAR(30) NOT NULL,

        Remarks NVARCHAR(1000) NULL,

        VerificationDate DATETIME2(3) NOT NULL
            CONSTRAINT DF_Verifications_VerificationDate
            DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_Verifications
            PRIMARY KEY (VerificationID),

        CONSTRAINT FK_Verifications_Requirements
            FOREIGN KEY (RequirementID)
            REFERENCES dbo.Requirements(RequirementID),

        CONSTRAINT FK_Verifications_Users
            FOREIGN KEY (VerifiedBy)
            REFERENCES dbo.Users(UserID),

        CONSTRAINT CK_Verifications_Status
            CHECK (
                VerificationStatus IN
                (
                    N'Verified',
                    N'Rejected',
                    N'ClarificationRequested'
                )
            ),

        CONSTRAINT CK_Verifications_Remarks
            CHECK (
                VerificationStatus = N'Verified'
                OR NULLIF(
                    LTRIM(RTRIM(Remarks)), N''
                ) IS NOT NULL
            )
    );

    -- Faster verification history lookup
    CREATE INDEX IX_Verifications_RequirementID
        ON dbo.Verifications
        (RequirementID, VerificationDate DESC);

    -- Faster lookup by verifier
    CREATE INDEX IX_Verifications_VerifiedBy
        ON dbo.Verifications(VerifiedBy);

    -- Filter verification decisions
    CREATE INDEX IX_Verifications_Status
        ON dbo.Verifications(VerificationStatus);

    PRINT 'Verifications table created successfully.';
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
  AND TABLE_NAME = 'Verifications'
ORDER BY ORDINAL_POSITION;
GO

-- Verify foreign keys
SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable
FROM sys.foreign_keys AS fk
WHERE fk.parent_object_id =
    OBJECT_ID(N'dbo.Verifications');
GO

-- Verify indexes
SELECT
    name AS IndexName,
    is_unique AS IsUnique
FROM sys.indexes
WHERE object_id =
    OBJECT_ID(N'dbo.Verifications')
  AND name IS NOT NULL;
GO

-- Verify current records
SELECT *
FROM dbo.Verifications
ORDER BY VerificationDate DESC;
GO


USE NirmaanXDB;
GO

SELECT
    OBJECT_ID(
        'dbo.Verifications',
        'U'
    ) AS TableObjectID;
GO
