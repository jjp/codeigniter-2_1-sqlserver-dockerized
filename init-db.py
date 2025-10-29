#!/usr/bin/env python3
"""
Database initialization script using Python and pymssql
This script doesn't require sqlcmd to be installed in the container
"""

import time
import sys

try:
    import pymssql
except ImportError:
    print("ERROR: pymssql not installed")
    print("Install with: pip3 install pymssql")
    print("Or use the init-db-manual.sh script instead")
    sys.exit(1)

# Connection details
SERVER = 'localhost'
PORT = 1433
USER = 'sa'
PASSWORD = 'YourStrong@Password123'

print("=" * 50)
print("Database Initialization Script")
print("=" * 50)
print()

print("Waiting for SQL Server to be ready...")
time.sleep(10)

print("Connecting to SQL Server...")

max_retries = 10
retry_count = 0
conn = None

while retry_count < max_retries:
    try:
        conn = pymssql.connect(
            server=SERVER,
            port=PORT,
            user=USER,
            password=PASSWORD,
            timeout=5
        )
        print("✓ Connected to SQL Server successfully!")
        break
    except Exception as e:
        retry_count += 1
        if retry_count >= max_retries:
            print(f"✗ Failed to connect after {max_retries} attempts")
            print(f"Error: {e}")
            sys.exit(1)
        print(f"Connection attempt {retry_count}/{max_retries} failed, retrying...")
        time.sleep(5)

try:
    cursor = conn.cursor()
    
    # Create database
    print("\nCreating database 'testdb'...")
    cursor.execute("""
        IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'testdb')
        BEGIN
            CREATE DATABASE testdb;
        END
    """)
    conn.commit()
    print("✓ Database created/verified")
    
    # Switch to testdb
    cursor.close()
    conn.close()
    
    print("Connecting to testdb...")
    conn = pymssql.connect(
        server=SERVER,
        port=PORT,
        user=USER,
        password=PASSWORD,
        database='testdb',
        timeout=5
    )
    cursor = conn.cursor()
    
    # Create table
    print("Creating users table...")
    cursor.execute("""
        IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'users')
        BEGIN
            CREATE TABLE users (
                id INT IDENTITY(1,1) PRIMARY KEY,
                username NVARCHAR(50) NOT NULL,
                email NVARCHAR(100) NOT NULL,
                created_at DATETIME DEFAULT GETDATE()
            );
        END
    """)
    conn.commit()
    print("✓ Table created/verified")
    
    # Check if data exists
    cursor.execute("SELECT COUNT(*) FROM users")
    count = cursor.fetchone()[0]
    
    if count == 0:
        print("Inserting test data...")
        cursor.execute("""
            INSERT INTO users (username, email) VALUES 
                ('john_doe', 'john@example.com'),
                ('jane_smith', 'jane@example.com'),
                ('bob_wilson', 'bob@example.com')
        """)
        conn.commit()
        print("✓ Test data inserted")
    else:
        print(f"✓ Table already contains {count} record(s)")
    
    # Verify
    cursor.execute("SELECT COUNT(*) FROM users")
    final_count = cursor.fetchone()[0]
    
    print()
    print("=" * 50)
    print("✓ Database initialization complete!")
    print(f"✓ Users table contains {final_count} record(s)")
    print("=" * 50)
    print()
    print("You can now access the test page at:")
    print("  http://localhost:8080/index.php/test")
    print()
    
except Exception as e:
    print(f"\n✗ Error during initialization: {e}")
    sys.exit(1)
finally:
    if conn:
        conn.close()
