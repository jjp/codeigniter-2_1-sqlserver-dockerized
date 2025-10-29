# PHP 5.3.28 + CodeIgniter 2.1.0 + SQL Server Docker Setup

This setup provides a Docker environment for running PHP 5.3.28 with CodeIgniter 2.1.0 connected to a SQL Server 2022 database with **volume mounts for live development**.

## Components

- **PHP Container**: Ubuntu 14.04 with PHP 5.3.28, Apache2, and SQL Server client libraries
- **SQL Server Container**: Microsoft SQL Server 2022
- **Volume Mount**: Local `./app/` directory mounted to container for live code editing
- **FreeTDS**: Open-source TDS protocol implementation for SQL Server connectivity

### About FreeTDS

**Why FreeTDS?**

FreeTDS is an open-source implementation of the Tabular Data Stream (TDS) protocol used by Microsoft SQL Server. In this setup, we use FreeTDS because:

1. **PHP 5.3 Compatibility**: Microsoft's official SQL Server drivers (SQLSRV) require PHP 7.0+. Since this project uses PHP 5.3.28, we need FreeTDS as an alternative.

2. **Linux Support**: FreeTDS provides SQL Server connectivity on Linux systems where native Microsoft drivers weren't originally available or well-supported.

3. **PDO Integration**: FreeTDS works with PHP's PDO (PHP Data Objects) through the `pdo_dblib` extension, providing a standardized database interface.

4. **Protocol Translation**: FreeTDS translates between the TDS protocol (used by SQL Server) and the client application, enabling communication between PHP and SQL Server 2022.

**How It's Used:**

In this setup:
- **FreeTDS packages**: `freetds-dev`, `freetds-bin`, `tdsodbc` provide the TDS protocol libraries
- **PHP extension**: `php5-sybase` provides `pdo_dblib`, which uses FreeTDS to connect to SQL Server
- **Configuration**: `/etc/freetds/freetds.conf` configures TDS protocol version (8.0 for modern SQL Server)
- **Connection string**: PHP connects using `dblib:host=sqlserver:1433;dbname=testdb`

**Alternative:**

For modern PHP projects (7.0+), Microsoft's official SQLSRV extension is recommended. However, for legacy PHP 5.3 applications like this one, FreeTDS remains the standard solution.

## Prerequisites

- Docker
- Docker Compose
- Python 3 (for database initialization)
  - **macOS with uv**: The setup script will auto-detect and use `uv`
  - **Standard Python**: Works with pip/pip3

## Project Structure

After setup, your project will look like this:

```
your-project/
├── Dockerfile
├── docker-compose.yml
├── setup.sh
├── init-db.sql
├── database.php
├── config.php
├── test_controller.php
├── test_view.php
├── .htaccess
├── README.md
└── app/                          # ← Your CodeIgniter application (mounted volume)
    ├── application/
    │   ├── config/
    │   │   ├── database.php
    │   │   └── config.php
    │   ├── controllers/
    │   │   └── test.php
    │   ├── views/
    │   │   └── test_view.php
    │   └── ...
    ├── system/
    ├── index.php
    └── .htaccess
```

## Quick Start (Automated Setup)

The easiest way to get started:

```bash
chmod +x setup.sh
./setup.sh
```

This script will:
1. Download CodeIgniter 2.1.0 and set up the `./app/` directory
2. Copy configuration files (database.php, config.php, test files)
3. Build and start Docker containers
4. Initialize the SQL Server database with test data

After setup completes, visit **http://localhost:8080/index.php/test** to verify everything works!

## Development Workflow

**Key Feature**: Your application code is in the `./app/` directory and is mounted as a volume in the container. This means:

✅ **Edit files locally** in `./app/` using your favorite IDE  
✅ **Changes appear instantly** - just refresh your browser  
✅ **No rebuild needed** - develop without Docker rebuilds  

```bash
# Edit a controller
vim ./app/application/controllers/test.php

# Refresh browser - changes are live!
```

## Manual Setup Instructions

If you prefer to set up manually:

### 1. Set Up Application Directory

Download and extract CodeIgniter 2.1.0 to the `./app/` directory:

