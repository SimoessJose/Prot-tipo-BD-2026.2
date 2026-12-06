<?php
namespace App\Controllers;

use App\Models\Cliente;
use PDOException;

class UsuariosController
{
    public function index(): void
    {
        $nome = is_string($_GET['search'] ?? null) ? trim($_GET['search']) : '';
        $mensagem = isset($_GET['salvo']) ? 'Cliente cadastrado.' : '';
        $usuarios = null;
        try {
            if ($nome !== '') {
                $usuarios = Cliente::buscarPorNome($nome);
            }
        } catch (PDOException $erro) {
            error_log($erro->getMessage());
            $mensagem = 'Não foi possível consultar o banco.';
        }
        require __DIR__ . '/../views/admin/crudUsuarios.view.php';
    }

    public function create(array $dados = [], string $mensagem = ''): void
    {
        require __DIR__ . '/../views/admin/criarUsuario.view.php';
    }

    public function store(): void
    {
        $dados = [];
        foreach (['nome_completo', 'cpf', 'email', 'telefone', 'endereco'] as $campo) {
            $dados[$campo] = is_string($_POST[$campo] ?? null) ? trim($_POST[$campo]) : '';
        }
        if (in_array('', $dados, true) || !preg_match('/^[0-9]{11}$/D', $dados['cpf'])
            || !filter_var($dados['email'], FILTER_VALIDATE_EMAIL)) {
            $this->create($dados, 'Preencha os campos com um CPF de 11 dígitos e um e-mail válido.');
            return;
        }
        try {
            Cliente::cadastrar($dados);
            header('Location: /crudUsuarios?salvo=1', true, 303);
        } catch (PDOException $erro) {
            error_log($erro->getMessage());
            $mensagem = match ($erro->getCode()) {
                '23505' => 'CPF ou e-mail já cadastrado.',
                '22001' => 'Um dos campos ultrapassa o tamanho permitido.',
                default => 'Não foi possível salvar o cadastro.',
            };
            $this->create($dados, $mensagem);
        }
    }
}
