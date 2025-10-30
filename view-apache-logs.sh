#!/bin/bash

echo "================================================"
echo "  Apache Log Viewer"
echo "================================================"
echo ""

# Check if container is running
if ! docker ps | grep -q php-codeigniter; then
    echo "✗ php-codeigniter container is not running"
    echo "Start it with: docker-compose up -d"
    exit 1
fi

# Function to display menu
show_menu() {
    echo "Select log to view:"
    echo ""
    echo "  1) Access Log (tail -f)"
    echo "  2) Error Log (tail -f)"
    echo "  3) Access Log (last 50 lines)"
    echo "  4) Error Log (last 50 lines)"
    echo "  5) Access Log (full)"
    echo "  6) Error Log (full)"
    echo "  7) Both Apache logs (tail -f)"
    echo "  8) PHP Error Log (tail -f)"
    echo "  9) All logs - Apache + PHP (tail -f)"
    echo " 10) Search logs"
    echo " 11) Clear logs"
    echo " 12) Show log file locations"
    echo "  0) Exit"
    echo ""
}

# Function to search logs
search_logs() {
    echo ""
    read -p "Enter search term: " search_term
    echo ""
    echo "Searching access log..."
    echo "─────────────────────────────────────────────"
    docker exec php-codeigniter grep -i "$search_term" /var/log/apache2/access.log 2>/dev/null || echo "No matches found"
    echo ""
    echo "Searching error log..."
    echo "─────────────────────────────────────────────"
    docker exec php-codeigniter grep -i "$search_term" /var/log/apache2/error.log 2>/dev/null || echo "No matches found"
    echo ""
    echo "Searching PHP error log (if exists)..."
    echo "─────────────────────────────────────────────"
    docker exec php-codeigniter grep -i "$search_term" /var/log/php5/error.log 2>/dev/null || echo "No matches found or file doesn't exist"
    echo ""
}

# Function to show log locations
show_log_locations() {
    echo ""
    echo "Log File Locations"
    echo "================================================"
    echo ""
    
    echo "Apache Access Log:"
    echo "  Container: /var/log/apache2/access.log"
    if docker exec php-codeigniter test -f /var/log/apache2/access.log; then
        SIZE=$(docker exec php-codeigniter du -h /var/log/apache2/access.log | awk '{print $1}')
        LINES=$(docker exec php-codeigniter wc -l /var/log/apache2/access.log | awk '{print $1}')
        echo "  Size: $SIZE ($LINES lines)"
    else
        echo "  Status: Not found"
    fi
    echo ""
    
    echo "Apache Error Log:"
    echo "  Container: /var/log/apache2/error.log"
    if docker exec php-codeigniter test -f /var/log/apache2/error.log; then
        SIZE=$(docker exec php-codeigniter du -h /var/log/apache2/error.log | awk '{print $1}')
        LINES=$(docker exec php-codeigniter wc -l /var/log/apache2/error.log | awk '{print $1}')
        echo "  Size: $SIZE ($LINES lines)"
    else
        echo "  Status: Not found"
    fi
    echo ""
    
    echo "PHP Error Log (if configured):"
    echo "  Common locations:"
    echo "    - /var/log/php5/error.log"
    echo "    - /var/log/php/error.log"
    echo "    - /tmp/php_errors.log"
    
    # Check each location
    for log_path in /var/log/php5/error.log /var/log/php/error.log /tmp/php_errors.log; do
        if docker exec php-codeigniter test -f "$log_path" 2>/dev/null; then
            SIZE=$(docker exec php-codeigniter du -h "$log_path" | awk '{print $1}')
            LINES=$(docker exec php-codeigniter wc -l "$log_path" | awk '{print $1}')
            echo "  ✓ Found: $log_path"
            echo "    Size: $SIZE ($LINES lines)"
        fi
    done
    echo ""
    
    echo "PHP Configuration:"
    echo "─────────────────────────────────────────────"
    docker exec php-codeigniter php -r "
        echo 'error_log: ' . ini_get('error_log') . PHP_EOL;
        echo 'log_errors: ' . (ini_get('log_errors') ? 'On' : 'Off') . PHP_EOL;
        echo 'display_errors: ' . (ini_get('display_errors') ? 'On' : 'Off') . PHP_EOL;
        echo 'error_reporting: ' . ini_get('error_reporting') . PHP_EOL;
    "
    echo ""
    
    echo "CodeIgniter Logs:"
    echo "  Container: /var/www/html/codeigniter/application/logs/"
    echo "  Host: ./app/application/logs/"
    if docker exec php-codeigniter test -d /var/www/html/codeigniter/application/logs 2>/dev/null; then
        COUNT=$(docker exec php-codeigniter ls -1 /var/www/html/codeigniter/application/logs/log-*.php 2>/dev/null | wc -l)
        echo "  Status: $COUNT log file(s) found"
    else
        echo "  Status: Directory not found"
    fi
    echo ""
}

