-- Demonstração prática da atualizabilidade da Visão 2 dentro de transação
BEGIN;

UPDATE vw_catalogo_pdv_atendente
   SET preco_venda = 16.00
 WHERE id_medicamento = 1;

-- Conferência da alteração propagada para a tabela base medicamento
SELECT id_medicamento, nome_comercial, preco_venda
  FROM medicamento
 WHERE id_medicamento = 1;

ROLLBACK;

-- Conferência da restauração automática do preço original após o ROLLBACK
SELECT id_medicamento, nome_comercial, preco_venda
  FROM medicamento
 WHERE id_medicamento = 1;
