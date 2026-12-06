<?php
use App\Core\Request;
use App\Core\Router;

require __DIR__ . '/../core/Request.php';
require __DIR__ . '/../core/Router.php';
require __DIR__ . '/../core/database/Connection.php';
require __DIR__ . '/../Models/Cliente.php';
require __DIR__ . '/../Controllers/UsuariosController.php';

Router::load(__DIR__ . '/../routes.php')->direct(Request::uri(), Request::method());