```bash
# Download CodeIgniter
wget https://github.com/bcit-ci/CodeIgniter/archive/refs/tags/v2.1.0.zip -O codeigniter.zip

# Extract to app directory
mkdir -p app
unzip codeigniter.zip
mv CodeIgniter-2.1.0/* app/
rm -rf CodeIgniter-2.1.0 codeigniter.zip

# Copy configuration files
cp database.php app/application/config/database.php
cp config.php app/application/config/config.php
cp .htaccess app/.htaccess

# Copy test files
cp test_controller.php app/application/controllers/test.php
cp test_view.php app/application/views/test_view.php
```

### 2. Build and Start the Containers

```bash
# Build and start both containers
docker-compose up -d --build

# Check container status
docker-compose ps
```

### 2. Initialize the Database

Wait for SQL Server to be ready (about 30 seconds), then run:

```bash
docker exec -i sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'YourStrong@Password123' < init-db.sql
```

### 3. Access Your Application

Open your browser and navigate to:

**Test Pages:**
- **Main Test Page:** http://localhost:8080/index.php/test  
  Shows PHP version, CodeIgniter version, database connection status, and displays users from the test table
  
- **Detailed Database Test:** http://localhost:8080/index.php/test/db_test  
  Comprehensive database tests including connection, version info, queries, and insert operations
  
- **PHP Info:** http://localhost:8080/index.php/test/phpinfo  
  Full PHP configuration information

- **CodeIgniter Welcome:** http://localhost:8080  
  Default CodeIgniter welcome page

## What Gets Created

The setup creates:

1. **Database:** `testdb` on SQL Server
2. **Table:** `users` with sample data (3 test users)
3. **Test Controller:** `/application/controllers/test.php`
4. **Test View:** `/application/views/test_view.php`

### Sample Database Schema

```sql
CREATE TABLE users (
    id INT IDENTITY(1,1) PRIMARY KEY,
    username NVARCHAR(50) NOT NULL,
    email NVARCHAR(100) NOT NULL,
    created_at DATETIME DEFAULT GETDATE()
);
```

## Volume Mounts Explained

The `docker-compose.yml` file mounts your local `./app/` directory to `/var/www/html/codeigniter` in the container:

```yaml
volumes:
  - ./app:/var/www/html/codeigniter
```

**Benefits:**
- 🔄 **Live reload**: Edit files on your host machine, see changes immediately
- 💾 **Persistent**: Your code survives container restarts
- 🛠️ **IDE support**: Use your favorite editor/IDE on your local machine
- 🚀 **Fast development**: No need to rebuild Docker images for code changes

**Note**: If you modify PHP configuration or install new packages, you'll need to rebuild:
```bash
docker-compose down
docker-compose up -d --build
```

## SQL Server Connection Methods

The Dockerfile includes support for multiple SQL Server connection methods:

### Method 1: FreeTDS with PDO_DBLIB (Default - Recommended for PHP 5.3)
- Uses `pdo_dblib` extension provided by `php5-sybase` package
- Configuration in `/etc/freetds/freetds.conf`
- TDS protocol version 8.0 (compatible with SQL Server 2022)
- Set `dbdriver` to `pdo` in CodeIgniter config
- Connection string: `dblib:host=sqlserver:1433;dbname=testdb`

**Advantages:**
- Most reliable for PHP 5.3
- Well-tested and stable
- Works with both named instances and default instances
- UTF-8 support configured

### Method 2: ODBC (Alternative)
- Uses `odbc` driver with FreeTDS backend
- Configuration in `/etc/odbcinst.ini` and `/etc/odbc.ini`
- Set `dbdriver` to `odbc` in CodeIgniter config

**When to use:**
- If PDO_DBLIB has issues with your specific queries
- If you need more control over ODBC-specific settings

## Technical Architecture

### Connection Flow

```
PHP Application (CodeIgniter)
        ↓
   PDO Interface
        ↓
  pdo_dblib extension
        ↓
   FreeTDS Library
        ↓
  TDS Protocol (port 1433)
        ↓
SQL Server 2022 Container
```

