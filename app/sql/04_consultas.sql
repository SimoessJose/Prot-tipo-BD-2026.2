-- ============================================================================
-- PROJETO: Sistema de Gestão de Farmácia
-- ARQUIVO: sql/04_consultas.sql
-- ============================================================================

-- ============================================================================
-- CONSULTA 01: Junção explícita com INNER JOIN ... ON
-- Pergunta de negócio: Quais são os nomes comerciais, dosagens, fabricantes e
--                      categorias dos medicamentos controlados?
-- Operadores/Recursos: INNER JOIN ... ON, seleção (WHERE), ordenação (ORDER BY).
-- ============================================================================
SELECT m.nome_comercial,
       m.dosagem,
       f.razao_social   AS fabricante,
       c.nome_categoria AS categoria
  FROM medicamento m
 INNER JOIN fabricante f
    ON m.id_fabricante = f.id_fabricante
 INNER JOIN categoria_medicamento c
    ON m.id_categoria = c.id_categoria
 WHERE m.eh_controlado = TRUE
 ORDER BY m.nome_comercial;

-- ============================================================================
-- CONSULTA 02: Junção implícita na cláusula WHERE
-- Pergunta de negócio: Quais foram as vendas mais recentes pagas em cartão
--                      (crédito ou débito), identificando cliente e atendente?
-- Operadores/Recursos: Junção implícita (vírgula no FROM + condição no WHERE).
-- ============================================================================
SELECT v.id_venda,
       v.data_hora,
       v.forma_pagamento,
       v.valor_total,
       pc.nome_completo AS nome_cliente,
       pa.nome_completo AS nome_atendente
  FROM venda v,
       cliente c,
       pessoa pc,
       atendente a,
       pessoa pa
 WHERE v.id_cliente   = c.id_pessoa
   AND c.id_pessoa    = pc.id_pessoa
   AND v.id_atendente = a.id_pessoa
   AND a.id_pessoa    = pa.id_pessoa
   AND v.forma_pagamento IN ('CARTAO_CREDITO', 'CARTAO_DEBITO')
 ORDER BY v.data_hora DESC
 LIMIT 15;

-- ============================================================================
-- CONSULTA 03: Junção com cláusula USING
-- Pergunta de negócio: Quais lotes possuem validade vigente e saldo disponível
--                      em estoque, informando o medicamento e o fornecedor?
-- Operadores/Recursos: INNER JOIN ... USING (colunas de junção homônimas).
-- ============================================================================
SELECT l.numero_lote,
       m.nome_comercial,
       m.dosagem,
       f.razao_social AS fornecedor,
       l.data_validade,
       l.quantidade_atual
  FROM lote l
 INNER JOIN medicamento m USING (id_medicamento)
 INNER JOIN fornecedor  f USING (id_fornecedor)
 WHERE l.data_validade > CURRENT_DATE
   AND l.quantidade_atual > 0
 ORDER BY l.data_validade ASC;

-- ============================================================================
-- CONSULTA 04: Junção natural com NATURAL JOIN
-- Pergunta de negócio: Quais ajustes manuais de estoque foram realizados nos
--                      lotes cadastrados e quais os motivos registrados?
-- Operadores/Recursos: NATURAL JOIN (entre ajuste_estoque e lote por id_lote).
-- ============================================================================
SELECT ae.id_ajuste,
       ae.data_hora,
       ae.tipo_ajuste,
       ae.quantidade_ajustada,
       ae.motivo,
       l.numero_lote,
       l.quantidade_atual
  FROM ajuste_estoque ae
NATURAL JOIN lote l
 ORDER BY ae.data_hora DESC;

-- ============================================================================
-- CONSULTA 05: Junção externa à esquerda (LEFT OUTER JOIN)
-- Pergunta de negócio: Quais são todos os medicamentos do catálogo e seus
--                      respectivos lotes, incluindo medicamentos ainda sem lote?
-- Operadores/Recursos: LEFT OUTER JOIN (preserva medicamentos sem lote).
-- ============================================================================
SELECT m.id_medicamento,
       m.nome_comercial,
       m.dosagem,
       l.numero_lote,
       l.quantidade_atual,
       l.data_validade
  FROM medicamento m
  LEFT OUTER JOIN lote l
    ON m.id_medicamento = l.id_medicamento
 ORDER BY m.id_medicamento, l.numero_lote;

-- ============================================================================
-- CONSULTA 06: Junção externa à direita (RIGHT OUTER JOIN)
-- Pergunta de negócio: Quais foram os itens comercializados nas vendas manuais
--                      (vendas 1 a 7) e os dados da receita médica retida,
--                      preservando também os itens isentos de receita?
-- Operadores/Recursos: RIGHT OUTER JOIN (preserva todos os itens filtrados).
-- ============================================================================
SELECT iv.id_venda,
       iv.id_item_venda,
       m.nome_comercial,
       iv.quantidade,
       rm.id_receita,
       rm.nome_medico,
       rm.crm_medico,
       rm.uf_crm
  FROM receita_medica rm
 RIGHT OUTER JOIN item_venda iv
    ON rm.id_item_venda = iv.id_item_venda
 INNER JOIN lote l
    ON iv.id_lote = l.id_lote
 INNER JOIN medicamento m
    ON l.id_medicamento = m.id_medicamento
 WHERE iv.id_venda <= 7
 ORDER BY iv.id_venda, iv.id_item_venda;

