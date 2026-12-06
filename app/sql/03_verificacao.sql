-- ============================================================================
-- PROJETO: Sistema de Gestão de Farmácia
-- ARQUIVO: sql/03_verificacao.sql
-- ============================================================================

-- ============================================================================
-- TESTE 01: Violação de Chave Primária (PRIMARY KEY)
-- Regra verificada: Integridade de Entidade (PK em pessoa)
-- Resultado esperado: Rejeição da inserção por chave primária duplicada.
-- Mensagem de erro devolvida pelo SGBD:
--   ERROR: duplicate key value violates unique constraint "pessoa_pkey"
-- ============================================================================
INSERT INTO pessoa (id_pessoa, nome_completo, cpf, email, telefone, endereco)
VALUES (1, 'Teste PK Duplicada', '99999999901', 'pkdup@email.com', '32988880001', 'Rua X, 10');

-- ============================================================================
-- TESTE 02: Unicidade de CPF (UNIQUE)
-- Regra verificada: RN01 (UNIQUE uq_pessoa_cpf)
-- Resultado esperado: Rejeição da inserção por CPF duplicado.
-- Mensagem de erro devolvida pelo SGBD:
--   ERROR: duplicate key value violates unique constraint "uq_pessoa_cpf"
-- ============================================================================
INSERT INTO pessoa (nome_completo, cpf, email, telefone, endereco)
VALUES ('Teste CPF Duplicado', '11111111111', 'cpfdup@email.com', '32988880002', 'Rua X, 20');

-- ============================================================================
-- TESTE 03: Formato inválido de CPF (CHECK)
-- Regra verificada: RN01 (CHECK chk_pessoa_cpf_formato)
-- Resultado esperado: Rejeição da inserção por CPF fora do padrão de 11 dígitos.
-- Mensagem de erro devolvida pelo SGBD:
--   ERROR: new row for relation "pessoa" violates check constraint "chk_pessoa_cpf_formato"
-- ============================================================================
INSERT INTO pessoa (nome_completo, cpf, email, telefone, endereco)
VALUES ('Teste CPF Invalido', '123ABC', 'cpfinv@email.com', '32988880003', 'Rua X, 30');

-- ============================================================================
-- TESTE 04: Unicidade e formato de CNPJ em Fabricante e Fornecedor (UNIQUE/CHECK)
-- Regra verificada: RN01 (UNIQUE uq_fabricante_cnpj e CHECK chk_fornecedor_cnpj_formato)
-- Resultado esperado: Rejeição por duplicidade de CNPJ em fabricante e formato inválido em fornecedor.
-- Mensagens de erro devolvidas pelo SGBD:
--   ERROR: duplicate key value violates unique constraint "uq_fabricante_cnpj"
--   ERROR: new row for relation "fornecedor" violates check constraint "chk_fornecedor_cnpj_formato"
-- ============================================================================
INSERT INTO fabricante (razao_social, cnpj, telefone, email)
VALUES ('Lab Duplicado', '11111111000111', '1133334444', 'dup@lab.com');

INSERT INTO fornecedor (razao_social, cnpj, telefone, email, endereco)
VALUES ('Fornecedor Invalido', '12345', '3233330000', 'inv@forn.com', 'Rua Y, 50');

-- ============================================================================
-- TESTE 05: Data de validade anterior ou igual à data de fabricação (CHECK)
-- Regra verificada: RN02 (CHECK chk_lote_validade)
-- Resultado esperado: Rejeição da inserção por data_validade <= data_fabricacao.
-- Mensagem de erro devolvida pelo SGBD:
--   ERROR: new row for relation "lote" violates check constraint "chk_lote_validade"
-- ============================================================================
INSERT INTO lote (numero_lote, data_fabricacao, data_validade, quantidade_comprada, quantidade_atual, preco_custo, id_medicamento, id_fornecedor)
VALUES ('LOTE-INVALIDO-01', '2026-06-15', '2026-06-10', 100, 100, 10.00, 1, 1);

-- ============================================================================
-- TESTE 06: Saldo atual de estoque negativo ou maior que o comprado (CHECK)
-- Regra verificada: RN06 (CHECK chk_lote_qtd_atual)
-- Resultado esperado: Rejeição da atualização que deixa quantidade_atual < 0 ou > quantidade_comprada.
-- Mensagens de erro devolvidas pelo SGBD:
--   ERROR: new row for relation "lote" violates check constraint "chk_lote_qtd_atual"
-- ============================================================================
UPDATE lote
   SET quantidade_atual = -1
 WHERE id_lote = 1;

UPDATE lote
   SET quantidade_atual = quantidade_comprada + 10
 WHERE id_lote = 2;

