
USE NirmaanXDB;
GO

-- ============================================
-- NirmaanXDB - TABLE 04: SCHOOLS
-- File: Database/04_Schools.sql
-- ============================================

IF OBJECT_ID(N'dbo.Schools', N'U') IS NOT NULL
BEGIN
    PRINT 'Schools table already exists. No changes made.';
END
ELSE
BEGIN
    CREATE TABLE dbo.Schools
    (
        SchoolID INT IDENTITY(1,1) NOT NULL,

        UDISECode VARCHAR(11) NOT NULL,

        SchoolName NVARCHAR(200) NOT NULL,

        SchoolType NVARCHAR(60) NOT NULL,

        Address NVARCHAR(300) NOT NULL,

        VillageOrCity NVARCHAR(100) NULL,

        Taluka NVARCHAR(100) NOT NULL,

        District NVARCHAR(100) NOT NULL,

        State NVARCHAR(100) NOT NULL,

        Pincode VARCHAR(6) NULL,

        ContactNumber NVARCHAR(15) NULL,

        VerificationStatus NVARCHAR(30) NOT NULL
            CONSTRAINT DF_Schools_VerificationStatus
            DEFAULT (N'Pending'),

        CreatedAt DATETIME2(3) NOT NULL
            CONSTRAINT DF_Schools_CreatedAt
            DEFAULT (SYSUTCDATETIME()),

        UpdatedAt DATETIME2(3) NULL,

        RowVersion ROWVERSION NOT NULL,

        CONSTRAINT PK_Schools
            PRIMARY KEY (SchoolID),

        CONSTRAINT UQ_Schools_UDISECode
            UNIQUE (UDISECode),

        CONSTRAINT CK_Schools_UDISECode
            CHECK (
                LEN(UDISECode) = 11
                AND UDISECode NOT LIKE '%[^0-9]%'
            ),

        CONSTRAINT CK_Schools_SchoolName
            CHECK (
                LEN(LTRIM(RTRIM(SchoolName))) > 0
            ),

        CONSTRAINT CK_Schools_VerificationStatus
            CHECK (
                VerificationStatus IN
                (
                    N'Pending',
                    N'Approved',
                    N'Rejected',
                    N'ChangesRequested'
                )
            ),

        CONSTRAINT CK_Schools_Pincode
            CHECK (
                Pincode IS NULL
                OR (
                    LEN(Pincode) = 6
                    AND Pincode NOT LIKE '%[^0-9]%'
                )
            )
    );

    CREATE INDEX IX_Schools_District
        ON dbo.Schools(District);

    CREATE INDEX IX_Schools_VerificationStatus
        ON dbo.Schools(VerificationStatus);

    PRINT 'Schools table created successfully.';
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
  AND TABLE_NAME = 'Schools'
ORDER BY ORDINAL_POSITION;
GO

-- Verify constraints
SELECT
    name AS ConstraintName,
    type_desc AS ConstraintType
FROM sys.objects
WHERE parent_object_id = OBJECT_ID(N'dbo.Schools')
  AND type IN ('PK', 'UQ', 'C', 'D')
ORDER BY type_desc, name;
GO

-- Verify existing records
SELECT
    SchoolID,
    UDISECode,
    SchoolName,
    District,
    State,
    VerificationStatus,
    CreatedAt
FROM dbo.Schools;
GO