-- ============================================================================
-- CONSULTA 07: Diferença de conjuntos (EXCEPT)
-- Pergunta de negócio: Quais medicamentos cadastrados no catálogo nunca foram
--                      vendidos?
-- Operadores/Recursos: EXCEPT (diferença entre catálogo e medicamentos vendidos).
-- ============================================================================
SELECT m.id_medicamento,
       m.nome_comercial,
       m.dosagem
  FROM medicamento m
EXCEPT
SELECT DISTINCT m.id_medicamento,
       m.nome_comercial,
       m.dosagem
  FROM medicamento m
 INNER JOIN lote l
    ON m.id_medicamento = l.id_medicamento
 INNER JOIN item_venda iv
    ON l.id_lote = iv.id_lote
 ORDER BY id_medicamento;

-- ============================================================================
-- CONSULTA 08: Divisão relacional (Duplo NOT EXISTS)
-- Pergunta de negócio: Quais clientes já compraram medicamentos fabricados
--                      por TODOS os fabricantes cadastrados na farmácia?
-- Operadores/Recursos: Divisão relacional via duplo NOT EXISTS.
-- ============================================================================
SELECT c.id_pessoa AS id_cliente,
       p.nome_completo,
       p.cpf
  FROM cliente c
 INNER JOIN pessoa p
    ON c.id_pessoa = p.id_pessoa
 WHERE NOT EXISTS (
     SELECT 1
       FROM fabricante f
      WHERE NOT EXISTS (
          SELECT 1
            FROM venda v
           INNER JOIN item_venda iv
              ON v.id_venda = iv.id_venda
           INNER JOIN lote l
              ON iv.id_lote = l.id_lote
           INNER JOIN medicamento m
              ON l.id_medicamento = m.id_medicamento
           WHERE v.id_cliente = c.id_pessoa
             AND m.id_fabricante = f.id_fabricante
      )
 )
 ORDER BY p.nome_completo;

-- ============================================================================
-- CONSULTA 09: Agrupamento com GROUP BY e HAVING (Faturamento por Medicamento)
-- Pergunta de negócio: Quais medicamentos geraram faturamento bruto acumulado
--                      superior a R$ 1.000.000,00 e quantas unidades venderam?
-- Operadores/Recursos: GROUP BY, SUM, COUNT, HAVING.
-- ============================================================================
SELECT m.id_medicamento,
       m.nome_comercial,
       m.dosagem,
       COUNT(iv.id_item_venda)                AS total_itens_vendidos,
       SUM(iv.quantidade)                     AS unidades_vendidas,
       SUM(iv.quantidade * iv.preco_unitario) AS faturamento_total
  FROM medicamento m
 INNER JOIN lote l
    ON m.id_medicamento = l.id_medicamento
 INNER JOIN item_venda iv
    ON l.id_lote = iv.id_lote
 GROUP BY m.id_medicamento, m.nome_comercial, m.dosagem
HAVING SUM(iv.quantidade * iv.preco_unitario) > 1000000.00
 ORDER BY faturamento_total DESC;

-- ============================================================================
-- CONSULTA 10: Agrupamento com GROUP BY e HAVING (Desempenho de Atendentes)
-- Pergunta de negócio: Quais atendentes registraram mais de 50.000 vendas e
--                      alcançaram ticket médio superior a R$ 100,00?
-- Operadores/Recursos: GROUP BY, COUNT, AVG, ROUND, HAVING.
-- ============================================================================
SELECT a.id_pessoa                  AS id_atendente,
       p.nome_completo              AS nome_atendente,
       a.numero_caixa,
       COUNT(v.id_venda)            AS qtd_vendas,
       ROUND(AVG(v.valor_total), 2) AS ticket_medio
  FROM atendente a
 INNER JOIN pessoa p
    ON a.id_pessoa = p.id_pessoa
 INNER JOIN venda v
    ON a.id_pessoa = v.id_atendente
 GROUP BY a.id_pessoa, p.nome_completo, a.numero_caixa
HAVING COUNT(v.id_venda) > 50000
   AND AVG(v.valor_total) > 100.00
 ORDER BY ticket_medio DESC;

