#!/usr/bin/env python3
import sys
import time
import pyodbc

def wait_for_sql_server(max_attempts=30):
    """Wait for SQL Server to be ready"""
    print("Waiting for SQL Server to be ready...")
    for attempt in range(max_attempts):
        try:
            conn = pyodbc.connect(
                'DRIVER={ODBC Driver 18 for SQL Server};'
                'SERVER=sqlserver;'
                'UID=sa;'
                'PWD=YourStrong@Password123;'
                'TrustServerCertificate=yes'
            )
            conn.close()
            print("✓ SQL Server is ready!")
            return True
        except Exception as e:
            print(f"Attempt {attempt + 1}/{max_attempts}: Waiting... ({str(e)[:50]})")
            time.sleep(2)
    return False

def initialize_database():
    """Initialize the database with test data"""
    try:
        # Connect to SQL Server
        conn = pyodbc.connect(
            'DRIVER={ODBC Driver 18 for SQL Server};'
            'SERVER=sqlserver;'
            'UID=sa;'
            'PWD=YourStrong@Password123;'
            'TrustServerCertificate=yes'
        )
        cursor = conn.cursor()
        
        print("\n1. Creating database 'testdb'...")
        # Check if database exists
        cursor.execute("SELECT name FROM sys.databases WHERE name = 'testdb'")
        if cursor.fetchone():
            print("   Database 'testdb' already exists")
        else:
            cursor.execute("CREATE DATABASE testdb")
            conn.commit()
            print("   ✓ Database 'testdb' created")
        
        # Switch to testdb
        cursor.execute("USE testdb")
        
        print("\n2. Creating table 'users'...")
        # Check if table exists
        cursor.execute("""
            SELECT * FROM INFORMATION_SCHEMA.TABLES 
            WHERE TABLE_NAME = 'users'
        """)
        if cursor.fetchone():
            print("   Table 'users' already exists")
        else:
            cursor.execute("""
                CREATE TABLE users (
                    id INT IDENTITY(1,1) PRIMARY KEY,
                    username NVARCHAR(50) NOT NULL,
                    email NVARCHAR(100) NOT NULL,
                    created_at DATETIME DEFAULT GETDATE()
                )
            """)
            conn.commit()
            print("   ✓ Table 'users' created")
        
        print("\n3. Inserting test data...")
        # Check if data exists
        cursor.execute("SELECT COUNT(*) FROM users")
        count = cursor.fetchone()[0]
        if count > 0:
            print(f"   Table already has {count} users")
        else:
            cursor.execute("""
                INSERT INTO users (username, email) VALUES 
                    ('john_doe', 'john@example.com'),
                    ('jane_smith', 'jane@example.com'),
                    ('bob_wilson', 'bob@example.com')
            """)
            conn.commit()
            print("   ✓ Test data inserted (3 users)")
        
        print("\n4. Creating stored procedure...")
        # Drop if exists
        cursor.execute("""
            IF EXISTS (SELECT * FROM sys.procedures WHERE name = 'GetAllUsers')
                DROP PROCEDURE GetAllUsers
        """)
        cursor.execute("""
            CREATE PROCEDURE GetAllUsers
            AS
            BEGIN
                SELECT id, username, email, created_at 
                FROM users 
                ORDER BY id;
            END
        """)
        conn.commit()
        print("   ✓ Stored procedure 'GetAllUsers' created")
        
        print("\n5. Verifying setup...")
        cursor.execute("SELECT COUNT(*) as UserCount FROM users")
        row = cursor.fetchone()
        print(f"   ✓ Total users in database: {row[0]}")
        
        cursor.close()
        conn.close()
        
        print("\n" + "="*50)
        print("Database initialization completed successfully!")
        print("="*50)
        return True
        
    except Exception as e:
        print(f"\n✗ Error initializing database: {str(e)}")
        import traceback
        traceback.print_exc()
        return False

if __name__ == "__main__":
    print("="*50)
    print("SQL Server Database Initialization Script")
    print("="*50)
    print()
    
    if not wait_for_sql_server():
        print("\n✗ SQL Server did not become ready in time")
        sys.exit(1)
    
    if initialize_database():
        sys.exit(0)
    else:
        sys.exit(1)
