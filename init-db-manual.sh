#!/bin/bash

echo "Manual Database Initialization Script"
echo "======================================"
echo ""
echo "This script will initialize the database by executing SQL commands"
echo "directly in the SQL Server container."
echo ""

# Wait for SQL Server to be ready
echo "Waiting for SQL Server to start..."
sleep 10

echo "Checking SQL Server status..."
docker logs sqlserver 2>&1 | tail -20

echo ""
echo "Attempting to initialize database..."
echo ""

# Execute SQL commands using docker exec with inline SQL
docker exec sqlserver bash -c "cat > /tmp/init.sql << 'EOF'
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

SELECT 'Database setup complete!' AS Status;
SELECT COUNT(*) AS UserCount FROM users;
GO
EOF
"

# Now execute the SQL file
echo "Executing SQL commands..."

# Try mssql-tools18 first (SQL Server 2022)
if docker exec sqlserver test -f /opt/mssql-tools18/bin/sqlcmd; then
    echo "Using mssql-tools18..."
    docker exec sqlserver /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P 'YourStrong@Password123' -C -i /tmp/init.sql
    EXIT_CODE=$?
# Try mssql-tools (older versions)
elif docker exec sqlserver test -f /opt/mssql-tools/bin/sqlcmd; then
    echo "Using mssql-tools..."
    docker exec sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'YourStrong@Password123' -i /tmp/init.sql
    EXIT_CODE=$?
else
    echo "ERROR: sqlcmd not found in container!"
    echo ""
    echo "You can install it manually with:"
    echo "  docker exec -u root sqlserver bash -c 'curl https://packages.microsoft.com/keys/microsoft.asc | apt-key add - && curl https://packages.microsoft.com/config/ubuntu/20.04/prod.list > /etc/apt/sources.list.d/mssql-release.list && apt-get update && ACCEPT_EULA=Y apt-get install -y mssql-tools18 && ln -s /opt/mssql-tools18/bin/* /usr/local/bin/'"
    echo ""
    echo "Or you can initialize the database manually using a SQL client."
    exit 1
fi

if [ $EXIT_CODE -eq 0 ]; then
    echo ""
    echo "✓ Database initialized successfully!"
    echo ""
    echo "You can now access the test page at:"
    echo "  http://localhost:8080/index.php/test"
else
    echo ""
    echo "✗ Database initialization failed!"
    echo "Check the output above for errors."
    exit 1
fi
