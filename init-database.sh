#!/bin/bash

echo "Waiting for SQL Server to be ready..."
sleep 10

echo "Running database initialization script..."

# Try with sqlcmd from mssql-tools18 (SQL Server 2022)
if docker exec -i sqlserver /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P 'YourStrong@Password123' -C -i /docker-entrypoint-initdb.d/init-db.sql 2>/dev/null; then
    echo "✓ Database initialized successfully!"
# Fallback to older path
elif docker exec -i sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'YourStrong@Password123' -i /docker-entrypoint-initdb.d/init-db.sql 2>/dev/null; then
    echo "✓ Database initialized successfully!"
else
    echo "✗ Database initialization failed!"
    exit 1
fi
