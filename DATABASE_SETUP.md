# Manual Database Initialization Guide

If the automatic database initialization fails, you can initialize it manually using one of these methods:

## Method 1: Python Script (Recommended)

The Python script is the most reliable method and works with SQL Server 2022.

### Prerequisites

**If using uv (macOS/modern Python manager):**
```bash
# Create virtual environment (if not already created)
uv venv

# Install pyodbc in the venv
uv pip install pyodbc
```

**If using standard Python:**
```bash
pip3 install pyodbc
```

### Run the script

**With uv:**
```bash
# uv automatically uses the .venv/ if it exists
uv run python init_db.py
```

**With standard Python:**
```bash
python3 init_db.py
```

This will:
- Wait for SQL Server to be ready
- Create the `testdb` database
- Create the `users` table
- Insert 3 test users
- Create a stored procedure

## Method 2: Using sqlcmd (if available in container)

### Find the sqlcmd path
```bash
# Check for mssql-tools18 (SQL Server 2022)
docker exec sqlserver ls /opt/mssql-tools18/bin/sqlcmd

# Or check for mssql-tools (older versions)
docker exec sqlserver ls /opt/mssql-tools/bin/sqlcmd
```

### Run the SQL script
```bash
# If using mssql-tools18 (add -C flag for trust certificate)
docker exec -i sqlserver /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U sa -P 'YourStrong@Password123' -C < init-db.sql

# If using mssql-tools
docker exec -i sqlserver /opt/mssql-tools/bin/sqlcmd \
  -S localhost -U sa -P 'YourStrong@Password123' < init-db.sql
```

## Method 3: Interactive SQL Commands

```bash
# Connect to SQL Server interactively
docker exec -it sqlserver /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U sa -P 'YourStrong@Password123' -C

# Then run these commands:
CREATE DATABASE testdb;
GO
USE testdb;
GO
CREATE TABLE users (
    id INT IDENTITY(1,1) PRIMARY KEY,
    username NVARCHAR(50) NOT NULL,
    email NVARCHAR(100) NOT NULL,
    created_at DATETIME DEFAULT GETDATE()
);
GO
INSERT INTO users (username, email) VALUES 
    ('john_doe', 'john@example.com'),
    ('jane_smith', 'jane@example.com'),
    ('bob_wilson', 'bob@example.com');
GO
SELECT * FROM users;
GO
EXIT
```

## Method 4: From Host Machine (if you have sqlcmd installed)

If you have SQL Server command-line tools installed on your host:

```bash
sqlcmd -S localhost,1433 -U sa -P 'YourStrong@Password123' -i init-db.sql
```

## Verify Database Setup

After initialization, verify with:

**Using uv:**
```bash
# uv automatically uses .venv/ if it exists
uv run python -c "
import pyodbc
conn = pyodbc.connect(
    'DRIVER={ODBC Driver 18 for SQL Server};'
    'SERVER=localhost,1433;'
    'UID=sa;'
    'PWD=YourStrong@Password123;'
    'DATABASE=testdb;'
    'TrustServerCertificate=yes'
)
cursor = conn.cursor()
cursor.execute('SELECT COUNT(*) FROM users')
print(f'Users in database: {cursor.fetchone()[0]}')
conn.close()
"
```

**Using standard Python:**
```bash
python3 -c "
import pyodbc
conn = pyodbc.connect(
    'DRIVER={ODBC Driver 18 for SQL Server};'
    'SERVER=localhost,1433;'
    'UID=sa;'
    'PWD=YourStrong@Password123;'
    'DATABASE=testdb;'
    'TrustServerCertificate=yes'
)
cursor = conn.cursor()
cursor.execute('SELECT COUNT(*) FROM users')
print(f'Users in database: {cursor.fetchone()[0]}')
conn.close()
"
```

Or visit your test page: http://localhost:8080/index.php/test

## Troubleshooting

### "pyodbc not found"

**With uv:**
```bash
# Create venv if needed
uv venv

# Install pyodbc
uv pip install pyodbc
```

**With standard Python:**
```bash
pip3 install pyodbc
```

### "Can't open driver"
Install ODBC drivers for your operating system:
- **Ubuntu/Debian**: `apt-get install unixodbc-dev`
- **macOS**: `brew install unixodbc`
- **Windows**: Usually pre-installed

### "Connection refused"
Make sure SQL Server container is running:
```bash
docker ps | grep sqlserver
docker logs sqlserver
```

### Check if SQL Server is listening
```bash
docker exec sqlserver netstat -an | grep 1433
```
