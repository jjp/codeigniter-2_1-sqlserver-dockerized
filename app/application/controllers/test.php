<?php if ( ! defined('BASEPATH')) exit('No direct script access allowed');

class Test extends CI_Controller {

    public function __construct()
    {
        parent::__construct();
        $this->load->helper('url');
    }

    public function index()
    {
        $data = array();
        $data['php_version'] = phpversion();
        $data['codeigniter_version'] = CI_VERSION;
        $data['server_info'] = $_SERVER['SERVER_SOFTWARE'];
        
        // Test database connection
        $data['db_connected'] = false;
        $data['db_error'] = '';
        $data['users'] = array();
        
        try {
            $this->load->database();
            $data['db_connected'] = true;
            
            // Get database version
            $query = $this->db->query('SELECT @@VERSION as version');
            $result = $query->row();
            $data['db_version'] = $result->version;
            
            // Get users from test table
            $query = $this->db->get('users');
            $data['users'] = $query->result();
            $data['user_count'] = $query->num_rows();
            
        } catch (Exception $e) {
            $data['db_error'] = $e->getMessage();
        }
        
        $this->load->view('test_view', $data);
    }
    
    public function phpinfo()
    {
        phpinfo();
    }
    
    public function db_test()
    {
        $this->load->database();
        
        echo "<h1>Database Connection Test</h1>";
        
        // Test 1: Check connection
        if ($this->db->conn_id) {
            echo "<p style='color: green;'>✓ Database connection successful!</p>";
        } else {
            echo "<p style='color: red;'>✗ Database connection failed!</p>";
            return;
        }
        
        // Test 2: Get SQL Server version
        echo "<h2>SQL Server Version</h2>";
        $query = $this->db->query('SELECT @@VERSION as version');
        $result = $query->row();
        echo "<pre>" . htmlspecialchars($result->version) . "</pre>";
        
        // Test 3: List databases
        echo "<h2>Available Databases</h2>";
        $query = $this->db->query('SELECT name FROM sys.databases ORDER BY name');
        echo "<ul>";
        foreach ($query->result() as $row) {
            echo "<li>" . htmlspecialchars($row->name) . "</li>";
        }
        echo "</ul>";
        
        // Test 4: Show users table
        echo "<h2>Users Table</h2>";
        $query = $this->db->get('users');
        if ($query->num_rows() > 0) {
            echo "<table border='1' cellpadding='5'>";
            echo "<tr><th>ID</th><th>Username</th><th>Email</th><th>Created At</th></tr>";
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
            echo "<p>No users found.</p>";
        }
        
        // Test 5: Test insert
        echo "<h2>Insert Test</h2>";
        $data = array(
            'username' => 'test_user_' . time(),
            'email' => 'test' . time() . '@example.com'
        );
        
        if ($this->db->insert('users', $data)) {
            echo "<p style='color: green;'>✓ Insert successful! New user ID: " . $this->db->insert_id() . "</p>";
        } else {
            echo "<p style='color: red;'>✗ Insert failed!</p>";
        }
        
        // Test 6: Connection details
        echo "<h2>Connection Details</h2>";
        echo "<ul>";
        echo "<li><strong>Hostname:</strong> " . $this->db->hostname . "</li>";
        echo "<li><strong>Username:</strong> " . $this->db->username . "</li>";
        echo "<li><strong>Database:</strong> " . $this->db->database . "</li>";
        echo "<li><strong>Driver:</strong> " . $this->db->dbdriver . "</li>";
        echo "</ul>";
    }
}

/* End of file test.php */
/* Location: ./application/controllers/test.php */
