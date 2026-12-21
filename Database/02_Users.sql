
USE NirmaanXDB;
GO

-- ============================================
-- NirmaanXDB - TABLE 02: USERS
-- File: Database/02_Users.sql
-- ============================================

IF OBJECT_ID(N'dbo.Users', N'U') IS NOT NULL
BEGIN
    PRINT 'Users table already exists. No changes made.';
END
ELSE
BEGIN
    CREATE TABLE dbo.Users
    (
        UserID INT IDENTITY(1,1) NOT NULL,

        FullName NVARCHAR(100) NOT NULL,

        Email NVARCHAR(150) NOT NULL,

        PasswordHash NVARCHAR(255) NOT NULL,

        Phone NVARCHAR(15) NULL,

        IsActive BIT NOT NULL
            CONSTRAINT DF_Users_IsActive
            DEFAULT (1),

        CreatedAt DATETIME2(3) NOT NULL
            CONSTRAINT DF_Users_CreatedAt
            DEFAULT (SYSUTCDATETIME()),

        UpdatedAt DATETIME2(3) NULL,

        RowVersion ROWVERSION NOT NULL,

        CONSTRAINT PK_Users
            PRIMARY KEY (UserID),

        CONSTRAINT UQ_Users_Email
            UNIQUE (Email),

        CONSTRAINT CK_Users_FullName
            CHECK (
                LEN(LTRIM(RTRIM(FullName))) > 0
            ),

        CONSTRAINT CK_Users_Email
            CHECK (
                LEN(LTRIM(RTRIM(Email))) > 0
            ),

        CONSTRAINT CK_Users_PasswordHash
            CHECK (
                LEN(LTRIM(RTRIM(PasswordHash))) > 0
            )
    );

    PRINT 'Users table created successfully.';
END;
GO

-- ============================================
-- VERIFY TABLE STRUCTURE
-- ============================================

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME = 'Users'
ORDER BY ORDINAL_POSITION;
GO

-- Verify existing users (initially empty)
SELECT
    UserID,
    FullName,
    Email,
    Phone,
    IsActive,
    CreatedAt
FROM dbo.Users;
GO
