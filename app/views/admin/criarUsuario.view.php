<?php $titulo = 'Cadastrar cliente'; require __DIR__ . '/header.php'; ?>
<form method="post" action="/crudUsuarios/create">
    <label>Nome completo <input name="nome_completo" maxlength="150" required value="<?= h($dados['nome_completo'] ?? '') ?>"></label>
    <label>CPF (11 dígitos) <input name="cpf" inputmode="numeric" pattern="[0-9]{11}" maxlength="11" required value="<?= h($dados['cpf'] ?? '') ?>"></label>
    <label>E-mail <input name="email" maxlength="120" type="email" required value="<?= h($dados['email'] ?? '') ?>"></label>
    <label>Telefone <input name="telefone" maxlength="20" type="tel" required value="<?= h($dados['telefone'] ?? '') ?>"></label>
    <label>Endereço <input name="endereco" maxlength="255" required value="<?= h($dados['endereco'] ?? '') ?>"></label>
    <button>Cadastrar</button>
</form>
<p><a href="/crudUsuarios">Voltar à consulta</a></p>
</main></body></html>
