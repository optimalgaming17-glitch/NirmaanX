
USE NirmaanXDB;
GO

-- ============================================
-- NirmaanXDB - TABLE 03: USERROLES
-- File: Database/03_UserRoles.sql
-- ============================================

-- Check parent tables
IF OBJECT_ID(N'dbo.Users', N'U') IS NULL
   OR OBJECT_ID(N'dbo.Roles', N'U') IS NULL
BEGIN
    THROW 50001,
        'Create Users and Roles tables first.',
        1;
END;
GO

-- Create UserRoles table
IF OBJECT_ID(N'dbo.UserRoles', N'U') IS NOT NULL
BEGIN
    PRINT 'UserRoles table already exists. No changes made.';
END
ELSE
BEGIN
    CREATE TABLE dbo.UserRoles
    (
        UserRoleID INT IDENTITY(1,1) NOT NULL,

        UserID INT NOT NULL,

        RoleID INT NOT NULL,

        AssignedAt DATETIME2(3) NOT NULL
            CONSTRAINT DF_UserRoles_AssignedAt
            DEFAULT (SYSUTCDATETIME()),

        AssignedBy INT NULL,

        CONSTRAINT PK_UserRoles
            PRIMARY KEY (UserRoleID),

        CONSTRAINT UQ_UserRoles_User_Role
            UNIQUE (UserID, RoleID),

        CONSTRAINT FK_UserRoles_Users
            FOREIGN KEY (UserID)
            REFERENCES dbo.Users(UserID),

        CONSTRAINT FK_UserRoles_Roles
            FOREIGN KEY (RoleID)
            REFERENCES dbo.Roles(RoleID),

        CONSTRAINT FK_UserRoles_AssignedBy
            FOREIGN KEY (AssignedBy)
            REFERENCES dbo.Users(UserID)
    );

    CREATE INDEX IX_UserRoles_RoleID
        ON dbo.UserRoles(RoleID);

    CREATE INDEX IX_UserRoles_AssignedBy
        ON dbo.UserRoles(AssignedBy)
        WHERE AssignedBy IS NOT NULL;

    PRINT 'UserRoles table created successfully.';
END;
GO

-- ============================================
-- VERIFY FOREIGN KEY RELATIONSHIPS
-- ============================================

SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable
FROM sys.foreign_keys AS fk
WHERE fk.parent_object_id = OBJECT_ID(N'dbo.UserRoles');
GO

-- Verify table columns
SELECT
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME = 'UserRoles'
ORDER BY ORDINAL_POSITION;
GO

-- Verify current records
SELECT * FROM dbo.UserRoles;
GO
