-- Create database
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'testdb')
BEGIN
    CREATE DATABASE testdb;
END
GO

USE testdb;
GO

-- Create a test table
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'users')
BEGIN
    CREATE TABLE users (
        id INT IDENTITY(1,1) PRIMARY KEY,
        username NVARCHAR(50) NOT NULL,
        email NVARCHAR(100) NOT NULL,
        created_at DATETIME DEFAULT GETDATE()
    );
END
GO

-- Insert some test data
IF NOT EXISTS (SELECT * FROM users)
BEGIN
    INSERT INTO users (username, email) VALUES 
        ('john_doe', 'john@example.com'),
        ('jane_smith', 'jane@example.com'),
        ('bob_wilson', 'bob@example.com');
END
GO

-- Create a stored procedure for testing
IF EXISTS (SELECT * FROM sys.procedures WHERE name = 'GetAllUsers')
    DROP PROCEDURE GetAllUsers;
GO

CREATE PROCEDURE GetAllUsers
AS
BEGIN
    SELECT id, username, email, created_at 
    FROM users 
    ORDER BY id;
END
GO

-- Verify data
SELECT 'Database setup complete!' AS Status;
SELECT COUNT(*) AS UserCount FROM users;
GO
