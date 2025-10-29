#!/bin/bash

echo "================================================"
echo "  Diagnostic Script - Checking for Errors"
echo "================================================"
echo ""

echo "1. Checking Apache error logs..."
echo "-----------------------------------"
docker exec php-codeigniter tail -50 /var/log/apache2/error.log
echo ""

echo "2. Checking PHP error logs..."
echo "-----------------------------------"
docker exec php-codeigniter tail -50 /var/log/apache2/error.log | grep -i php
echo ""

echo "3. Testing PHP syntax..."
echo "-----------------------------------"
docker exec php-codeigniter php -l /var/www/html/codeigniter/application/controllers/test.php
docker exec php-codeigniter php -l /var/www/html/codeigniter/application/views/test_view.php
echo ""

echo "4. Checking file permissions..."
echo "-----------------------------------"
docker exec php-codeigniter ls -la /var/www/html/codeigniter/application/controllers/
docker exec php-codeigniter ls -la /var/www/html/codeigniter/application/views/
echo ""

echo "5. Testing database connection..."
echo "-----------------------------------"
docker exec php-codeigniter php -r "
try {
    \$dbh = new PDO('dblib:host=sqlserver:1433;dbname=testdb', 'sa', 'YourStrong@Password123');
    echo 'PDO_DBLIB connection: OK\n';
    \$stmt = \$dbh->query('SELECT @@VERSION');
    echo 'Query test: OK\n';
} catch (PDOException \$e) {
    echo 'PDO_DBLIB Error: ' . \$e->getMessage() . '\n';
}
"
echo ""

echo "6. Checking PHP extensions..."
echo "-----------------------------------"
docker exec php-codeigniter php -m | grep -E 'pdo|dblib|odbc|mssql'
echo ""

echo "7. Testing CodeIgniter bootstrap..."
echo "-----------------------------------"
docker exec php-codeigniter php -r "
define('BASEPATH', '/var/www/html/codeigniter/system/');
define('ENVIRONMENT', 'development');
error_reporting(E_ALL);
ini_set('display_errors', 1);
require_once('/var/www/html/codeigniter/application/config/database.php');
echo 'Database config loaded: OK\n';
print_r(\$db['default']);
"
echo ""

echo "8. Creating a simple test file..."
echo "-----------------------------------"
docker exec php-codeigniter bash -c 'cat > /var/www/html/codeigniter/test_simple.php << '\''EOF'\''
<?php
error_reporting(E_ALL);
ini_set("display_errors", 1);
echo "PHP is working!<br>";
echo "PHP Version: " . phpversion() . "<br>";

try {
    $dbh = new PDO("dblib:host=sqlserver:1433;dbname=testdb", "sa", "YourStrong@Password123");
    echo "Database connection: OK<br>";
} catch (PDOException $e) {
    echo "Database Error: " . $e->getMessage() . "<br>";
}
?>
EOF'
echo ""
echo "Test this URL in your browser: http://localhost:8080/test_simple.php"
echo ""
