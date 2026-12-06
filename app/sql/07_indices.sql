-- ============================================================================
-- PROJETO: Sistema de Gestão de Farmácia
-- ARQUIVO: sql/07_indices.sql
-- DESCRIÇÃO: Criação de índices secundários e execução de experimentos com
--            EXPLAIN (ANALYZE, BUFFERS) antes e depois da indexação, incluindo
--            duas consultas aceleradas por índices e um caso em que o índice
--            criado é deliberadamente ignorado pelo otimizador por baixa
--            seletividade.
-- ============================================================================

-- Garante que não existam índices residuais de execuções anteriores
DROP INDEX IF EXISTS idx_item_venda_lote;
DROP INDEX IF EXISTS idx_venda_pgto_data;
DROP INDEX IF EXISTS idx_venda_atendente;
ANALYZE;

-- ============================================================================
-- EXPERIMENTO 01: Busca de itens comercializados de um lote específico
--                 (Alta seletividade: 1 lote entre 98 lotes ativos ~ 1% das linhas)
-- ============================================================================

-- 1A. ANTES DO ÍNDICE (esperado: Seq Scan em item_venda)
EXPLAIN (ANALYZE, BUFFERS)
SELECT iv.id_item_venda,
       iv.id_venda,
       iv.quantidade,
       iv.preco_unitario
  FROM item_venda iv
 WHERE iv.id_lote = 42;

-- 1B. CRIAÇÃO DO ÍNDICE E ATUALIZAÇÃO DE ESTATÍSTICAS
CREATE INDEX idx_item_venda_lote ON item_venda (id_lote);
ANALYZE item_venda;

-- 1C. DEPOIS DO ÍNDICE (esperado: Bitmap Index Scan / Index Scan em idx_item_venda_lote)
EXPLAIN (ANALYZE, BUFFERS)
SELECT iv.id_item_venda,
       iv.id_venda,
       iv.quantidade,
       iv.preco_unitario
  FROM item_venda iv
 WHERE iv.id_lote = 42;

-- ============================================================================
-- EXPERIMENTO 02: Relatório financeiro de vendas em PIX nos últimos 15 dias
--                 (Índice composto em forma_pagamento e data_hora)
-- ============================================================================

-- 2A. ANTES DO ÍNDICE (esperado: Seq Scan em venda)
EXPLAIN (ANALYZE, BUFFERS)
SELECT v.id_venda,
       v.data_hora,
       v.valor_total,
       v.id_cliente
  FROM venda v
 WHERE v.forma_pagamento = 'PIX'
   AND v.data_hora >= CURRENT_TIMESTAMP - INTERVAL '15 days';

-- 2B. CRIAÇÃO DO ÍNDICE COMPOSTO E ATUALIZAÇÃO DE ESTATÍSTICAS
CREATE INDEX idx_venda_pgto_data ON venda (forma_pagamento, data_hora);
ANALYZE venda;

-- 2C. DEPOIS DO ÍNDICE (esperado: Index Scan using idx_venda_pgto_data)
EXPLAIN (ANALYZE, BUFFERS)
SELECT v.id_venda,
       v.data_hora,
       v.valor_total,
       v.id_cliente
  FROM venda v
 WHERE v.forma_pagamento = 'PIX'
   AND v.data_hora >= CURRENT_TIMESTAMP - INTERVAL '15 days';

-- ============================================================================
-- EXPERIMENTO 03: Caso em que o índice criado NÃO é utilizado pelo otimizador
--                 (Baixa seletividade: filtro retorna ~50% da tabela venda)
-- ============================================================================

-- 3A. CRIAÇÃO DO ÍNDICE EM COLUNA DE BAIXA CARDINALIDADE (apenas 2 atendentes: id 4 e 5)
CREATE INDEX idx_venda_atendente ON venda (id_atendente);
ANALYZE venda;

-- 3B. EXECUÇÃO DA CONSULTA COM EXPLAIN ANALYZE
-- Como id_atendente = 4 corresponde a ~100.000 de 200.007 linhas (50% da tabela),
-- o otimizador opta por Seq Scan em vez de idx_venda_atendente, pois o custo de
-- leitura aleatória via índice somado ao acesso às páginas da heap supera a
-- leitura sequencial direta da tabela inteira.
EXPLAIN (ANALYZE, BUFFERS)
SELECT COUNT(*),
       SUM(valor_total)
  FROM venda
 WHERE id_atendente = 4;
