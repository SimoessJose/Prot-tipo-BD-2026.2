<?php
$router->get('', 'UsuariosController@index');
$router->get('index.php', 'UsuariosController@index');
$router->get('crudUsuarios', 'UsuariosController@index');
$router->get('crudUsuarios/search', 'UsuariosController@index');
$router->get('crudUsuarios/create', 'UsuariosController@create');
$router->post('crudUsuarios/create', 'UsuariosController@store');
