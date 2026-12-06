<?php
namespace App\Models;

use App\Core\Database\Connection;
use PDO;
use Throwable;

class Cliente
{
    public static function buscarPorNome(string $nome): array
    {
        $consulta = Connection::make()->prepare(
            'SELECT p.id_pessoa, p.nome_completo, p.cpf, p.email, p.telefone, p.endereco
               FROM pessoa p JOIN cliente c ON c.id_pessoa = p.id_pessoa
              WHERE strpos(lower(p.nome_completo), lower(:nome)) > 0
              ORDER BY p.nome_completo, p.id_pessoa'
        );
        $consulta->execute(['nome' => $nome]);
        return $consulta->fetchAll(PDO::FETCH_ASSOC);
    }

    public static function cadastrar(array $dados): void
    {
        $db = Connection::make();
        $db->beginTransaction();
        try {
            $pessoa = $db->prepare(
                'INSERT INTO pessoa (nome_completo, cpf, email, telefone, endereco)
                 VALUES (:nome_completo, :cpf, :email, :telefone, :endereco) RETURNING id_pessoa'
            );
            $pessoa->execute($dados);
            $cliente = $db->prepare('INSERT INTO cliente (id_pessoa, data_cadastro) VALUES (?, CURRENT_DATE)');
            $cliente->execute([$pessoa->fetchColumn()]);
            $db->commit();
        } catch (Throwable $erro) {
            $db->rollBack();
            throw $erro;
        }
    }
}
