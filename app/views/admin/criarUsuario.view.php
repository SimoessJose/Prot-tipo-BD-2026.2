<?php $titulo = 'Cadastrar cliente'; require __DIR__ . '/header.php'; ?>
<form method="post" action="/crudUsuarios/create">
    <label>Nome completo <input name="nome_completo" required value="<?= h($dados['nome_completo'] ?? '') ?>"></label>
    <label>CPF (11 dígitos) <input name="cpf" inputmode="numeric" pattern="[0-9]{11}" maxlength="11" required value="<?= h($dados['cpf'] ?? '') ?>"></label>
    <label>E-mail <input name="email" type="email" required value="<?= h($dados['email'] ?? '') ?>"></label>
    <label>Telefone <input name="telefone" type="tel" required value="<?= h($dados['telefone'] ?? '') ?>"></label>
    <label>Endereço <input name="endereco" required value="<?= h($dados['endereco'] ?? '') ?>"></label>
    <button>Cadastrar</button>
</form>
<p><a href="/crudUsuarios">Voltar à consulta</a></p>
</main></body></html>
