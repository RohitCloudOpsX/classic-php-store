<?php

define('DEBUG', filter_var(getenv('APP_DEBUG') ?: '0', FILTER_VALIDATE_BOOLEAN));
ini_set('display_errors', DEBUG ? '1' : '0');
ini_set('display_startup_errors', DEBUG ? '1' : '0');
error_reporting(DEBUG ? E_ALL : 0);

$isSecure = filter_var(getenv('SESSION_SECURE') ?: '0', FILTER_VALIDATE_BOOLEAN);
ini_set('session.use_strict_mode', '1');
ini_set('session.use_only_cookies', '1');
session_set_cookie_params([
    'lifetime' => 0,
    'path' => '/',
    'secure' => $isSecure,
    'httponly' => true,
    'samesite' => 'Lax',
]);
session_start();

require_once __DIR__ . '/security.php';

define('BASE_URL', getenv('BASE_URL') ?: '/classic-php-store/');