# Function to clear logs
clear_logs() {
    echo ""
    read -p "Are you sure you want to clear Apache logs? (y/N): " confirm
    if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
        docker exec php-codeigniter bash -c "echo '' > /var/log/apache2/access.log"
        docker exec php-codeigniter bash -c "echo '' > /var/log/apache2/error.log"
        
        # Clear PHP error log if it exists
        for log_path in /var/log/php5/error.log /var/log/php/error.log /tmp/php_errors.log; do
            if docker exec php-codeigniter test -f "$log_path" 2>/dev/null; then
                docker exec php-codeigniter bash -c "echo '' > $log_path"
                echo "✓ Cleared: $log_path"
            fi
        done
        
        echo "✓ Apache logs cleared"
    else
        echo "Cancelled"
    fi
    echo ""
}

# If arguments provided, use them directly
if [ $# -gt 0 ]; then
    case "$1" in
        access|a)
            echo "Watching access log (Ctrl+C to exit)..."
            docker exec php-codeigniter tail -f /var/log/apache2/access.log
            ;;
        error|e)
            echo "Watching error log (Ctrl+C to exit)..."
            docker exec php-codeigniter tail -f /var/log/apache2/error.log
            ;;
        php|p)
            echo "Watching PHP error log (Ctrl+C to exit)..."
            # Try common PHP error log locations
            if docker exec php-codeigniter test -f /var/log/php5/error.log; then
                docker exec php-codeigniter tail -f /var/log/php5/error.log
            elif docker exec php-codeigniter test -f /var/log/php/error.log; then
                docker exec php-codeigniter tail -f /var/log/php/error.log
            elif docker exec php-codeigniter test -f /tmp/php_errors.log; then
                docker exec php-codeigniter tail -f /tmp/php_errors.log
            else
                echo "PHP error log not found. Checking PHP configuration..."
                docker exec php-codeigniter php -r "echo 'error_log: ' . ini_get('error_log') . PHP_EOL;"
                echo ""
                echo "PHP errors may be logged to Apache error log instead:"
                docker exec php-codeigniter tail -f /var/log/apache2/error.log | grep "PHP"
            fi
            ;;
        both|b)
            echo "Watching both Apache logs (Ctrl+C to exit)..."
            docker exec php-codeigniter tail -f /var/log/apache2/access.log /var/log/apache2/error.log
            ;;
        all)
            echo "Watching all logs (Ctrl+C to exit)..."
            # Build list of logs to tail
            LOGS="/var/log/apache2/access.log /var/log/apache2/error.log"
            
            # Add PHP log if exists
            for php_log in /var/log/php5/error.log /var/log/php/error.log /tmp/php_errors.log; do
                if docker exec php-codeigniter test -f "$php_log" 2>/dev/null; then
                    LOGS="$LOGS $php_log"
                    break
                fi
            done
            
            docker exec php-codeigniter tail -f $LOGS
            ;;
        search|s)
            search_term="$2"
            if [ -z "$search_term" ]; then
                read -p "Enter search term: " search_term
            fi
            echo "Searching for: $search_term"
            echo ""
            echo "Access log results:"
            echo "─────────────────────────────────────────────"
            docker exec php-codeigniter grep -i "$search_term" /var/log/apache2/access.log 2>/dev/null || echo "No matches"
            echo ""
            echo "Error log results:"
            echo "─────────────────────────────────────────────"
            docker exec php-codeigniter grep -i "$search_term" /var/log/apache2/error.log 2>/dev/null || echo "No matches"
            echo ""
            echo "PHP error log results:"
            echo "─────────────────────────────────────────────"
            for php_log in /var/log/php5/error.log /var/log/php/error.log /tmp/php_errors.log; do
                if docker exec php-codeigniter test -f "$php_log" 2>/dev/null; then
                    docker exec php-codeigniter grep -i "$search_term" "$php_log" 2>/dev/null && break
                fi
            done || echo "No matches or PHP log not found"
            ;;
        locations|l)
            show_log_locations
            ;;
        *)
            echo "Usage: $0 [access|error|php|both|all|search|locations]"
            echo ""
            echo "Examples:"
            echo "  $0 access          # Watch access log"
            echo "  $0 error           # Watch error log"
            echo "  $0 php             # Watch PHP error log"
            echo "  $0 both            # Watch both Apache logs"
            echo "  $0 all             # Watch all logs (Apache + PHP)"
            echo "  $0 search 404      # Search for '404' in logs"
            echo "  $0 locations       # Show log file locations and info"
            exit 1
            ;;
    esac
    exit 0
