# Gestão de Farmácia — usuários

## Rodar a demonstração

No Linux, com PHP 8, a extensão pdo_pgsql e os binários do PostgreSQL instalados, execute como usuário comum:

```bash
cd ~/Prot-tipo-BD-2026.2/app
./testar.sh
```

No Arch Linux, o pacote do driver é `php-pgsql`. O script inicializa um banco local em `~/.local/share/farmacia-demo` (ou em `$XDG_DATA_HOME/farmacia-demo`), cria as tabelas da demonstração e inicia o PHP. Abra http://127.0.0.1:8000/crudUsuarios. Use Ctrl+C para encerrar. Os cadastros persistem entre execuções.

Para usar um banco PostgreSQL existente, configure PGHOST, PGPORT, PGDATABASE, PGUSER e as credenciais de acesso. Na pasta app, com as tabelas pessoa e cliente do projeto já criadas, execute `php -d extension=pdo_pgsql -S 127.0.0.1:8000 -t public` (omita `-d extension=pdo_pgsql` se a extensão já estiver habilitada).

## Testar as duas telas

1. Na página **Usuários da farmácia**, abra **Cadastrar cliente**. Use, por exemplo, Ana Oliveira, CPF fictício 12345678901, ana@example.org, telefone 3233334444 e endereço Rua A, 10. Clique em **Cadastrar**. A aplicação confirma a gravação na página de consulta.
2. Pesquise por **olive**. A tabela deve mostrar Ana Oliveira com os dados cadastrados. Pesquise por um nome inexistente para ver o resultado vazio. Para repetir o cadastro, use outro CPF de 11 dígitos.

## Seção 9 do relatório

A tela de cadastro atende à inserção de pessoa (RF01) e de cliente (RF02). O controlador valida os campos e o modelo grava pessoa e cliente em uma transação. A tela de consulta atende à busca de dados cadastrais e de contato de pessoa (RF01) e à identificação de cliente pelo atendente (RF02). O parâmetro fornecido é o nome completo ou parte dele.

O ponto de entrada public/index.php encaminha a requisição pelas rotas de routes.php ao UsuariosController. O controlador usa o modelo Cliente para acessar o banco e as views em views/admin para apresentar os formulários e resultados.

Conexão com PostgreSQL em core/database/Connection.php:

```php
$dsn = sprintf('pgsql:host=%s;port=%s;dbname=%s',
    getenv('PGHOST') ?: 'localhost', getenv('PGPORT') ?: '5432',
    getenv('PGDATABASE') ?: 'farmacia');
return new PDO($dsn, getenv('PGUSER') ?: null, getenv('PGPASSWORD') ?: null,
    [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
```

Consulta parametrizada em Models/Cliente.php:

```php
$consulta = Connection::make()->prepare(
    'SELECT p.id_pessoa, p.nome_completo, p.cpf, p.email, p.telefone, p.endereco
       FROM pessoa p JOIN cliente c ON c.id_pessoa = p.id_pessoa
      WHERE strpos(lower(p.nome_completo), lower(:nome)) > 0
      ORDER BY p.nome_completo, p.id_pessoa'
);
$consulta->execute(['nome' => $nome]);
return $consulta->fetchAll(PDO::FETCH_ASSOC);
```
