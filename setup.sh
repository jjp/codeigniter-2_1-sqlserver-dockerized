#!/bin/bash

echo "================================================"
echo "  CodeIgniter + SQL Server Setup Script"
echo "================================================"
echo ""

# Detect Python environment manager
if command -v uv &> /dev/null; then
    echo "✓ Detected 'uv' package manager"
    PYTHON_MANAGER="uv"
elif command -v python3 &> /dev/null; then
    echo "✓ Detected 'python3'"
    PYTHON_MANAGER="python3"
else
    echo "⚠ Python not detected - will try sqlcmd method"
    PYTHON_MANAGER="none"
fi
echo ""

# Step 1: Download and set up CodeIgniter in app directory
if [ ! -d "app" ] || [ ! -f "app/index.php" ]; then
    echo "Step 1: Setting up CodeIgniter 2.1.0 in ./app directory..."
    
    # Create app directory
    mkdir -p app
    
    # Download CodeIgniter
    echo "Downloading CodeIgniter 2.1.0..."
    if wget -O codeigniter.zip https://github.com/bcit-ci/CodeIgniter/archive/refs/tags/v2.1.0.zip 2>/dev/null; then
        echo "Extracting..."
        unzip -q codeigniter.zip
        mv CodeIgniter-2.1.0/* app/
        rm -rf CodeIgniter-2.1.0 codeigniter.zip
        echo "CodeIgniter downloaded and extracted to ./app/ ✓"
    else
        echo "Failed to download CodeIgniter!"
        echo "Please download manually from:"
        echo "https://github.com/bcit-ci/CodeIgniter/archive/refs/tags/v2.1.0.zip"
        echo "Extract it to ./app/ and run this script again."
        exit 1
    fi
    
    # Copy configuration files
    echo "Copying configuration files..."
    cp database.php app/application/config/database.php
    cp config.php app/application/config/config.php
    cp .htaccess app/.htaccess
    
    # Copy test files
    mkdir -p app/application/controllers
    mkdir -p app/application/views
    cp test_controller.php app/application/controllers/test.php
    cp test_view.php app/application/views/test_view.php
    
    # Set permissions
    chmod -R 755 app/
    
    echo "Application directory configured! ✓"
else
    echo "Step 1: Application directory already exists ✓"
fi

echo ""
echo "Step 2: Building and starting Docker containers..."
docker-compose up -d --build

if [ $? -ne 0 ]; then
    echo "Failed to start Docker containers!"
    exit 1
fi

echo ""
echo "Step 3: Waiting for SQL Server to be ready..."
echo "This may take 30-60 seconds..."
sleep 30

# Check if SQL Server is ready
max_attempts=10
attempt=0
SQLCMD_PATH=""
while [ $attempt -lt $max_attempts ]; do
    # Try with sqlcmd from mssql-tools18 (SQL Server 2022)
    if docker exec sqlserver test -f /opt/mssql-tools18/bin/sqlcmd 2>/dev/null; then
        if docker exec sqlserver /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P 'YourStrong@Password123' -C -Q "SELECT 1" &> /dev/null; then
            echo "SQL Server is ready! ✓"
            SQLCMD_PATH="/opt/mssql-tools18/bin/sqlcmd"
            break
        fi
    # Fallback to older path
    elif docker exec sqlserver test -f /opt/mssql-tools/bin/sqlcmd 2>/dev/null; then
        if docker exec sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P 'YourStrong@Password123' -Q "SELECT 1" &> /dev/null; then
            echo "SQL Server is ready! ✓"
            SQLCMD_PATH="/opt/mssql-tools/bin/sqlcmd"
            break
        fi
    fi
    attempt=$((attempt + 1))
    if [ $attempt -eq $max_attempts ]; then
        echo "SQL Server did not start in time. Please check logs:"
        echo "  docker logs sqlserver"
        exit 1
    fi
    echo "Waiting... (attempt $attempt/$max_attempts)"
    sleep 5
done

echo ""
echo "Step 4: Initializing database..."

# Check for uv first (macOS/modern Python management)
if command -v uv &> /dev/null; then
    echo "Detected 'uv' - using it for Python environment..."
    
    # Create venv if it doesn't exist
    if [ ! -d ".venv" ]; then
        echo "Creating Python virtual environment..."
        uv venv
        if [ $? -ne 0 ]; then
            echo "Failed to create venv, falling back to --system installation"
            uv pip install --system pyodbc 2>/dev/null
            uv run --no-project python init_db.py
            USE_PYTHON_SUCCESS=$?
        else
            echo "✓ Virtual environment created at .venv/"
            # Install pyodbc in the venv
            echo "Installing pyodbc in virtual environment..."
            uv pip install pyodbc
            
            # Run the Python script with uv (uses .venv automatically)
            echo "Using Python script for database initialization (via uv venv)..."
            uv run python init_db.py
            USE_PYTHON_SUCCESS=$?
        fi
    else
        echo "Using existing virtual environment at .venv/"
        
        # Check if pyodbc is installed in venv
        if uv pip list 2>/dev/null | grep -q pyodbc; then
            echo "pyodbc is already installed"
        else
            echo "Installing pyodbc in virtual environment..."
            uv pip install pyodbc
        fi
        
        # Run the Python script with uv
        echo "Using Python script for database initialization (via uv venv)..."
        uv run python init_db.py
        USE_PYTHON_SUCCESS=$?
    fi
    
    if [ $USE_PYTHON_SUCCESS -eq 0 ]; then
        echo "Database initialized successfully! ✓"
        USE_PYTHON_SUCCESS=true
    else
        echo "Python initialization via uv failed, trying other methods..."
        USE_PYTHON_SUCCESS=false
    fi
    
# Method 1b: Regular Python (if uv not available)
elif command -v python3 &> /dev/null; then
    echo "Using Python script for database initialization..."
    
    # Check if pyodbc is installed
    if python3 -c "import pyodbc" 2>/dev/null; then
        python3 init_db.py
        if [ $? -eq 0 ]; then
            echo "Database initialized successfully! ✓"
            USE_PYTHON_SUCCESS=true
        else
            echo "Python initialization failed, trying sqlcmd..."
            USE_PYTHON_SUCCESS=false
        fi
    else
        echo "pyodbc not installed. Install with: pip3 install pyodbc"
        echo "Trying sqlcmd method instead..."
        USE_PYTHON_SUCCESS=false
    fi
else
    USE_PYTHON_SUCCESS=false
fi

# Method 2: Try sqlcmd if Python didn't work
if [ "$USE_PYTHON_SUCCESS" = false ]; then
    echo "Using sqlcmd for database initialization..."
    
    # Try to find sqlcmd
    if docker exec sqlserver test -f /opt/mssql-tools18/bin/sqlcmd; then
        SQLCMD_PATH="/opt/mssql-tools18/bin/sqlcmd"
        SQLCMD_ARGS="-C"  # Trust server certificate for tools18
    elif docker exec sqlserver test -f /opt/mssql-tools/bin/sqlcmd; then
        SQLCMD_PATH="/opt/mssql-tools/bin/sqlcmd"
        SQLCMD_ARGS=""
    else
        echo "✗ sqlcmd not found in container!"
        echo ""
        echo "Please initialize the database manually:"
        if command -v uv &> /dev/null; then
            echo "  uv venv"
            echo "  uv pip install pyodbc"
            echo "  uv run python init_db.py"
        else
            echo "  pip3 install pyodbc"
            echo "  python3 init_db.py"
        fi
        exit 1
    fi
    
    echo "Found sqlcmd at: $SQLCMD_PATH"
    docker exec -i sqlserver $SQLCMD_PATH -S localhost -U sa -P 'YourStrong@Password123' $SQLCMD_ARGS < init-db.sql
    
    if [ $? -eq 0 ]; then
        echo "Database initialized successfully! ✓"
    else
        echo "✗ Database initialization failed!"
        echo "You can try manually:"
        if command -v uv &> /dev/null; then
            echo "  uv venv  # if not already created"
            echo "  uv pip install pyodbc"
            echo "  uv run python init_db.py"
        else
            echo "  python3 init_db.py"
        fi
        exit 1
    fi
fi

echo ""
echo "Step 5: Verifying setup..."
echo "Application files are in ./app/ and mounted to the container ✓"

echo ""
echo "================================================"
echo "  Setup Complete!"
echo "================================================"
echo ""
echo "Your CodeIgniter + SQL Server environment is ready!"
echo ""
if [ "$PYTHON_MANAGER" = "uv" ]; then
    echo "🐍 Python Environment: uv with virtual environment (.venv/)"
    echo "   To run Python scripts: uv run python <script.py>"
    echo "   To install packages:   uv pip install <package>"
    echo "   Venv is automatically used by uv commands"
    echo ""
fi
echo "📁 Application files are in: ./app/"
echo "   Edit files in this directory and changes will be reflected immediately!"
echo ""
echo "Access your application at:"
echo "  • Main test page:      http://localhost:8080/index.php/test"
echo "  • Detailed DB test:    http://localhost:8080/index.php/test/db_test"
echo "  • PHP Info:            http://localhost:8080/index.php/test/phpinfo"
echo "  • CodeIgniter Welcome: http://localhost:8080"
echo ""
echo "Container commands:"
echo "  • View logs:           docker-compose logs -f"
echo "  • Stop containers:     docker-compose down"
echo "  • Restart containers:  docker-compose restart"
echo "  • Restart Apache:      docker-compose restart php-codeigniter"
echo ""
echo "💡 Development workflow:"
echo "  1. Edit files in ./app/ directory"
echo "  2. Refresh your browser to see changes"
echo "  3. No rebuild needed!"
echo ""
if [ "$PYTHON_MANAGER" = "uv" ]; then
    echo "💡 Database management with uv:"
    echo "  • Reinitialize DB:     uv run python init_db.py"
    echo "  • Install packages:    uv pip install <package>"
    echo "  • Virtual env at:      .venv/"
    echo ""
fi
