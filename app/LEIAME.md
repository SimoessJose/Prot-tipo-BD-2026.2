# Gestão de Farmácia — usuários

## Rodar a demonstração no Linux

No Linux, com PHP 8, a extensão pdo_pgsql e os binários do PostgreSQL instalados, execute como usuário comum:

```bash
cd ~/Prot-tipo-BD-2026.2/app
./testar.sh
```

No Arch Linux, o pacote do driver é `php-pgsql`. O script usa o cluster em `${XDG_DATA_HOME:-$HOME/.local/share}/farmacia-demo` e abre o banco `farmacia_e6`. Na primeira execução, instala o esquema e a carga do grupo, incluindo 200 mil vendas geradas. Nas próximas execuções, reutiliza os dados. Os cadastros feitos com a versão anterior continuam no banco `postgres` do mesmo cluster. Abra http://127.0.0.1:8000/crudUsuarios e pesquise por **Carlos** para conferir a carga. Use Ctrl+C para encerrar.

## Rodar no Windows com PowerShell

Use PHP 8 com o driver PDO para PostgreSQL disponível e o serviço do PostgreSQL em execução. Abra o PowerShell na pasta `app` do projeto. Os comandos `php`, `psql` e `createdb` devem estar no PATH. Configure a conexão na janela em que iniciará o PHP. Ajuste o usuário, a porta e o nome do banco à sua instalação.

```powershell
$env:PGHOST = '127.0.0.1'
$env:PGPORT = '5432'
$env:PGDATABASE = 'farmacia_e6'
$env:PGUSER = 'postgres'
$credencial = Get-Credential -UserName $env:PGUSER -Message 'Informe a senha do PostgreSQL'
$env:PGPASSWORD = $credencial.GetNetworkCredential().Password
```

Na primeira instalação, crie o banco com `createdb $env:PGDATABASE` se ele ainda precisar ser criado. Com o banco vazio, execute:

```powershell
psql -X -v ON_ERROR_STOP=1 -d $env:PGDATABASE -f .\sql\instalar.sql
```

Com o esquema do grupo instalado, inicie o servidor na mesma janela:

```powershell
php -d extension=pdo_pgsql -S 127.0.0.1:8000 -t public
```

Se `php --ri pdo_pgsql` já mostrar o driver habilitado, omita `-d extension=pdo_pgsql`. Abra http://127.0.0.1:8000/crudUsuarios e pesquise por **Carlos**. Para encerrar, pressione Ctrl+C e feche a janela do PowerShell.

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

## 9. Protótipo da Aplicação

O protótipo de Gestão de Farmácia foi implementado em PHP 8 e utiliza PDO com o driver `pdo_pgsql` para acessar o PostgreSQL. A aplicação segue o padrão MVC. O ponto de entrada `app/public/index.php` obtém o caminho e o método HTTP por meio de `Request`. O `Router` usa as rotas de `app/routes.php` para encaminhar a requisição ao `UsuariosController`, definido em `app/Controllers/UsuariosController.php`. O controlador valida os dados do formulário, aciona o modelo `Cliente` e carrega a visão correspondente.

### Telas e requisitos da Seção 2

| Tela | Funcionamento e requisitos demonstrados |
|---|---|
| **Cadastrar cliente** — `app/views/admin/criarUsuario.view.php` | `GET /crudUsuarios/create` apresenta o formulário. `POST /crudUsuarios/create` aciona `UsuariosController::store()`, que verifica os campos obrigatórios, o formato do CPF e o e-mail, e chama `Cliente::cadastrar()`. A gravação de nome completo, CPF, e-mail, telefone e endereço em `pessoa` demonstra o cadastro previsto em **RF01**. O vínculo com `cliente` e o registro da data de cadastro demonstram o cadastro de clientes pelo atendente previsto em **RF02**. Para a parte de **RN01** referente ao CPF, a aplicação exige 11 dígitos e o banco garante formato e unicidade com `CHECK` e `UNIQUE`. |
| **Usuários da farmácia** — `app/views/admin/crudUsuarios.view.php` | `GET /crudUsuarios` apresenta a busca. O formulário envia o nome ou parte dele em `GET /crudUsuarios/search`, no parâmetro `search`. Para um termo preenchido, `UsuariosController::index()` chama `Cliente::buscarPorNome()`. A tabela exibe ID, nome, CPF, e-mail, telefone e endereço. A tela demonstra a consulta aos dados cadastrais e de contato dos clientes (**RF01**) e permite ao atendente identificar o cliente, inclusive pelo CPF em caso de homônimos (**RF02**). |

### Abertura da conexão

Em `app/core/database/Connection.php`, `Connection::make()` lê a configuração do ambiente e abre a conexão com `new PDO(...)`. As falhas de acesso ao banco são sinalizadas por exceções. O nome padrão do banco no código é `farmacia`. Na demonstração, `testar.sh` define `PGDATABASE=farmacia_e6`.

```php
public static function make(): PDO
{
    $dsn = sprintf('pgsql:host=%s;port=%s;dbname=%s',
        getenv('PGHOST') ?: 'localhost', getenv('PGPORT') ?: '5432',
        getenv('PGDATABASE') ?: 'farmacia');
    return new PDO($dsn, getenv('PGUSER') ?: null, getenv('PGPASSWORD') ?: null,
        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
}
```

### Inserção parametrizada em uma transação

Em `app/Models/Cliente.php`, `Cliente::cadastrar()` usa a mesma conexão para os dois comandos. Cada chamada a `prepare()` define o SQL com marcadores. A chamada correspondente a `execute()` fornece os valores separadamente. O primeiro comando usa parâmetros nomeados e devolve a chave de pessoa com `RETURNING id_pessoa`. O segundo recebe essa chave no marcador posicional `?` e registra a data de cadastro com `CURRENT_DATE`.

```php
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
```

A transação começa com `beginTransaction()`. O modelo confirma as duas inserções com `commit()` após gravar o cliente. Se ocorrer uma falha, `rollBack()` desfaz as alterações da transação. Assim, uma falha no segundo comando também desfaz a inclusão da pessoa.

### Consulta parametrizada por nome

Em `app/Models/Cliente.php`, `Cliente::buscarPorNome()` associa o termo digitado ao marcador `:nome` na chamada a `execute()`. A junção por `id_pessoa` seleciona as pessoas cadastradas como clientes. A condição com `strpos` e `lower` localiza o termo em qualquer posição do nome, independentemente de maiúsculas e minúsculas. Os resultados são ordenados por nome e ID.

```php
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
```
