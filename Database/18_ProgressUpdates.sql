
USE NirmaanXDB;
GO

-- ============================================
-- NirmaanXDB - TABLE 18
-- PROGRESS UPDATES
-- File: Database/18_ProgressUpdates.sql
-- ============================================

-- Verify required parent tables
IF OBJECT_ID(N'dbo.Activities', N'U') IS NULL
   OR OBJECT_ID(N'dbo.Users', N'U') IS NULL
BEGIN
    THROW 50001,
        'Create Activities and Users tables first.',
        1;
END;
GO

-- Create ProgressUpdates table
IF OBJECT_ID(N'dbo.ProgressUpdates', N'U') IS NOT NULL
BEGIN
    PRINT 'ProgressUpdates already exists. No changes made.';
END
ELSE
BEGIN
    CREATE TABLE dbo.ProgressUpdates
    (
        ProgressUpdateID INT IDENTITY(1,1) NOT NULL,

        ActivityID INT NOT NULL,

        UpdatedBy INT NOT NULL,

        ProgressPercentage TINYINT NOT NULL,

        UpdateDescription NVARCHAR(1000) NOT NULL,

        EvidencePath NVARCHAR(500) NULL,

        UpdatedAt DATETIME2(3) NOT NULL
            CONSTRAINT DF_ProgressUpdates_UpdatedAt
            DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_ProgressUpdates
            PRIMARY KEY (ProgressUpdateID),

        CONSTRAINT FK_ProgressUpdates_Activities
            FOREIGN KEY (ActivityID)
            REFERENCES dbo.Activities(ActivityID),

        CONSTRAINT FK_ProgressUpdates_Users
            FOREIGN KEY (UpdatedBy)
            REFERENCES dbo.Users(UserID),

        CONSTRAINT CK_ProgressUpdates_Percentage
            CHECK (
                ProgressPercentage BETWEEN 0 AND 100
            ),

        CONSTRAINT CK_ProgressUpdates_Description
            CHECK (
                LEN(LTRIM(RTRIM(UpdateDescription))) > 0
            ),

        CONSTRAINT CK_ProgressUpdates_EvidencePath
            CHECK (
                EvidencePath IS NULL
                OR LEN(LTRIM(RTRIM(EvidencePath))) > 0
            )
    );

    -- Activity-wise progress timeline
    CREATE INDEX IX_ProgressUpdates_ActivityID
        ON dbo.ProgressUpdates
        (ActivityID, UpdatedAt DESC, ProgressUpdateID DESC);

    -- User-wise progress updates
    CREATE INDEX IX_ProgressUpdates_UpdatedBy
        ON dbo.ProgressUpdates(UpdatedBy);

    PRINT 'ProgressUpdates created successfully.';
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
  AND TABLE_NAME = 'ProgressUpdates'
ORDER BY ORDINAL_POSITION;
GO

-- Verify foreign keys
SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable
FROM sys.foreign_keys AS fk
WHERE fk.parent_object_id =
    OBJECT_ID(N'dbo.ProgressUpdates');
GO

-- Verify indexes
SELECT
    name AS IndexName,
    is_unique AS IsUnique
FROM sys.indexes
WHERE object_id =
    OBJECT_ID(N'dbo.ProgressUpdates')
  AND name IS NOT NULL;
GO

-- Verify current records
SELECT *
FROM dbo.ProgressUpdates
ORDER BY UpdatedAt DESC, ProgressUpdateID DESC;
GO