### Key Configuration Files

**FreeTDS Configuration** (`/etc/freetds/freetds.conf`):
```ini
[global]
    tds version = 8.0
    client charset = UTF-8

[sqlserver]
    host = sqlserver
    port = 1433
    tds version = 8.0
```

**CodeIgniter Database** (`./app/application/config/database.php`):
```php
$db['default']['hostname'] = 'dblib:host=sqlserver:1433;dbname=testdb';
$db['default']['dbdriver'] = 'pdo';
```

### TDS Protocol Versions

FreeTDS supports multiple TDS versions:
- **4.2**: SQL Server 6.5
- **5.0**: SQL Server 7.0
- **7.0**: SQL Server 2000
- **7.1**: SQL Server 2000 SP1+
- **7.2**: SQL Server 2005
- **7.3**: SQL Server 2008
- **7.4**: SQL Server 2012+
- **8.0**: Modern SQL Server (2017+) - **Used in this setup**

We use TDS 8.0 for maximum compatibility with SQL Server 2022.

## Testing the Database Connection

Create a test PHP file to verify the connection:

```bash
docker exec -it php-codeigniter bash
cat > /var/www/html/codeigniter/test_db.php << 'EOF'
<?php
// Test using PDO_DBLIB
try {
    $dbh = new PDO('dblib:host=sqlserver:1433;dbname=your_database', 'sa', 'YourStrong@Password123');
    echo "Database connection successful!\n";
    $stmt = $dbh->query('SELECT @@VERSION');
    while ($row = $stmt->fetch()) {
        print_r($row);
    }
} catch (PDOException $e) {
    echo "Connection failed: " . $e->getMessage() . "\n";
}

// Test using ODBC
try {
    $conn = odbc_connect('Driver={FreeTDS};Server=sqlserver;Port=1433;Database=your_database;', 'sa', 'YourStrong@Password123');
    if ($conn) {
        echo "ODBC connection successful!\n";
        odbc_close($conn);
    }
} catch (Exception $e) {
    echo "ODBC connection failed: " . $e->getMessage() . "\n";
}
?>
EOF
php /var/www/html/codeigniter/test_db.php
```

## Configuration Files

### Important Configuration Locations

- **FreeTDS Config**: `/etc/freetds/freetds.conf`
- **ODBC Config**: `/etc/odbcinst.ini`
- **PHP Config**: `/etc/php5/apache2/php.ini` and `/etc/php5/cli/php.ini`
- **CodeIgniter**: `/var/www/html/codeigniter/`

### Environment Variables

You can modify these in `docker-compose.yml`:

- `DB_HOST`: SQL Server hostname (default: sqlserver)
- `DB_PORT`: SQL Server port (default: 1433)
- `DB_USER`: Database username (default: sa)
- `DB_PASSWORD`: Database password
- `DB_NAME`: Database name

## Troubleshooting

### sqlcmd Not Found Error

SQL Server 2022 containers don't include `sqlcmd` by default. If you see an error like:
```
exec: "/opt/mssql-tools/bin/sqlcmd": no such file or directory
```

Use one of these alternative approaches:

**Option 1: Use the manual initialization script**
```bash
chmod +x init-db-manual.sh
./init-db-manual.sh
```

**Option 2: Use Python script (requires pymssql)**
```bash
pip3 install pymssql
python3 init-db.py
```

**Option 3: Install sqlcmd in the container**
```bash
docker exec -u root sqlserver bash -c '
  curl https://packages.microsoft.com/keys/microsoft.asc | apt-key add - &&
  curl https://packages.microsoft.com/config/ubuntu/20.04/prod.list > /etc/apt/sources.list.d/mssql-release.list &&
  apt-get update &&
  ACCEPT_EULA=Y apt-get install -y mssql-tools18 unixodbc-dev &&
  ln -s /opt/mssql-tools18/bin/* /usr/local/bin/
'
```

Then run the setup script again:
```bash
./setup.sh
```

**Option 4: Manual SQL execution**

You can also connect using any SQL Server client (Azure Data Studio, SQL Server Management Studio, etc.) and run the SQL from `init-db.sql` manually.