-- ============================================================================
-- CONSULTA 11: Subconsulta correlacionada (Comparação com média da categoria)
-- Pergunta de negócio: Quais medicamentos possuem preço de venda superior à
--                      média de preços dos medicamentos da sua própria categoria?
-- Operadores/Recursos: Subconsulta correlacionada no WHERE referenciando m1.
-- ============================================================================
SELECT m1.id_medicamento,
       m1.nome_comercial,
       c.nome_categoria,
       m1.preco_venda
  FROM medicamento m1
 INNER JOIN categoria_medicamento c
    ON m1.id_categoria = c.id_categoria
 WHERE m1.preco_venda > (
     SELECT AVG(m2.preco_venda)
       FROM medicamento m2
      WHERE m2.id_categoria = m1.id_categoria
 )
 ORDER BY c.nome_categoria, m1.preco_venda DESC;

-- ============================================================================
-- CONSULTA 12: Subconsulta correlacionada (Contagem de receitas por cliente)
-- Pergunta de negócio: Quais clientes possuem receitas médicas retidas na
--                      farmácia e qual o total de receitas retidas de cada um?
-- Operadores/Recursos: Subconsulta correlacionada no SELECT e no WHERE (EXISTS).
-- ============================================================================
SELECT c.id_pessoa AS id_cliente,
       p.nome_completo,
       p.cpf,
       (
           SELECT COUNT(*)
             FROM receita_medica rm
            INNER JOIN item_venda iv
               ON rm.id_item_venda = iv.id_item_venda
            INNER JOIN venda v
               ON iv.id_venda = v.id_venda
            WHERE v.id_cliente = c.id_pessoa
       ) AS total_receitas_retidas
  FROM cliente c
 INNER JOIN pessoa p
    ON c.id_pessoa = p.id_pessoa
 WHERE EXISTS (
     SELECT 1
       FROM receita_medica rm
      INNER JOIN item_venda iv
         ON rm.id_item_venda = iv.id_item_venda
      INNER JOIN venda v
         ON iv.id_venda = v.id_venda
      WHERE v.id_cliente = c.id_pessoa
 )
 ORDER BY total_receitas_retidas DESC, p.nome_completo;

-- ============================================================================
-- CONSULTA 13: União de conjuntos (UNION) com BETWEEN e LIKE
-- Pergunta de negócio: Quais medicamentos com registro ANVISA iniciado por
--                      '10043' exigem atenção sanitária, seja por serem
--                      controlados ou por possuírem lote vencido ou a vencer
--                      nos próximos 30 dias ainda com saldo em estoque?
-- Operadores/Recursos: UNION (eliminação de duplicatas), BETWEEN, LIKE.
-- ============================================================================
SELECT m.id_medicamento,
       m.nome_comercial,
       m.dosagem,
       'CONTROLADO' AS motivo_alerta
  FROM medicamento m
 WHERE m.eh_controlado = TRUE
   AND m.registro_anvisa LIKE '10043%'
UNION
SELECT m.id_medicamento,
       m.nome_comercial,
       m.dosagem,
       'VALIDADE_CRITICA' AS motivo_alerta
  FROM medicamento m
 INNER JOIN lote l
    ON m.id_medicamento = l.id_medicamento
 WHERE l.quantidade_atual > 0
   AND m.registro_anvisa LIKE '10043%'
   AND l.data_validade BETWEEN (CURRENT_DATE - INTERVAL '365 days') AND (CURRENT_DATE + INTERVAL '30 days')
 ORDER BY id_medicamento, motivo_alerta;

-- ============================================================================
-- CONSULTA 14: Interseção de conjuntos (INTERSECT) e verificação IS NULL
-- Pergunta de negócio: Quais clientes já compraram tanto medicamentos
--                      controlados (eh_controlado = TRUE) quanto medicamentos
--                      comuns (eh_controlado = FALSE e sem receita vinculada)?
-- Operadores/Recursos: INTERSECT, LEFT JOIN, IS NULL.
-- ============================================================================
SELECT c.id_pessoa AS id_cliente,
       p.nome_completo,
       p.cpf
  FROM cliente c
 INNER JOIN pessoa p
    ON c.id_pessoa = p.id_pessoa
 INNER JOIN venda v
    ON c.id_pessoa = v.id_cliente
 INNER JOIN item_venda iv
    ON v.id_venda = iv.id_venda
 INNER JOIN lote l
    ON iv.id_lote = l.id_lote
 INNER JOIN medicamento m
    ON l.id_medicamento = m.id_medicamento
 WHERE m.eh_controlado = TRUE
INTERSECT
SELECT c.id_pessoa AS id_cliente,
       p.nome_completo,
       p.cpf
  FROM cliente c
 INNER JOIN pessoa p
    ON c.id_pessoa = p.id_pessoa
 INNER JOIN venda v
    ON c.id_pessoa = v.id_cliente
 INNER JOIN item_venda iv
    ON v.id_venda = iv.id_venda
 INNER JOIN lote l
    ON iv.id_lote = l.id_lote
 INNER JOIN medicamento m
    ON l.id_medicamento = m.id_medicamento
  LEFT JOIN receita_medica rm
    ON iv.id_item_venda = rm.id_item_venda
 WHERE m.eh_controlado = FALSE
   AND rm.id_receita IS NULL
 ORDER BY nome_completo;
