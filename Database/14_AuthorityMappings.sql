
USE NirmaanXDB;
GO

-- ============================================
-- NirmaanXDB - TABLE 14
-- AUTHORITY MAPPINGS
-- File: Database/14_AuthorityMappings.sql
-- ============================================

-- Verify required parent table
IF OBJECT_ID(N'dbo.RequirementCategories', N'U') IS NULL
BEGIN
    THROW 50001,
        'Create RequirementCategories table first.',
        1;
END;
GO

-- Create AuthorityMappings table
IF OBJECT_ID(N'dbo.AuthorityMappings', N'U') IS NOT NULL
BEGIN
    PRINT 'AuthorityMappings already exists. No changes made.';
END
ELSE
BEGIN
    CREATE TABLE dbo.AuthorityMappings
    (
        MappingID INT IDENTITY(1,1) NOT NULL,

        CategoryID INT NOT NULL,

        District NVARCHAR(100) NOT NULL,

        DepartmentName NVARCHAR(200) NOT NULL,

        AuthorityName NVARCHAR(200) NOT NULL,

        ContactDetails NVARCHAR(500) NULL,

        IsActive BIT NOT NULL
            CONSTRAINT DF_AuthorityMappings_IsActive
            DEFAULT (1),

        CreatedAt DATETIME2(3) NOT NULL
            CONSTRAINT DF_AuthorityMappings_CreatedAt
            DEFAULT (SYSUTCDATETIME()),

        UpdatedAt DATETIME2(3) NULL,

        CONSTRAINT PK_AuthorityMappings
            PRIMARY KEY (MappingID),

        CONSTRAINT FK_AuthorityMappings_Categories
            FOREIGN KEY (CategoryID)
            REFERENCES dbo.RequirementCategories(CategoryID),

        CONSTRAINT CK_AuthorityMappings_District
            CHECK (
                LEN(LTRIM(RTRIM(District))) > 0
            ),

        CONSTRAINT CK_AuthorityMappings_Department
            CHECK (
                LEN(LTRIM(RTRIM(DepartmentName))) > 0
            ),

        CONSTRAINT CK_AuthorityMappings_Authority
            CHECK (
                LEN(LTRIM(RTRIM(AuthorityName))) > 0
            ),

        CONSTRAINT UQ_AuthorityMappings_Combination
            UNIQUE
            (
                CategoryID,
                District,
                DepartmentName,
                AuthorityName
            )
    );

    -- Faster category and district matching
    CREATE INDEX IX_AuthorityMappings_CategoryDistrict
        ON dbo.AuthorityMappings
        (CategoryID, District, IsActive);

    -- Faster district-wise lookup
    CREATE INDEX IX_AuthorityMappings_District
        ON dbo.AuthorityMappings(District);

    PRINT 'AuthorityMappings created successfully.';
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
  AND TABLE_NAME = 'AuthorityMappings'
ORDER BY ORDINAL_POSITION;
GO

-- Verify foreign keys
SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable
FROM sys.foreign_keys AS fk
WHERE fk.parent_object_id =
    OBJECT_ID(N'dbo.AuthorityMappings');
GO

-- Verify indexes
SELECT
    name AS IndexName,
    is_unique AS IsUnique
FROM sys.indexes
WHERE object_id =
    OBJECT_ID(N'dbo.AuthorityMappings')
  AND name IS NOT NULL;
GO

-- Verify current records
SELECT *
FROM dbo.AuthorityMappings
ORDER BY District, DepartmentName;
GO



USE NirmaanXDB;
GO

SELECT
    OBJECT_ID('dbo.AuthorityMappings', 'U')
    AS TableObjectID;
GO
