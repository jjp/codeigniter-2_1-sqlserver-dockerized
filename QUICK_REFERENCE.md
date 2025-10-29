# Quick Reference Guide

## Initial Setup

```bash
chmod +x setup.sh
./setup.sh
```

**If using uv (macOS):** The setup script will automatically create a `.venv/` directory for Python dependencies.

## Project Structure

```
your-project/
├── app/                    # ← Edit files here!
│   ├── application/
│   │   ├── controllers/   # Your controllers
│   │   ├── models/        # Your models
│   │   ├── views/         # Your views
│   │   └── config/        # Configuration files
│   ├── system/            # CodeIgniter core (don't edit)
│   └── index.php          # Entry point
├── Dockerfile
├── docker-compose.yml
└── init-db.sql
```

## Daily Development Workflow

1. **Start containers** (first time or after reboot):
   ```bash
   docker-compose up -d
   ```

2. **Edit code** in `./app/` directory using your IDE

3. **View changes** by refreshing your browser at:
   - http://localhost:8080

4. **Stop containers** when done:
   ```bash
   docker-compose down
   ```

## Common Commands

### Container Management
```bash
# Start containers
docker-compose up -d

# Stop containers
docker-compose down

# Restart containers
docker-compose restart

# View logs
docker-compose logs -f

# View specific service logs
docker-compose logs -f php-codeigniter
docker-compose logs -f sqlserver
```

### Development
```bash
# Restart Apache only (after config changes)
docker-compose restart php-codeigniter

# Access PHP container shell
docker exec -it php-codeigniter bash

# Access SQL Server
docker exec -it sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'YourStrong@Password123'
```

### Database
```bash
# Run SQL file
docker exec -i sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'YourStrong@Password123' < your-script.sql

# Backup database
docker exec sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'YourStrong@Password123' -Q "BACKUP DATABASE testdb TO DISK='/var/opt/mssql/backup/testdb.bak'"

# List databases
docker exec sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'YourStrong@Password123' -Q "SELECT name FROM sys.databases"
```

### Python/uv (if using uv)
```bash
# Reinitialize database
uv run python init_db.py

# Install Python packages
uv pip install <package>

# List installed packages
uv pip list

# Run Python script
uv run python <script.py>

# Activate venv manually (optional)
source .venv/bin/activate
```

## URLs

- **Main test page**: http://localhost:8080/index.php/test
- **Database test**: http://localhost:8080/index.php/test/db_test
- **PHP Info**: http://localhost:8080/index.php/test/phpinfo
- **Welcome page**: http://localhost:8080

## File Locations

### On Your Machine (Edit These!)
- Controllers: `./app/application/controllers/`
- Models: `./app/application/models/`
- Views: `./app/application/views/`
- Config: `./app/application/config/`

### In Container (Mounted from above)
- `/var/www/html/codeigniter/` → maps to `./app/`

## Troubleshooting

### Changes not appearing?
```bash
# Clear any PHP opcode cache
docker-compose restart php-codeigniter

# Check file permissions
ls -la ./app/
```

### Database connection issues?
```bash
# Check SQL Server is running
docker ps

# View SQL Server logs
docker logs sqlserver

# Test connection
docker exec php-codeigniter php -r "try { new PDO('dblib:host=sqlserver:1433;dbname=testdb', 'sa', 'YourStrong@Password123'); echo 'OK'; } catch(Exception \$e) { echo \$e->getMessage(); }"
```

### Apache issues?
```bash
# Check Apache logs
docker exec php-codeigniter tail -f /var/log/apache2/error.log

# Check Apache config
docker exec php-codeigniter apache2ctl -S
```

### Port conflicts?
If port 8080 or 1433 is already in use, edit `docker-compose.yml`:
```yaml
ports:
  - "8081:80"  # Change 8080 to 8081
```

## When to Rebuild

You only need to rebuild the container if you:
- Modify the Dockerfile
- Install new PHP extensions
- Change Apache configuration
- Update system packages

```bash
docker-compose down
docker-compose up -d --build
```

For code changes in `./app/`, just refresh your browser!

## Security Notes

- **Change the SA password** in `docker-compose.yml` before production
- **Don't commit** sensitive passwords to version control
- Use `.env` file for environment-specific settings (create one and add to .gitignore)

## Additional Resources

- CodeIgniter 2 Documentation: https://codeigniter.com/userguide2/
- PHP 5.3 Documentation: https://www.php.net/manual/en/
- FreeTDS Documentation: https://www.freetds.org/
