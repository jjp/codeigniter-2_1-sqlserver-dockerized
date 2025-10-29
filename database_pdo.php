<?php  if ( ! defined('BASEPATH')) exit('No direct script access allowed');

$active_group = 'default';
$active_record = TRUE;

// Using PDO with DBLIB (FreeTDS) - most compatible option for PHP 5.3 + SQL Server 2022
$db['default']['hostname'] = 'dblib:host=sqlserver:1433;dbname=testdb';
$db['default']['username'] = 'sa';
$db['default']['password'] = 'YourStrong@Password123';
$db['default']['database'] = '';  // Already in hostname for PDO
$db['default']['dbdriver'] = 'pdo';
$db['default']['dbprefix'] = '';
$db['default']['pconnect'] = FALSE;
$db['default']['db_debug'] = TRUE;
$db['default']['cache_on'] = FALSE;
$db['default']['cachedir'] = '';
$db['default']['char_set'] = 'utf8';
$db['default']['dbcollat'] = 'utf8_general_ci';
$db['default']['swap_pre'] = '';
$db['default']['autoinit'] = TRUE;
$db['default']['stricton'] = FALSE;

/* End of file database.php */
/* Location: ./application/config/database.php */
