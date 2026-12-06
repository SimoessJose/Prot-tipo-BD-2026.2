-- ============================================================================
-- PROJETO: Sistema de Gestão de Farmácia
-- ARQUIVO: sql/05_visoes.sql
-- ============================================================================

-- ============================================================================
-- VISÃO 1: vw_estoque_critico_gerente
-- Ator que acessa: Gerente
-- Justificativa: Consolida os lotes vencidos, próximos do vencimento (até 90 dias)
--                ou com estoque reduzido, cruzando lote, medicamento, categoria e
--                fornecedor para emissão de relatórios sanitários da ANVISA (RF13)
--                e decisões de ajuste de estoque (RF11).
-- É atualizável? NÃO. No PostgreSQL, uma visão deixa de ser automaticamente
--                atualizável quando possui múltiplas relações na cláusula FROM
--                (junções entre lote, medicamento, categoria_medicamento e
--                fornecedor), impossibilitando o mapeamento direto de INSERT,
--                UPDATE ou DELETE para uma única tabela base sem gatilhos
--                INSTEAD OF. (As colunas derivadas dias_para_vencer e
--                situacao_sanitaria também não aceitam escrita direta).
-- ============================================================================
CREATE OR REPLACE VIEW vw_estoque_critico_gerente AS
SELECT l.id_lote,
       l.numero_lote,
       m.nome_comercial,
       m.dosagem,
       m.eh_controlado,
       c.nome_categoria,
       f.razao_social AS fornecedor,
       l.data_validade,
       (l.data_validade - CURRENT_DATE) AS dias_para_vencer,
       l.quantidade_atual,
       CASE
           WHEN l.data_validade <= CURRENT_DATE THEN 'VENCIDO'
           WHEN l.data_validade <= CURRENT_DATE + 90 THEN 'PROXIMO_VENCIMENTO'
           ELSE 'ESTOQUE_BAIXO'
       END AS situacao_sanitaria
  FROM lote l
 INNER JOIN medicamento m
    ON l.id_medicamento = m.id_medicamento
 INNER JOIN categoria_medicamento c
    ON m.id_categoria = c.id_categoria
 INNER JOIN fornecedor f
    ON l.id_fornecedor = f.id_fornecedor
 WHERE l.quantidade_atual > 0
   AND (l.data_validade <= CURRENT_DATE + 90 OR l.quantidade_atual <= 5000);

-- Consulta de validação da Visão 1
SELECT *
  FROM vw_estoque_critico_gerente
 ORDER BY data_validade ASC;

-- ============================================================================
-- VISÃO 2: vw_catalogo_pdv_atendente
-- Ator que acessa: Atendente (consulta no PDV) e Gerente (manutenção de preços)
-- Justificativa: Disponibiliza uma interface simplificada de consulta rápida ao
--                catálogo de medicamentos no PDV (RF12), expondo nome, dosagem,
--                forma farmacêutica, exigência de retenção de receita e preço de
--                venda, ocultando chaves estrangeiras internas de controle.
-- É atualizável? SIM. Seleciona colunas diretamente de uma única tabela base
--                (medicamento), sem junções, sem agregações, sem GROUP BY/HAVING,
--                sem DISTINCT e sem subconsultas, mantendo a chave primária
--                (id_medicamento) projetada. Conforme a RN07, a restrição de
--                perfil para alteração de preco_venda (permitida apenas ao
--                Gerente, ficando o Atendente restrito à leitura) é aplicada
--                na camada da aplicação.
-- ============================================================================
CREATE OR REPLACE VIEW vw_catalogo_pdv_atendente AS
SELECT id_medicamento,
       nome_comercial,
       dosagem,
       forma_farmaceutica,
       eh_controlado,
       preco_venda,
       registro_anvisa
  FROM medicamento;

-- Consulta de validação da Visão 2
SELECT *
  FROM vw_catalogo_pdv_atendente
 ORDER BY nome_comercial;
