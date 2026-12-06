<?php
function h(string $valor): string {
    return htmlspecialchars($valor, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
?>
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title><?= h($titulo) ?> | Gestão de Farmácia</title>
<link rel="stylesheet" href="/crudUsuarios.css">
</head>
<body>
<header><h1><?= h($titulo) ?></h1></header>
<main>
<?php if ($mensagem !== ''): ?><p role="status"><?= h($mensagem) ?></p><?php endif ?>
