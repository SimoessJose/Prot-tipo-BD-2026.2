<?php
namespace App\Core\Database;

use PDO;

class Connection
{
    public static function make(): PDO
    {
        $dsn = sprintf('pgsql:host=%s;port=%s;dbname=%s',
            getenv('PGHOST') ?: 'localhost', getenv('PGPORT') ?: '5432',
            getenv('PGDATABASE') ?: 'farmacia');
        return new PDO($dsn, getenv('PGUSER') ?: null, getenv('PGPASSWORD') ?: null,
            [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
    }
}
