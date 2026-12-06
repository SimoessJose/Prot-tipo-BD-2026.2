<?php $titulo = 'Usuários da farmácia'; require __DIR__ . '/header.php'; ?>
<form action="/crudUsuarios/search" method="get">
    <label for="search">Pesquisar clientes pelo nome</label>
    <input id="search" name="search" type="search" value="<?= h($nome) ?>" required>
    <button>Pesquisar</button>
</form>
<p><a href="/crudUsuarios/create">Cadastrar cliente</a></p>
<?php if ($usuarios !== null): ?>
<table>
    <caption>Clientes encontrados</caption>
    <thead><tr><th>ID</th><th>Nome</th><th>CPF</th><th>E-mail</th><th>Telefone</th><th>Endereço</th></tr></thead>
    <tbody>
    <?php foreach ($usuarios as $usuario): ?>
        <tr><?php foreach ($usuario as $valor): ?><td><?= h((string) $valor) ?></td><?php endforeach ?></tr>
    <?php endforeach ?>
    <?php if (!$usuarios): ?><tr><td colspan="6">Nenhum cliente encontrado.</td></tr><?php endif ?>
    </tbody>
</table>
<?php endif ?>
</main></body></html>
