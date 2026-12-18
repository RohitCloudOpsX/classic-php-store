<?php
// Always load .env relative to this file's directory (works for both CLI and Web)
$envPath = __DIR__ . "/../.env";

if (!file_exists($envPath)) {
    die("Error: .env file not found at " . $envPath);
}

$env = parse_ini_file($envPath);

define("HOSTNAME", $env["DB_HOST"] ?? "127.0.0.1");
define("USERNAME", $env["DB_USER"] ?? "");
define("PASSWORD", $env["DB_PASS"] ?? "");
define("DATABASE", $env["DB_NAME"] ?? "");

// Enable error reporting for mysqli
mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);

try {
    $connection = mysqli_connect(HOSTNAME, USERNAME, PASSWORD, DATABASE);
} catch (mysqli_sql_exception $e) {
    die("Database connection failed: " . $e->getMessage());
}
?>