### Connection Issues

1. **Check SQL Server is running:**
   ```bash
   docker logs sqlserver
   ```

2. **Verify network connectivity:**
   ```bash
   docker exec -it php-codeigniter ping sqlserver
   ```

3. **Test FreeTDS connection:**
   ```bash
   docker exec -it php-codeigniter tsql -H sqlserver -p 1433 -U sa -P 'YourStrong@Password123'
   ```
   
   If successful, you'll see a `1>` prompt. Test with:
   ```sql
   SELECT @@VERSION
   GO
   ```

4. **Check PHP extensions:**
   ```bash
   docker exec -it php-codeigniter php -m | grep -E 'pdo|odbc|dblib'
   ```
   
   Should see: `pdo_dblib`, `pdo_mysql`, `odbc`

5. **Test PDO_DBLIB from PHP:**
   ```bash
   docker exec php-codeigniter php -r "
   try {
       \$pdo = new PDO('dblib:host=sqlserver:1433;dbname=testdb', 'sa', 'YourStrong@Password123');
       echo 'PDO connection: SUCCESS\n';
       \$stmt = \$pdo->query('SELECT COUNT(*) as cnt FROM users');
       \$row = \$stmt->fetch(PDO::FETCH_ASSOC);
       echo 'Users in DB: ' . \$row['cnt'] . '\n';
   } catch (Exception \$e) {
       echo 'ERROR: ' . \$e->getMessage() . '\n';
   }
   "
   ```

6. **Check FreeTDS configuration:**
   ```bash
   docker exec php-codeigniter cat /etc/freetds/freetds.conf
   ```
   
   Should show TDS version 8.0 and UTF-8 charset.

7. **View FreeTDS log (if debugging):**
   ```bash
   # Enable FreeTDS logging (adds to freetds.conf)
   docker exec php-codeigniter bash -c 'echo "    dump file = /tmp/freetds.log" >> /etc/freetds/freetds.conf'
   docker exec php-codeigniter bash -c 'echo "    debug flags = 0xffff" >> /etc/freetds/freetds.conf'
   
   # Restart Apache and make a request
   docker-compose restart php-codeigniter
   
   # View log
   docker exec php-codeigniter tail -f /tmp/freetds.log
   ```

### Common Issues

- **"Login failed for user 'sa'"**: Check password in docker-compose.yml
- **"Unable to connect"**: Ensure both containers are on the same network
- **"Driver not found"**: Verify ODBC driver installation with `odbcinst -q -d`

## Security Note

**Important**: Change the default SA password in `docker-compose.yml` before deploying to production!

## Stopping the Containers

```bash
docker-compose down

# To remove volumes as well
docker-compose down -v
```

## Additional Notes

- PHP 5.3 and Ubuntu 14.04 are both end-of-life and should not be used in production
- This setup is intended for legacy application maintenance only
- Consider upgrading to PHP 8.x and CodeIgniter 4.x for new projects
- The SQL Server driver for PHP 5.3 uses FreeTDS as the official Microsoft drivers require PHP 7.0+

## Resources and Documentation

### FreeTDS
- **Official Website**: https://www.freetds.org/
- **User Guide**: https://www.freetds.org/userguide/
- **Configuration**: https://www.freetds.org/userguide/freetdsconf.html
- **TDS Protocol Versions**: https://www.freetds.org/userguide/choosingtdsprotocol.html

### CodeIgniter 2
- **Documentation**: https://codeigniter.com/userguide2/
- **Database Guide**: https://codeigniter.com/userguide2/database/index.html
- **Active Record**: https://codeigniter.com/userguide2/database/active_record.html

### PHP
- **PHP 5.3 Documentation**: https://www.php.net/manual/en/ (archived)
- **PDO Documentation**: https://www.php.net/manual/en/book.pdo.php
- **PDO_DBLIB**: https://www.php.net/manual/en/ref.pdo-dblib.php

### SQL Server
- **SQL Server on Linux**: https://learn.microsoft.com/en-us/sql/linux/
- **Docker Images**: https://hub.docker.com/_/microsoft-mssql-server
