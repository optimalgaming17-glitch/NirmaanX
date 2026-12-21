
USE NirmaanXDB;
GO

-- TABLE 01: ROLES

IF OBJECT_ID('dbo.Roles', 'U') IS NOT NULL
BEGIN
    PRINT 'Roles table already exists. No changes made.';
END
ELSE
BEGIN
    CREATE TABLE dbo.Roles
    (
        RoleID INT IDENTITY(1,1) NOT NULL,
        RoleName NVARCHAR(50) NOT NULL,
        Description NVARCHAR(250) NULL,
        IsActive BIT NOT NULL
            CONSTRAINT DF_Roles_IsActive DEFAULT (1),

        CONSTRAINT PK_Roles
            PRIMARY KEY (RoleID),

        CONSTRAINT UQ_Roles_RoleName
            UNIQUE (RoleName),

        CONSTRAINT CK_Roles_RoleName
            CHECK (LEN(LTRIM(RTRIM(RoleName))) > 0)
    );

    PRINT 'Roles table created successfully.';
END;
GO

-- Insert initial roles only if missing

INSERT INTO dbo.Roles (RoleName, Description)
SELECT v.RoleName, v.Description
FROM (VALUES
    (N'Administrator',
     N'Manages platform and user accounts'),

    (N'School Representative',
     N'Manages school requirements'),

    (N'Verifier',
     N'Verifies submitted requirements'),

    (N'Supporter',
     N'Manages support commitments'),

    (N'Authority Representative',
     N'Coordinates assigned requirements')
) AS v(RoleName, Description)
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.Roles AS r
    WHERE r.RoleName = v.RoleName
);
GO

-- Verify table records
SELECT RoleID, RoleName, Description, IsActive
FROM dbo.Roles
ORDER BY RoleID;
GO
