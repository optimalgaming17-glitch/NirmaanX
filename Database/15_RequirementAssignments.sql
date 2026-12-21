
USE NirmaanXDB;
GO

-- ============================================
-- NirmaanXDB - TABLE 15
-- REQUIREMENT ASSIGNMENTS
-- File: Database/15_RequirementAssignments.sql
-- ============================================

-- Verify required parent tables
IF OBJECT_ID(N'dbo.Requirements', N'U') IS NULL
   OR OBJECT_ID(N'dbo.AuthorityMappings', N'U') IS NULL
   OR OBJECT_ID(N'dbo.Users', N'U') IS NULL
BEGIN
    THROW 50001,
        'Create Requirements, AuthorityMappings and Users first.',
        1;
END;
GO

-- Create RequirementAssignments table
IF OBJECT_ID(N'dbo.RequirementAssignments', N'U') IS NOT NULL
BEGIN
    PRINT 'RequirementAssignments already exists. No changes made.';
END
ELSE
BEGIN
    CREATE TABLE dbo.RequirementAssignments
    (
        AssignmentID INT IDENTITY(1,1) NOT NULL,

        RequirementID INT NOT NULL,

        MappingID INT NULL,

        AssignedToUserID INT NULL,

        AssignedBy INT NOT NULL,

        AssignedAt DATETIME2(3) NOT NULL
            CONSTRAINT DF_RequirementAssignments_AssignedAt
            DEFAULT (SYSUTCDATETIME()),

        AssignmentStatus NVARCHAR(30) NOT NULL
            CONSTRAINT DF_RequirementAssignments_Status
            DEFAULT (N'Assigned'),

        Remarks NVARCHAR(1000) NULL,

        CONSTRAINT PK_RequirementAssignments
            PRIMARY KEY (AssignmentID),

        CONSTRAINT FK_RequirementAssignments_Requirements
            FOREIGN KEY (RequirementID)
            REFERENCES dbo.Requirements(RequirementID),

        CONSTRAINT FK_RequirementAssignments_Mappings
            FOREIGN KEY (MappingID)
            REFERENCES dbo.AuthorityMappings(MappingID),

        CONSTRAINT FK_RequirementAssignments_AssignedTo
            FOREIGN KEY (AssignedToUserID)
            REFERENCES dbo.Users(UserID),

        CONSTRAINT FK_RequirementAssignments_AssignedBy
            FOREIGN KEY (AssignedBy)
            REFERENCES dbo.Users(UserID),

        CONSTRAINT CK_RequirementAssignments_Target
            CHECK (
                MappingID IS NOT NULL
                OR AssignedToUserID IS NOT NULL
            ),

        CONSTRAINT CK_RequirementAssignments_Status
            CHECK (
                AssignmentStatus IN
                (
                    N'Assigned',
                    N'Accepted',
                    N'InProgress',
                    N'Completed',
                    N'Cancelled'
                )
            ),

        CONSTRAINT CK_RequirementAssignments_Remarks
            CHECK (
                AssignmentStatus <> N'Cancelled'
                OR NULLIF(
                    LTRIM(RTRIM(Remarks)), N''
                ) IS NOT NULL
            )
    );

    -- Requirement-wise assignments
    CREATE INDEX IX_RequirementAssignments_RequirementID
        ON dbo.RequirementAssignments
        (RequirementID, AssignedAt DESC);

    -- Assigned user workload
    CREATE INDEX IX_RequirementAssignments_AssignedTo
        ON dbo.RequirementAssignments(AssignedToUserID)
        WHERE AssignedToUserID IS NOT NULL;

    -- Authority mapping lookup
    CREATE INDEX IX_RequirementAssignments_MappingID
        ON dbo.RequirementAssignments(MappingID)
        WHERE MappingID IS NOT NULL;

    -- Assignment status filtering
    CREATE INDEX IX_RequirementAssignments_Status
        ON dbo.RequirementAssignments(AssignmentStatus);

    -- Lookup assignments created by user
    CREATE INDEX IX_RequirementAssignments_AssignedBy
        ON dbo.RequirementAssignments(AssignedBy);

    PRINT 'RequirementAssignments created successfully.';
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
  AND TABLE_NAME = 'RequirementAssignments'
ORDER BY ORDINAL_POSITION;
GO

-- Verify foreign keys
SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable
FROM sys.foreign_keys AS fk
WHERE fk.parent_object_id =
    OBJECT_ID(N'dbo.RequirementAssignments');
GO

-- Verify indexes
SELECT
    name AS IndexName,
    is_unique AS IsUnique
FROM sys.indexes
WHERE object_id =
    OBJECT_ID(N'dbo.RequirementAssignments')
  AND name IS NOT NULL;
GO

-- Verify existing records
SELECT *
FROM dbo.RequirementAssignments
ORDER BY AssignedAt DESC;
GO



USE NirmaanXDB;
GO

SELECT COUNT(*) AS TotalTables
FROM sys.tables
WHERE schema_id = SCHEMA_ID('dbo');
GO

SELECT
    OBJECT_ID('dbo.RequirementAssignments', 'U')
        AS AssignmentTableID;
GO
