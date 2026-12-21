<?php

require dirname(__DIR__) . '/vendor/autoload.php';

use Slim\Factory\AppFactory;

$app = AppFactory::create();
$app->get('/', function ($request, $response) {
    $response->getBody()->write('Hello from Slim!');
    return $response->withHeader('Content-Type', 'text/plain');
});
$app->run();
