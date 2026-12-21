
USE NirmaanXDB;
GO

-- ============================================
-- NirmaanXDB - TABLE 10
-- REQUIREMENT EVIDENCE
-- File: Database/10_RequirementEvidence.sql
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

-- Create RequirementEvidence table
IF OBJECT_ID(N'dbo.RequirementEvidence', N'U') IS NOT NULL
BEGIN
    PRINT 'RequirementEvidence already exists. No changes made.';
END
ELSE
BEGIN
    CREATE TABLE dbo.RequirementEvidence
    (
        EvidenceID INT IDENTITY(1,1) NOT NULL,

        RequirementID INT NOT NULL,

        FileName NVARCHAR(255) NOT NULL,

        FilePath NVARCHAR(500) NOT NULL,

        FileType NVARCHAR(100) NOT NULL,

        FileSizeBytes BIGINT NOT NULL,

        UploadedBy INT NOT NULL,

        UploadedAt DATETIME2(3) NOT NULL
            CONSTRAINT DF_RequirementEvidence_UploadedAt
            DEFAULT (SYSUTCDATETIME()),

        Description NVARCHAR(500) NULL,

        IsActive BIT NOT NULL
            CONSTRAINT DF_RequirementEvidence_IsActive
            DEFAULT (1),

        CONSTRAINT PK_RequirementEvidence
            PRIMARY KEY (EvidenceID),

        CONSTRAINT FK_RequirementEvidence_Requirements
            FOREIGN KEY (RequirementID)
            REFERENCES dbo.Requirements(RequirementID),

        CONSTRAINT FK_RequirementEvidence_Users
            FOREIGN KEY (UploadedBy)
            REFERENCES dbo.Users(UserID),

        CONSTRAINT CK_RequirementEvidence_FileName
            CHECK (
                LEN(LTRIM(RTRIM(FileName))) > 0
            ),

        CONSTRAINT CK_RequirementEvidence_FilePath
            CHECK (
                LEN(LTRIM(RTRIM(FilePath))) > 0
            ),

        CONSTRAINT CK_RequirementEvidence_FileType
            CHECK (
                LEN(LTRIM(RTRIM(FileType))) > 0
            ),

        CONSTRAINT CK_RequirementEvidence_FileSize
            CHECK (FileSizeBytes > 0)
    );

    -- Faster evidence lookup for a requirement
    CREATE INDEX IX_RequirementEvidence_RequirementID
        ON dbo.RequirementEvidence
        (RequirementID, UploadedAt DESC);

    -- Faster lookup by uploader
    CREATE INDEX IX_RequirementEvidence_UploadedBy
        ON dbo.RequirementEvidence(UploadedBy);

    PRINT 'RequirementEvidence created successfully.';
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
  AND TABLE_NAME = 'RequirementEvidence'
ORDER BY ORDINAL_POSITION;
GO

-- Verify foreign keys
SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable
FROM sys.foreign_keys AS fk
WHERE fk.parent_object_id =
    OBJECT_ID(N'dbo.RequirementEvidence');
GO

-- Verify indexes
SELECT
    name AS IndexName,
    is_unique AS IsUnique
FROM sys.indexes
WHERE object_id =
    OBJECT_ID(N'dbo.RequirementEvidence')
  AND name IS NOT NULL;
GO

-- Verify existing records
SELECT *
FROM dbo.RequirementEvidence
ORDER BY UploadedAt DESC;
GO
