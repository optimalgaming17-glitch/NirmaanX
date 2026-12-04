
-- ==========================================
-- NirmaanX Database Creation
-- Project: NirmaanX
-- Database: NirmaanXDB
-- ==========================================

USE master;
GO

IF DB_ID('NirmaanXDB') IS NULL
BEGIN
    CREATE DATABASE NirmaanXDB;
    PRINT 'NirmaanXDB created successfully!';
END
ELSE
BEGIN
    PRINT 'NirmaanXDB already exists.';
END;
GO

USE NirmaanXDB;
GO

SELECT
    DB_NAME() AS CurrentDatabase,
    GETDATE() AS CreatedOrAccessedAt;
GO
