# Use Ubuntu 14.04 as it's compatible with PHP 5.3
FROM ubuntu:14.04

# Prevent interactive prompts during installation
ENV DEBIAN_FRONTEND=noninteractive

# Update package lists and install dependencies
RUN apt-get update && apt-get install -y \
    software-properties-common \
    python-software-properties \
    wget \
    curl \
    git \
    unzip \
    gnupg \
    apt-transport-https \
    ca-certificates \
    unixodbc \
    unixodbc-dev \
    freetds-dev \
    freetds-bin \
    tdsodbc \
    libxml2-dev \
    apache2 \
    libapache2-mod-php5 \
    php5 \
    php5-cli \
    php5-common \
    php5-dev \
    php5-curl \
    php5-gd \
    php5-json \
    php5-mcrypt \
    php5-mysql \
    php5-odbc \
    php5-sybase \
    php-pear \
    build-essential \
    && apt-get clean

# Install Microsoft ODBC Driver for SQL Server (version compatible with older systems)
RUN curl https://packages.microsoft.com/keys/microsoft.asc | apt-key add - \
    && curl https://packages.microsoft.com/config/ubuntu/14.04/prod.list > /etc/apt/sources.list.d/mssql-release.list \
    && apt-get update \
    && ACCEPT_EULA=Y apt-get install -y msodbcsql17 \
    || echo "ODBC Driver 17 not available, will use FreeTDS"

# Configure FreeTDS for SQL Server
RUN echo "[global]" > /etc/freetds/freetds.conf && \
    echo "    tds version = 8.0" >> /etc/freetds/freetds.conf && \
    echo "    client charset = UTF-8" >> /etc/freetds/freetds.conf && \
    echo "" >> /etc/freetds/freetds.conf && \
    echo "[sqlserver]" >> /etc/freetds/freetds.conf && \
    echo "    host = sqlserver" >> /etc/freetds/freetds.conf && \
    echo "    port = 1433" >> /etc/freetds/freetds.conf && \
    echo "    tds version = 8.0" >> /etc/freetds/freetds.conf

# Configure ODBC for SQL Server using FreeTDS
RUN echo "[FreeTDS]" > /etc/odbcinst.ini && \
    echo "Description = FreeTDS Driver" >> /etc/odbcinst.ini && \
    echo "Driver = /usr/lib/x86_64-linux-gnu/odbc/libtdsodbc.so" >> /etc/odbcinst.ini && \
    echo "Setup = /usr/lib/x86_64-linux-gnu/odbc/libtdsS.so" >> /etc/odbcinst.ini && \
    echo "UsageCount = 1" >> /etc/odbcinst.ini && \
    echo "" >> /etc/odbcinst.ini && \
    echo "[ODBC Driver 17 for SQL Server]" >> /etc/odbcinst.ini && \
    echo "Description = Microsoft ODBC Driver 17 for SQL Server" >> /etc/odbcinst.ini && \
    echo "Driver = /opt/microsoft/msodbcsql17/lib64/libmsodbcsql-17.*.so.*" >> /etc/odbcinst.ini && \
    echo "UsageCount = 1" >> /etc/odbcinst.ini || true

# Enable Apache modules
RUN a2enmod rewrite

# Create CodeIgniter directory (will be replaced by volume mount)
RUN mkdir -p /var/www/html/codeigniter

# Set permissions
RUN chown -R www-data:www-data /var/www/html/codeigniter && \
    chmod -R 755 /var/www/html/codeigniter

# Configure Apache to serve CodeIgniter
RUN echo "<VirtualHost *:80>" > /etc/apache2/sites-available/000-default.conf && \
    echo "    ServerAdmin webmaster@localhost" >> /etc/apache2/sites-available/000-default.conf && \
    echo "    DocumentRoot /var/www/html/codeigniter" >> /etc/apache2/sites-available/000-default.conf && \
    echo "" >> /etc/apache2/sites-available/000-default.conf && \
    echo "    <Directory /var/www/html/codeigniter>" >> /etc/apache2/sites-available/000-default.conf && \
    echo "        Options Indexes FollowSymLinks MultiViews" >> /etc/apache2/sites-available/000-default.conf && \
    echo "        AllowOverride All" >> /etc/apache2/sites-available/000-default.conf && \
    echo "        Order allow,deny" >> /etc/apache2/sites-available/000-default.conf && \
    echo "        allow from all" >> /etc/apache2/sites-available/000-default.conf && \
    echo "    </Directory>" >> /etc/apache2/sites-available/000-default.conf && \
    echo "" >> /etc/apache2/sites-available/000-default.conf && \
    echo "    # Enable index.php handling" >> /etc/apache2/sites-available/000-default.conf && \
    echo "    DirectoryIndex index.php index.html" >> /etc/apache2/sites-available/000-default.conf && \
    echo "" >> /etc/apache2/sites-available/000-default.conf && \
    echo "    ErrorLog \${APACHE_LOG_DIR}/error.log" >> /etc/apache2/sites-available/000-default.conf && \
    echo "    CustomLog \${APACHE_LOG_DIR}/access.log combined" >> /etc/apache2/sites-available/000-default.conf && \
    echo "</VirtualHost>" >> /etc/apache2/sites-available/000-default.conf

# Expose port 80
EXPOSE 80

# Start Apache
CMD ["apache2ctl", "-D", "FOREGROUND"]
