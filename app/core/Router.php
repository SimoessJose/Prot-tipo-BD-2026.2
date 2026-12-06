<?php
namespace App\Core;

class Router
{
    private array $routes = [];

    public static function load(string $file): self
    {
        $router = new self();
        require $file;
        return $router;
    }

    public function get(string $uri, string $action): void
    {
        $this->routes['GET'][$uri] = $action;
    }

    public function post(string $uri, string $action): void
    {
        $this->routes['POST'][$uri] = $action;
    }

    public function direct(string $uri, string $method): void
    {
        $target = $this->routes[$method][$uri] ?? null;
        if ($target === null) {
            http_response_code(404);
            echo 'Página não encontrada.';
            return;
        }
        [$controller, $action] = explode('@', $target);
        $class = 'App\\Controllers\\' . $controller;
        (new $class())->$action();
    }
}
