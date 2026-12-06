-- ============================================================================
-- SUÍTE DE VERIFICAÇÃO DOS GATILHOS (CASOS BARRADOS E CASOS QUE PASSAM)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- VERIFICAÇÃO 01 (Gatilho 01 - RN03): Caso BARRADO (venda de lote vencido)
-- Resultado esperado: Rejeição imediata com erro da RN03 ao tentar vender o
--                     id_lote = 6 (LOTE-VENC-06, vencido há 10 dias).
-- Mensagem de erro devolvida pelo SGBD:
--   ERROR: RN03 violada: o lote LOTE-VENC-06 (id_lote = 6) encontra-se vencido ...
-- ----------------------------------------------------------------------------
INSERT INTO item_venda (quantidade, preco_unitario, id_venda, id_lote)
VALUES (1, 18.00, 1, 6);

-- ----------------------------------------------------------------------------
-- VERIFICAÇÃO 02 (Gatilho 03 - RN04): Caso BARRADO (controlado sem receita)
-- Resultado esperado: Ao tentar concluir a transação com venda de medicamento
--                     controlado (id_lote = 2, Zoloft) sem inserir receita,
--                     o gatilho deferido barra o COMMIT com erro da RN04.
-- Mensagem de erro devolvida pelo SGBD:
--   ERROR: RN04 violada: o medicamento controlado "Zoloft" ... exige o cadastro de receita médica ...
-- ----------------------------------------------------------------------------
BEGIN;
INSERT INTO venda (forma_pagamento, id_cliente, id_atendente)
VALUES ('PIX', 1, 4);

INSERT INTO item_venda (quantidade, preco_unitario, id_venda, id_lote)
VALUES (1, 85.90, currval('venda_id_venda_seq'), 2);
COMMIT;

-- Caso a sessão permaneça em estado de transação abortada após o erro acima:
ROLLBACK;

-- ----------------------------------------------------------------------------
-- VERIFICAÇÃO 03 (Gatilho 04 - RN10): Caso BARRADO (tentativa de UPDATE/DELETE em receita)
-- Resultado esperado: Bloqueio tanto na alteração quanto na exclusão da receita 1.
-- Mensagem de erro devolvida pelo SGBD:
--   ERROR: RN10 violada: registros de receita_medica (id_receita = 1) são imutáveis ...
-- ----------------------------------------------------------------------------
UPDATE receita_medica
   SET crm_medico = '000000'
 WHERE id_receita = 1;

DELETE FROM receita_medica
 WHERE id_receita = 1;

-- ----------------------------------------------------------------------------
-- VERIFICAÇÃO 04 (Gatilho 05 - RN11): Caso BARRADO (funcionário sem subclasse)
-- Resultado esperado: Ao inserir um registro em funcionario com cargo ATENDENTE
--                     sem inserir o registro correspondente em atendente, o
--                     gatilho deferido barra o COMMIT com erro da RN11.
-- Mensagem de erro devolvida pelo SGBD:
--   ERROR: RN11 violada: o funcionário 7 com cargo ATENDENTE não possui registro em atendente.
-- ----------------------------------------------------------------------------
BEGIN;
INSERT INTO pessoa (nome_completo, cpf, email, telefone, endereco)
VALUES ('Teste Funcionario Sem Subclasse', '99999999999', 'teste@farmacia.com', '32999990000', 'Rua Teste, 1');

INSERT INTO funcionario (id_pessoa, cargo, senha)
VALUES (currval('pessoa_id_pessoa_seq'), 'ATENDENTE', 'hash_teste');
COMMIT;

-- Caso a sessão permaneça em estado de transação abortada após o erro acima:
ROLLBACK;

-- ----------------------------------------------------------------------------
-- VERIFICAÇÃO 05 (Gatilhos 01, 02, 03 e 05 - RN03, RN04, RN05, RN08 e RN11):
-- Caso APROVADO (transação completa válida com especialização e receita)
-- Resultado esperado: Todos os gatilhos deferidos são validados sem erro via
--                     SET CONSTRAINTS ALL IMMEDIATE; o valor_total da venda
--                     é atualizado para 257.70 e o saldo do lote 2 é deduzido
--                     em 3 unidades (antes de desfazer a transação de teste).
-- ----------------------------------------------------------------------------
BEGIN;
-- 1) Testa RN11 aprovada (funcionário + subclasse na mesma transação)
INSERT INTO pessoa (nome_completo, cpf, email, telefone, endereco)
VALUES ('Teste Atendente Valido', '88888888888', 'valido@farmacia.com', '32999998888', 'Rua Valida, 2');

INSERT INTO funcionario (id_pessoa, cargo, senha)
VALUES (currval('pessoa_id_pessoa_seq'), 'ATENDENTE', 'hash_valido');

INSERT INTO atendente (id_pessoa, cargo, numero_caixa)
VALUES (currval('pessoa_id_pessoa_seq'), 'ATENDENTE', 9);

-- 2) Testa venda de controlado com receita (RN03, RN04, RN05 e RN08)
INSERT INTO venda (data_hora, valor_total, forma_pagamento, id_cliente, id_atendente)
VALUES (CURRENT_TIMESTAMP, 0.00, 'PIX', 1, 4);

INSERT INTO item_venda (quantidade, preco_unitario, id_venda, id_lote)
VALUES (3, 85.90, currval('venda_id_venda_seq'), 2);

INSERT INTO receita_medica (caminho_foto, data_emissao, nome_medico, crm_medico, uf_crm, id_item_venda)
VALUES ('/fotos/receitas/rec_teste_ok.jpg', CURRENT_DATE, 'Dr. Teste Valido', '555111', 'MG', currval('item_venda_id_item_venda_seq'));

-- Força a verificação imediata de TODOS os gatilhos deferidos (RN04 e RN11) antes do ROLLBACK
SET CONSTRAINTS ALL IMMEDIATE;

SELECT id_venda, valor_total
  FROM venda
 WHERE id_venda = currval('venda_id_venda_seq');

SELECT id_lote, quantidade_atual AS saldo_depois
  FROM lote
 WHERE id_lote = 2;
ROLLBACK;
