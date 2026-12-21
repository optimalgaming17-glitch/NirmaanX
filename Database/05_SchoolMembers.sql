
USE NirmaanXDB;
GO

-- ============================================
-- NirmaanXDB - TABLE 05: SCHOOLMEMBERS
-- File: Database/05_SchoolMembers.sql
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

-- Create SchoolMembers table
IF OBJECT_ID(N'dbo.SchoolMembers', N'U') IS NOT NULL
BEGIN
    PRINT 'SchoolMembers table already exists. No changes made.';
END
ELSE
BEGIN
    CREATE TABLE dbo.SchoolMembers
    (
        SchoolMemberID INT IDENTITY(1,1) NOT NULL,

        SchoolID INT NOT NULL,

        UserID INT NOT NULL,

        Designation NVARCHAR(100) NULL,

        IsPrimary BIT NOT NULL
            CONSTRAINT DF_SchoolMembers_IsPrimary
            DEFAULT (0),

        IsActive BIT NOT NULL
            CONSTRAINT DF_SchoolMembers_IsActive
            DEFAULT (1),

        JoinedAt DATETIME2(3) NOT NULL
            CONSTRAINT DF_SchoolMembers_JoinedAt
            DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_SchoolMembers
            PRIMARY KEY (SchoolMemberID),

        CONSTRAINT UQ_SchoolMembers_School_User
            UNIQUE (SchoolID, UserID),

        CONSTRAINT FK_SchoolMembers_Schools
            FOREIGN KEY (SchoolID)
            REFERENCES dbo.Schools(SchoolID),

        CONSTRAINT FK_SchoolMembers_Users
            FOREIGN KEY (UserID)
            REFERENCES dbo.Users(UserID)
    );

    -- Faster lookup by UserID
    CREATE INDEX IX_SchoolMembers_UserID
        ON dbo.SchoolMembers(UserID);

    -- Only one active primary member per school
    CREATE UNIQUE INDEX UX_SchoolMembers_Primary
        ON dbo.SchoolMembers(SchoolID)
        WHERE IsPrimary = 1 AND IsActive = 1;

    PRINT 'SchoolMembers table created successfully.';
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
  AND TABLE_NAME = 'SchoolMembers'
ORDER BY ORDINAL_POSITION;
GO

-- Verify foreign keys
SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable
FROM sys.foreign_keys AS fk
WHERE fk.parent_object_id = OBJECT_ID(N'dbo.SchoolMembers');
GO

-- Verify indexes
SELECT
    name AS IndexName,
    is_unique AS IsUnique
FROM sys.indexes
WHERE object_id = OBJECT_ID(N'dbo.SchoolMembers')
  AND name IS NOT NULL;
GO

-- Verify records
SELECT * FROM dbo.SchoolMembers;
GO