fi

# Interactive menu
while true; do
    show_menu
    read -p "Enter choice [0-9]: " choice
    echo ""
    
    case $choice in
        1)
            echo "Watching access log (Ctrl+C to exit)..."
            echo "─────────────────────────────────────────────"
            docker exec php-codeigniter tail -f /var/log/apache2/access.log
            ;;
        2)
            echo "Watching error log (Ctrl+C to exit)..."
            echo "─────────────────────────────────────────────"
            docker exec php-codeigniter tail -f /var/log/apache2/error.log
            ;;
        3)
            echo "Access log (last 50 lines):"
            echo "─────────────────────────────────────────────"
            docker exec php-codeigniter tail -50 /var/log/apache2/access.log
            echo ""
            read -p "Press Enter to continue..."
            ;;
        4)
            echo "Error log (last 50 lines):"
            echo "─────────────────────────────────────────────"
            docker exec php-codeigniter tail -50 /var/log/apache2/error.log
            echo ""
            read -p "Press Enter to continue..."
            ;;
        5)
            echo "Full access log:"
            echo "─────────────────────────────────────────────"
            docker exec php-codeigniter cat /var/log/apache2/access.log
            echo ""
            read -p "Press Enter to continue..."
            ;;
        6)
            echo "Full error log:"
            echo "─────────────────────────────────────────────"
            docker exec php-codeigniter cat /var/log/apache2/error.log
            echo ""
            read -p "Press Enter to continue..."
            ;;
        7)
            echo "Watching both Apache logs (Ctrl+C to exit)..."
            echo "─────────────────────────────────────────────"
            docker exec php-codeigniter tail -f /var/log/apache2/access.log /var/log/apache2/error.log
            ;;
        8)
            echo "Watching PHP error log (Ctrl+C to exit)..."
            echo "─────────────────────────────────────────────"
            # Try common PHP error log locations
            PHP_LOG_FOUND=false
            for php_log in /var/log/php5/error.log /var/log/php/error.log /tmp/php_errors.log; do
                if docker exec php-codeigniter test -f "$php_log" 2>/dev/null; then
                    docker exec php-codeigniter tail -f "$php_log"
                    PHP_LOG_FOUND=true
                    break
                fi
            done
            
            if [ "$PHP_LOG_FOUND" = false ]; then
                echo "PHP error log not found in common locations."
                echo ""
                echo "Checking PHP configuration..."
                docker exec php-codeigniter php -r "echo 'error_log: ' . ini_get('error_log') . PHP_EOL;"
                echo ""
                echo "PHP errors are likely logged to Apache error log."
                echo "Showing PHP errors from Apache log (Ctrl+C to exit)..."
                echo "─────────────────────────────────────────────"
                docker exec php-codeigniter tail -f /var/log/apache2/error.log | grep --line-buffered "PHP"
            fi
            ;;
        9)
            echo "Watching all logs - Apache + PHP (Ctrl+C to exit)..."
            echo "─────────────────────────────────────────────"
            # Build list of logs to tail
            LOGS="/var/log/apache2/access.log /var/log/apache2/error.log"
            
            # Add PHP log if exists
            for php_log in /var/log/php5/error.log /var/log/php/error.log /tmp/php_errors.log; do
                if docker exec php-codeigniter test -f "$php_log" 2>/dev/null; then
                    LOGS="$LOGS $php_log"
                    echo "Including: $php_log"
                    break
                fi
            done
            
            docker exec php-codeigniter tail -f $LOGS
            ;;
        10)
            search_logs
            read -p "Press Enter to continue..."
            ;;
        11)
            clear_logs
            read -p "Press Enter to continue..."
            ;;
        12)
            show_log_locations
            read -p "Press Enter to continue..."
            ;;
        0)
            echo "Exiting..."
            exit 0
            ;;
        *)
            echo "Invalid choice. Please try again."
            sleep 1
            ;;
    esac
    
    echo ""
done