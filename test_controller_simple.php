<?php if ( ! defined('BASEPATH')) exit('No direct script access allowed');

class Test extends CI_Controller {

    public function __construct()
    {
        parent::__construct();
        // Enable error reporting
        error_reporting(E_ALL);
        ini_set('display_errors', 1);
    }

    public function index()
    {
        echo "<!DOCTYPE html><html><head><title>Test Page</title></head><body>";
        echo "<h1>CodeIgniter Test Page</h1>";
        
        echo "<h2>PHP Information</h2>";
        echo "<p>PHP Version: " . phpversion() . "</p>";
        echo "<p>CodeIgniter Version: " . CI_VERSION . "</p>";
        
        echo "<h2>Database Connection Test</h2>";
        
        try {
            // Try direct PDO connection first
            echo "<h3>Direct PDO Connection Test:</h3>";
            $pdo = new PDO('dblib:host=sqlserver:1433;dbname=testdb', 'sa', 'YourStrong@Password123');
            echo "<p style='color:green'>✓ Direct PDO connection successful!</p>";
            
            $stmt = $pdo->query('SELECT COUNT(*) as count FROM users');
            $result = $stmt->fetch(PDO::FETCH_ASSOC);
            echo "<p>Users in database: " . $result['count'] . "</p>";
            
        } catch (Exception $e) {
            echo "<p style='color:red'>✗ Direct PDO Error: " . htmlspecialchars($e->getMessage()) . "</p>";
        }
        
        echo "<h3>CodeIgniter Database Test:</h3>";
        try {
            $this->load->database();
            echo "<p style='color:green'>✓ CodeIgniter database loaded!</p>";
            
            if ($this->db->conn_id) {
                echo "<p style='color:green'>✓ Database connected!</p>";
                
                // Try a simple query
                $query = $this->db->query('SELECT COUNT(*) as count FROM users');
                if ($query) {
                    $row = $query->row();
                    echo "<p>Users in database (via CI): " . $row->count . "</p>";
                    
                    // Get all users
                    $query = $this->db->get('users');
                    echo "<h3>Users:</h3><ul>";
                    foreach ($query->result() as $user) {
                        echo "<li>" . htmlspecialchars($user->username) . " - " . htmlspecialchars($user->email) . "</li>";
                    }
                    echo "</ul>";
                } else {
                    echo "<p style='color:red'>Query failed</p>";
                }
            } else {
                echo "<p style='color:red'>✗ Database connection failed!</p>";
            }
            
        } catch (Exception $e) {
            echo "<p style='color:red'>✗ CodeIgniter DB Error: " . htmlspecialchars($e->getMessage()) . "</p>";
            echo "<pre>" . htmlspecialchars($e->getTraceAsString()) . "</pre>";
        }
        
        echo "<h2>Links</h2>";
        echo "<ul>";
        echo "<li><a href='" . base_url() . "index.php/test/phpinfo'>PHP Info</a></li>";
        echo "<li><a href='" . base_url() . "index.php/test/db_test'>Detailed DB Test</a></li>";
        echo "<li><a href='" . base_url() . "'>Welcome Page</a></li>";
        echo "</ul>";
        
        echo "</body></html>";
    }
    
    public function phpinfo()
    {
        phpinfo();
    }
    
    public function db_test()
    {
        error_reporting(E_ALL);
        ini_set('display_errors', 1);
        
        echo "<h1>Database Connection Test</h1>";
        
        // Test 1: Direct PDO
        echo "<h2>Test 1: Direct PDO Connection</h2>";
        try {
            $pdo = new PDO('dblib:host=sqlserver:1433;dbname=testdb', 'sa', 'YourStrong@Password123');
            echo "<p style='color: green;'>✓ PDO connection successful!</p>";
            
            $stmt = $pdo->query('SELECT @@VERSION as version');
            $result = $stmt->fetch(PDO::FETCH_ASSOC);
            echo "<p>SQL Server Version:</p>";
            echo "<pre>" . htmlspecialchars($result['version']) . "</pre>";
            
        } catch (PDOException $e) {
            echo "<p style='color: red;'>✗ PDO Error: " . htmlspecialchars($e->getMessage()) . "</p>";
        }
        
        // Test 2: CodeIgniter database
        echo "<h2>Test 2: CodeIgniter Database</h2>";
        try {
            $this->load->database();
            
            if ($this->db->conn_id) {
                echo "<p style='color: green;'>✓ CI Database connected!</p>";
                
                // Show connection info
                echo "<p><strong>Driver:</strong> " . $this->db->dbdriver . "</p>";
                echo "<p><strong>Hostname:</strong> " . $this->db->hostname . "</p>";
                echo "<p><strong>Database:</strong> " . $this->db->database . "</p>";
                
                // Try query
                $query = $this->db->get('users');
                if ($query) {
                    echo "<p style='color: green;'>✓ Query successful! Found " . $query->num_rows() . " users</p>";
                    
                    echo "<table border='1' cellpadding='5'>";
                    echo "<tr><th>ID</th><th>Username</th><th>Email</th><th>Created</th></tr>";
                    foreach ($query->result() as $row) {
                        echo "<tr>";
                        echo "<td>" . $row->id . "</td>";
                        echo "<td>" . htmlspecialchars($row->username) . "</td>";
                        echo "<td>" . htmlspecialchars($row->email) . "</td>";
                        echo "<td>" . $row->created_at . "</td>";
                        echo "</tr>";
                    }
                    echo "</table>";
                } else {
                    echo "<p style='color: red;'>✗ Query failed</p>";
                }
            } else {
                echo "<p style='color: red;'>✗ CI Database connection failed!</p>";
            }
            
        } catch (Exception $e) {
            echo "<p style='color: red;'>✗ Error: " . htmlspecialchars($e->getMessage()) . "</p>";
            echo "<pre>" . htmlspecialchars($e->getTraceAsString()) . "</pre>";
        }
    }
}

/* End of file test.php */
/* Location: ./application/controllers/test.php */
