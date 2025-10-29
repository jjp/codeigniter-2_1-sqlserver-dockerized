<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CodeIgniter + SQL Server Test</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
            background-color: #f5f5f5;
        }
        .container {
            background: white;
            padding: 30px;
            border-radius: 8px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }
        h1 {
            color: #333;
            border-bottom: 3px solid #4CAF50;
            padding-bottom: 10px;
        }
        h2 {
            color: #555;
            margin-top: 30px;
        }
        .status {
            padding: 15px;
            border-radius: 4px;
            margin: 20px 0;
        }
        .success {
            background-color: #d4edda;
            border: 1px solid #c3e6cb;
            color: #155724;
        }
        .error {
            background-color: #f8d7da;
            border: 1px solid #f5c6cb;
            color: #721c24;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            margin: 20px 0;
        }
        th, td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #ddd;
        }
        th {
            background-color: #4CAF50;
            color: white;
        }
        tr:hover {
            background-color: #f5f5f5;
        }
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin: 20px 0;
        }
        .info-card {
            background: #f9f9f9;
            padding: 15px;
            border-radius: 4px;
            border-left: 4px solid #4CAF50;
        }
        .info-card strong {
            display: block;
            color: #666;
            font-size: 0.9em;
            margin-bottom: 5px;
        }
        .info-card span {
            font-size: 1.2em;
            color: #333;
        }
        .links {
            margin: 30px 0;
            padding: 20px;
            background: #e3f2fd;
            border-radius: 4px;
        }
        .links a {
            display: inline-block;
            margin: 5px 10px 5px 0;
            padding: 10px 20px;
            background: #2196F3;
            color: white;
            text-decoration: none;
            border-radius: 4px;
        }
        .links a:hover {
            background: #1976D2;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🚀 CodeIgniter + SQL Server Test Page</h1>
        
        <div class="info-grid">
            <div class="info-card">
                <strong>PHP Version</strong>
                <span><?php echo $php_version; ?></span>
            </div>
            <div class="info-card">
                <strong>CodeIgniter Version</strong>
                <span><?php echo $codeigniter_version; ?></span>
            </div>
            <div class="info-card">
                <strong>Web Server</strong>
                <span><?php echo $server_info; ?></span>
            </div>
        </div>

        <h2>Database Connection Status</h2>
        <?php if ($db_connected): ?>
            <div class="status success">
                <strong>✓ Database Connection Successful!</strong>
                <p>Connected to SQL Server successfully.</p>
            </div>
            
            <div class="info-card">
                <strong>SQL Server Version</strong>
                <span><?php echo isset($db_version) ? substr($db_version, 0, 100) . '...' : 'N/A'; ?></span>
            </div>

            <h2>Users Table (<?php echo $user_count; ?> records)</h2>
            <?php if ($user_count > 0): ?>
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Username</th>
                            <th>Email</th>
                            <th>Created At</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach ($users as $user): ?>
                        <tr>
                            <td><?php echo $user->id; ?></td>
                            <td><?php echo htmlspecialchars($user->username); ?></td>
                            <td><?php echo htmlspecialchars($user->email); ?></td>
                            <td><?php echo $user->created_at; ?></td>
                        </tr>
                        <?php endforeach; ?>
                    </tbody>
                </table>
            <?php else: ?>
                <p>No users found in the database.</p>
            <?php endif; ?>
            
        <?php else: ?>
            <div class="status error">
                <strong>✗ Database Connection Failed!</strong>
                <?php if ($db_error): ?>
                    <p><strong>Error:</strong> <?php echo htmlspecialchars($db_error); ?></p>
                <?php endif; ?>
                <p>Please check your database configuration in <code>application/config/database.php</code></p>
            </div>
        <?php endif; ?>

        <div class="links">
            <h3>Additional Tests</h3>
            <a href="<?php echo base_url(); ?>index.php/test/db_test">Detailed Database Test</a>
            <a href="<?php echo base_url(); ?>index.php/test/phpinfo">PHP Info</a>
            <a href="<?php echo base_url(); ?>">CodeIgniter Welcome Page</a>
        </div>

        <p style="margin-top: 40px; color: #666; font-size: 0.9em;">
            If you see this page, your PHP + CodeIgniter + SQL Server setup is working correctly!
        </p>
    </div>
</body>
</html>
