
USE NirmaanXDB;
GO

-- ============================================
-- NirmaanXDB - TABLE 17
-- ACTIVITIES
-- File: Database/17_Activities.sql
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

-- Create Activities table
IF OBJECT_ID(N'dbo.Activities', N'U') IS NOT NULL
BEGIN
    PRINT 'Activities already exists. No changes made.';
END
ELSE
BEGIN
    CREATE TABLE dbo.Activities
    (
        ActivityID INT IDENTITY(1,1) NOT NULL,

        RequirementID INT NOT NULL,

        ActivityTitle NVARCHAR(200) NOT NULL,

        Description NVARCHAR(1000) NULL,

        AssignedTo INT NULL,

        StartDate DATE NULL,

        ExpectedEndDate DATE NULL,

        ActivityStatus NVARCHAR(30) NOT NULL
            CONSTRAINT DF_Activities_Status
            DEFAULT (N'Planned'),

        CreatedAt DATETIME2(3) NOT NULL
            CONSTRAINT DF_Activities_CreatedAt
            DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_Activities
            PRIMARY KEY (ActivityID),

        CONSTRAINT FK_Activities_Requirements
            FOREIGN KEY (RequirementID)
            REFERENCES dbo.Requirements(RequirementID),

        CONSTRAINT FK_Activities_Users
            FOREIGN KEY (AssignedTo)
            REFERENCES dbo.Users(UserID),

        CONSTRAINT CK_Activities_Title
            CHECK (
                LEN(LTRIM(RTRIM(ActivityTitle))) > 0
            ),

        CONSTRAINT CK_Activities_Status
            CHECK (
                ActivityStatus IN
                (
                    N'Planned',
                    N'InProgress',
                    N'OnHold',
                    N'Completed',
                    N'Cancelled'
                )
            ),

        CONSTRAINT CK_Activities_DateRange
            CHECK (
                StartDate IS NULL
                OR ExpectedEndDate IS NULL
                OR ExpectedEndDate >= StartDate
            )
    );

    -- Requirement-wise activity lookup
    CREATE INDEX IX_Activities_RequirementID
        ON dbo.Activities
        (RequirementID, CreatedAt DESC);

    -- User-wise assigned activities
    CREATE INDEX IX_Activities_AssignedTo
        ON dbo.Activities(AssignedTo)
        WHERE AssignedTo IS NOT NULL;

    -- Activity status filtering
    CREATE INDEX IX_Activities_Status
        ON dbo.Activities(ActivityStatus);

    -- Upcoming deadlines
    CREATE INDEX IX_Activities_ExpectedEndDate
        ON dbo.Activities(ExpectedEndDate)
        WHERE ExpectedEndDate IS NOT NULL;

    PRINT 'Activities created successfully.';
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
  AND TABLE_NAME = 'Activities'
ORDER BY ORDINAL_POSITION;
GO

-- Verify foreign keys
SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable
FROM sys.foreign_keys AS fk
WHERE fk.parent_object_id =
    OBJECT_ID(N'dbo.Activities');
GO

-- Verify indexes
SELECT
    name AS IndexName,
    is_unique AS IsUnique
FROM sys.indexes
WHERE object_id =
    OBJECT_ID(N'dbo.Activities')
  AND name IS NOT NULL;
GO

-- Verify current records
SELECT *
FROM dbo.Activities
ORDER BY CreatedAt DESC;
GO
