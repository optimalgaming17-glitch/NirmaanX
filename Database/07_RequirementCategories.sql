
USE NirmaanXDB;
GO

-- ============================================
-- NirmaanXDB - TABLE 07
-- REQUIREMENT CATEGORIES
-- File: Database/07_RequirementCategories.sql
-- ============================================

IF OBJECT_ID(N'dbo.RequirementCategories', N'U') IS NOT NULL
BEGIN
    PRINT 'RequirementCategories already exists. No changes made.';
END
ELSE
BEGIN
    CREATE TABLE dbo.RequirementCategories
    (
        CategoryID INT IDENTITY(1,1) NOT NULL,

        CategoryName NVARCHAR(100) NOT NULL,

        Description NVARCHAR(300) NULL,

        IsActive BIT NOT NULL
            CONSTRAINT DF_RequirementCategories_IsActive
            DEFAULT (1),

        CreatedAt DATETIME2(3) NOT NULL
            CONSTRAINT DF_RequirementCategories_CreatedAt
            DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_RequirementCategories
            PRIMARY KEY (CategoryID),

        CONSTRAINT UQ_RequirementCategories_CategoryName
            UNIQUE (CategoryName),

        CONSTRAINT CK_RequirementCategories_CategoryName
            CHECK (
                LEN(LTRIM(RTRIM(CategoryName))) > 0
            )
    );

    PRINT 'RequirementCategories created successfully.';
END;
GO

-- ============================================
-- INSERT DEFAULT SCHOOL NEED CATEGORIES
-- ============================================

INSERT INTO dbo.RequirementCategories
    (CategoryName, Description)
SELECT v.CategoryName, v.Description
FROM (VALUES

    (N'Drinking Water',
     N'Safe drinking water and purification facilities'),

    (N'Toilets and Sanitation',
     N'Toilets, hygiene and sanitation facilities'),

    (N'Classroom Infrastructure',
     N'Classroom construction, repair and maintenance'),

    (N'Furniture',
     N'Desks, benches, chairs and storage furniture'),

    (N'Electricity and Lighting',
     N'Electrical connections, lighting and wiring'),

    (N'Digital Learning Equipment',
     N'Computers, projectors and digital learning devices'),

    (N'Library Resources',
     N'Books, shelves and library learning materials'),

    (N'Science Laboratory',
     N'Laboratory equipment and science facilities'),

    (N'Sports and Playground',
     N'Sports equipment and playground infrastructure'),

    (N'School Safety',
     N'Fire safety, boundary walls and other safety needs'),

    (N'Accessibility',
     N'Ramps and accessible school facilities'),

    (N'Building Maintenance',
     N'Roof repairs, walls and general building maintenance')

) AS v(CategoryName, Description)
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.RequirementCategories AS c
    WHERE c.CategoryName = v.CategoryName
);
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
  AND TABLE_NAME = 'RequirementCategories'
ORDER BY ORDINAL_POSITION;
GO

-- Verify inserted categories
SELECT
    CategoryID,
    CategoryName,
    IsActive
FROM dbo.RequirementCategories
ORDER BY CategoryID;
GO

-- Count categories
SELECT COUNT(*) AS TotalCategories
FROM dbo.RequirementCategories;
GO
