<?php

use Illuminate\Foundation\Application;
use Illuminate\Support\Facades\Route;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(using: function (): void {
        Route::get('/', fn () => ['message' => 'Hello from Laravel on Jetforce!']);
    })
    ->withMiddleware()
    ->withExceptions()
    ->create();