-- ============================================================================
-- TESTE 07: Obrigatoriedade do CRM na receita médica (NOT NULL)
-- Regra verificada: RN09 (NOT NULL na coluna crm_medico)
-- Resultado esperado: Rejeição da inserção por valor nulo em coluna obrigatória.
-- Mensagem de erro devolvida pelo SGBD:
--   ERROR: null value in column "crm_medico" of relation "receita_medica" violates not-null constraint
-- ============================================================================
INSERT INTO receita_medica (caminho_foto, data_emissao, nome_medico, crm_medico, uf_crm, id_item_venda)
VALUES ('/fotos/receitas/rec_erro.jpg', CURRENT_DATE, 'Dr. Sem CRM', NULL, 'MG', 3);

-- ============================================================================
-- TESTE 08: Obrigatoriedade da UF do CRM e formato válido (NOT NULL e CHECK)
-- Regra verificada: RN09 (NOT NULL na coluna uf_crm e CHECK chk_receita_uf)
-- Resultado esperado: Rejeição da inserção por UF nula ou em formato inválido.
-- Mensagens de erro devolvidas pelo SGBD:
--   ERROR: null value in column "uf_crm" of relation "receita_medica" violates not-null constraint
--   ERROR: new row for relation "receita_medica" violates check constraint "chk_receita_uf"
-- ============================================================================
INSERT INTO receita_medica (caminho_foto, data_emissao, nome_medico, crm_medico, uf_crm, id_item_venda)
VALUES ('/fotos/receitas/rec_erro2.jpg', CURRENT_DATE, 'Dr. Sem UF', '654321', NULL, 3);

INSERT INTO receita_medica (caminho_foto, data_emissao, nome_medico, crm_medico, uf_crm, id_item_venda)
VALUES ('/fotos/receitas/rec_erro3.jpg', CURRENT_DATE, 'Dr. UF Invalida', '654321', 'mg', 3);

-- ============================================================================
-- TESTE 09: Exclusividade (Disjunção) da Especialização de Funcionário (FK Composta)
-- Regra verificada: RN11 (FK composta (id_pessoa, cargo) em gerente e atendente)
-- Resultado esperado: Rejeição da tentativa de cadastrar um ATENDENTE (id_pessoa = 4)
--                     como GERENTE e de um GERENTE (id_pessoa = 3) como ATENDENTE.
-- Mensagens de erro devolvidas pelo SGBD:
--   ERROR: insert or update on table "gerente" violates foreign key constraint "fk_gerente_funcionario"
--   ERROR: insert or update on table "atendente" violates foreign key constraint "fk_atendente_funcionario"
-- ============================================================================
INSERT INTO gerente (id_pessoa, limite_desconto)
VALUES (4, 10.00);

INSERT INTO atendente (id_pessoa, numero_caixa)
VALUES (3, 3);

-- ============================================================================
-- TESTE 10: Violação de Chave Estrangeira (FOREIGN KEY)
-- Regra verificada: Integridade Referencial (FK fk_venda_cliente)
-- Resultado esperado: Rejeição da venda para um id_cliente inexistente.
-- Mensagem de erro devolvida pelo SGBD:
--   ERROR: insert or update on table "venda" violates foreign key constraint "fk_venda_cliente"
-- ============================================================================
INSERT INTO venda (valor_total, forma_pagamento, id_cliente, id_atendente)
VALUES (50.00, 'PIX', 999999, 4);

-- ============================================================================
-- TESTE 11: Ação Referencial ON DELETE RESTRICT
-- Regra verificada: Integridade Referencial (FK fk_medicamento_fabricante)
-- Resultado esperado: Bloqueio da exclusão de fabricante com medicamentos vinculados.
-- Mensagem de erro devolvida pelo SGBD:
--   ERROR: update or delete on table "fabricante" violates foreign key constraint "fk_medicamento_fabricante" on table "medicamento"
-- ============================================================================
DELETE FROM fabricante
 WHERE id_fabricante = 1;

-- ============================================================================
-- TESTE 12: Ação Referencial ON DELETE CASCADE
-- Regra verificada: Integridade Referencial (FK fk_cliente_pessoa)
-- Resultado esperado: Inserção e posterior exclusão em pessoa propaga a exclusão para cliente,
--                     resultando em 0 linhas na consulta subsequente.
-- Mensagem de erro devolvida pelo SGBD:
--   Nenhuma (operação válida; executada com sucesso e 0 linhas restantes em cliente para o id inserido).
-- ============================================================================
INSERT INTO pessoa (id_pessoa, nome_completo, cpf, email, telefone, endereco)
VALUES (99, 'Cliente Temporario Cascade', '99999999999', 'cascade@email.com', '32988889999', 'Rua Cascade, 1');

INSERT INTO cliente (id_pessoa, data_cadastro)
VALUES (99, CURRENT_DATE);

DELETE FROM pessoa
 WHERE id_pessoa = 99;

SELECT COUNT(*) AS linhas_restantes_cliente
  FROM cliente
 WHERE id_pessoa = 99;
