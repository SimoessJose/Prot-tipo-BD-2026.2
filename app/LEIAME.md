# Gestão de Farmácia — usuários

## Rodar a demonstração

No Linux, com PHP 8, a extensão pdo_pgsql e os binários do PostgreSQL instalados, execute como usuário comum:

```bash
cd ~/Prot-tipo-BD-2026.2/app
./testar.sh
```

No Arch Linux, o pacote do driver é `php-pgsql`. O script usa o cluster em `${XDG_DATA_HOME:-$HOME/.local/share}/farmacia-demo` e abre o banco `farmacia_e6`. Na primeira execução, instala o esquema e a carga do grupo, incluindo 200 mil vendas geradas. Nas próximas execuções, reutiliza os dados. Os cadastros feitos com a versão anterior continuam no banco `postgres` do mesmo cluster. Abra http://127.0.0.1:8000/crudUsuarios e pesquise por **Carlos** para conferir a carga. Use Ctrl+C para encerrar.

## Scripts do grupo

O instalador `sql/instalar.sql` executa o esquema (01), a carga (02), as duas visões (05), os cinco gatilhos (06) e os três índices (07) na mesma transação. Uma instalação interrompida pode ser repetida. As consultas e os testes do trabalho também ficam disponíveis pelo terminal.

Com a demonstração aberta, rode em um segundo terminal:

```bash
cd ~/Prot-tipo-BD-2026.2/app
export PGHOST="${XDG_DATA_HOME:-$HOME/.local/share}/farmacia-demo" PGPORT=55432
export PGUSER="$(id -un)" PGDATABASE=farmacia_e6
psql -X -v ON_ERROR_STOP=1 -f sql/04_consultas.sql
```

O arquivo 04 contém as 14 consultas do relatório. Para reproduzir os testes em uma cópia descartável, crie um banco novo. Execute o 03 após a carga para observar as restrições originais, antes de instalar os gatilhos. Os erros esperados estão descritos junto a cada teste.

```bash
createdb farmacia_e6_testes
export PGDATABASE=farmacia_e6_testes
psql -X -1 -v ON_ERROR_STOP=1 -f sql/01_esquema.sql -f sql/02_carga.sql
psql -X -f sql/03_verificacao.sql
psql -X -v ON_ERROR_STOP=1 -f sql/05_visoes.sql -f sql/verificacao/05_atualizacao_visao.sql
psql -X -v ON_ERROR_STOP=1 -f sql/06_triggers.sql
psql -X -f sql/verificacao/06_testes_triggers.sql
psql -X -v ON_ERROR_STOP=1 -f sql/07_indices.sql
```

Para usar outro servidor, configure PGHOST, PGPORT, PGDATABASE, PGUSER e as credenciais. Em um banco vazio, rode `psql -X -f sql/instalar.sql`. Em um banco que já contém o esquema completo do grupo, inicie o PHP diretamente. Na pasta app, o comando é `php -d extension=pdo_pgsql -S 127.0.0.1:8000 -t public` (omita `-d extension=pdo_pgsql` se a extensão já estiver habilitada).

## Testar as duas telas

1. Na página **Usuários da farmácia**, abra **Cadastrar cliente**. Use, por exemplo, Ana Oliveira, CPF fictício 12345678901, ana@example.org, telefone 3233334444 e endereço Rua A, 10. Clique em **Cadastrar**. A aplicação confirma a gravação na página de consulta.
2. Pesquise por **olive**. A tabela deve mostrar Ana Oliveira com os dados cadastrados. Pesquise por um nome inexistente para ver o resultado vazio. Para repetir o cadastro, use outro CPF de 11 dígitos e outro e-mail.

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
