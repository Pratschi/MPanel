<?php
$FILES = require __DIR__ . '/files.php';
$ROUTES = [
    '/'          => ['path' => 'pages/index.php',   'type' => 'page', 'title' => 'Home'],
    '/about'     => ['path' => 'pages/about.php',   'type' => 'page', 'title' => 'About'],
    '/contact'   => ['path' => 'pages/contact.php', 'type' => 'page', 'title' => 'Contact'],
    '/favicon.ico' => ['path' => 'assets/favicon.ico', 'type' => 'file'],
];

$requestUri = parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH);
$route = $ROUTES[$requestUri] ?? null;

if ($route === null) {
    http_response_code(404);
    $pagePath = 'pages/404.php';
    $pageTitle = 'Not Found';
} elseif ($route['type'] === 'file') {
    $filepath = __DIR__ . '/' . $route['path'];

    if (!is_file($filepath)) {
        http_response_code(404);
        exit('File not found');
    }

    $ext = pathinfo($filepath, PATHINFO_EXTENSION);
    if (in_array(strtolower($ext), $FILES, true)) {header('Content-Type: ' . $FILES[$ext]);}
    header('Content-Length: ' . filesize($filepath));
    readfile($filepath);
    exit;
} else {
    $pagePath = $route['path'];
    $pageTitle = $route['title'];
}
?>

<!DOCTYPE html>
<html lang="en">
<head>
    <title>MPanel <?= htmlspecialchars($pageTitle, ENT_QUOTES, 'UTF-8') ?></title>
    <style><?php include __DIR__ . '/include/styles.css'; ?></style>
    <?php include __DIR__ . '/include/head.html'; ?>
</head>
<body>
    <?php include __DIR__ . '/include/navbar.html'; ?>
    <?php include __DIR__ . '/' . $pagePath; ?>
</body>
</html>