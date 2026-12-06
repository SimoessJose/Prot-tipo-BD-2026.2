-- ============================================================================
-- PROJETO: Sistema de Gestão de Farmácia
-- ARQUIVO: sql/02_carga.sql
-- ============================================================================


-- ============================================================================
-- 1. POVOAMENTO DAS TABELAS DE PESSOA E HIERARQUIA
-- ============================================================================

INSERT INTO pessoa (nome_completo, cpf, email, telefone, endereco) VALUES
('Carlos Cliente Silva', '11111111111', 'carlos@email.com',   '32999991111', 'Rua A, 123'),
('Maria Cliente Souza',  '22222222222', 'maria@email.com',    '32999992222', 'Rua B, 456'),
('Ana Gerente Costa',    '33333333333', 'ana@farmacia.com',   '32999993333', 'Rua C, 789'),
('João Atendente Melo',  '44444444444', 'joao@farmacia.com',  '32999994444', 'Rua D, 101'),
('Lucas Atendente Rosa', '55555555555', 'lucas@farmacia.com', '32999995555', 'Rua E, 202'),
('Fernanda Lima Alves',  '66666666666', 'fernanda@email.com', '32999996666', 'Rua F, 303');

-- Clientes (incluindo João id=4 para demonstrar especialização compartilhada (p, c))
INSERT INTO cliente (id_pessoa, data_cadastro) VALUES
(1, CURRENT_DATE - 60),
(2, CURRENT_DATE - 30),
(4, CURRENT_DATE - 10),
(6, CURRENT_DATE - 5);

INSERT INTO funcionario (id_pessoa, cargo, senha) VALUES
(3, 'GERENTE',   'hash_senha_3'),
(4, 'ATENDENTE', 'hash_senha_4'),
(5, 'ATENDENTE', 'hash_senha_5');

INSERT INTO gerente (id_pessoa, cargo, limite_desconto) VALUES
(3, 'GERENTE', 20.00);

INSERT INTO atendente (id_pessoa, cargo, numero_caixa) VALUES
(4, 'ATENDENTE', 1),
(5, 'ATENDENTE', 2);

-- ============================================================================
-- 2. CATÁLOGO, FABRICANTES, FORNECEDORES E MEDICAMENTOS
-- ============================================================================

INSERT INTO fabricante (razao_social, cnpj, telefone, email) VALUES
('Eurofarma Laboratórios', '11111111000111', '1144443333', 'contato@eurofarma.com.br'),
('Medley Farmacêutica',    '22222222000122', '1155554444', 'sac@medley.com.br'),
('EMS S/A',                '55555555000155', '1938879800', 'atendimento@ems.com.br');

INSERT INTO fornecedor (razao_social, cnpj, telefone, email, endereco) VALUES
('Distrimed Distribuidora',  '33333333000133', '3233332222', 'vendas@distrimed.com.br',  'Av. Brasil, 1000'),
('FarmaLog Logística',       '44444444000144', '3244441111', 'log@farmalog.com.br',    'Rodovia BR 040, km 800'),
('Profarma Distribuidora',   '66666666000166', '2133334444', 'comercial@profarma.com.br', 'Av. Rio Branco, 500'),
('Panpharma Medicamentos',   '77777777000177', '1133335555', 'pedidos@panpharma.com.br',  'Rua das Indústrias, 200'),
('SantaCruz Distribuidora',  '88888888000188', '4133336666', 'sac@santacruz.com.br',     'Rodovia BR 116, km 12');

INSERT INTO categoria_medicamento (nome_categoria, descricao) VALUES
('Analgésico e Antitérmico', 'Tratamento de dores leves e febre.'),
('Antidepressivo',           'Medicamentos sujeitos a controle especial (Portaria 344/98).'),
('Antibiótico',              'Antimicrobianos sujeitos à retenção de receita (RDC 471/21).'),
('Anti-hipertensivo',        'Controle da pressão arterial.'),
('Ansiolítico',              'Medicamentos psicotrópicos de controle rigoroso (Lista B1).');

INSERT INTO principio_ativo (nome_substancia, descricao) VALUES
('Dipirona Monoidratada',     'Analgésico e antipirético.'),
('Cafeína',                   'Estimulante do sistema nervoso central.'),
('Cloridrato de Sertralina',  'Inibidor seletivo da recaptação de serotonina.'),
('Amoxicilina Tri-hidratada', 'Antibiótico penicilínico de amplo espectro.'),
('Losartana Potássica',       'Antagonista do receptor de angiotensina II.'),
('Clonazepam',                'Benzodiazepínico de ação ansiolítica e anticonvulsivante.');

INSERT INTO medicamento (nome_comercial, dosagem, forma_farmaceutica, eh_controlado, preco_venda, registro_anvisa, id_fabricante, id_categoria) VALUES
('Novalgina',      '1g',    'Comprimido', FALSE, 15.50, '1004300000010', 1, 1),
('Zoloft',         '50mg',  'Comprimido', TRUE,  85.90, '1004300000021', 2, 2),
('Amoxil',         '500mg', 'Cápsula',    TRUE,  42.00, '1004300000032', 3, 3),
('Aradois',        '50mg',  'Comprimido', FALSE, 28.40, '1004300000043', 1, 4),
('Rivotril',       '2mg',   'Comprimido', TRUE,  34.50, '1004300000054', 1, 5),
('Dorflex Uno',    '1g',    'Comprimido', FALSE, 18.00, '1004300000065', 2, 1),
('Neosaldina Gen', '300mg', 'Drágea',     FALSE, 22.90, '1004300000076', 3, 1);

-- Associação N:N (Medicamentos 1 e 7 possuem associação de Dipirona + Cafeína; Medicamento 7 nunca vendido)
INSERT INTO medicamento_principio_ativo (id_medicamento, id_principio_ativo) VALUES
(1, 1),
(1, 2),
(2, 3),
(3, 4),
(4, 5),
(5, 6),
(6, 1),
(7, 1),
(7, 2);

-- ============================================================================
-- 3. ESTOQUE, LOTES (100 LOTES DISTINTOS) E AJUSTES
-- ============================================================================

-- Lotes base (id_lote 1 a 6) usados nas vendas manuais, ajustes e verificação
INSERT INTO lote (numero_lote, data_fabricacao, data_validade, quantidade_comprada, quantidade_atual, preco_custo, id_medicamento, id_fornecedor) VALUES
('LOTE-COMUM-01', CURRENT_DATE - 90,  CURRENT_DATE + 365, 500000, 500000, 5.00,  1, 1),
('LOTE-CONTR-02', CURRENT_DATE - 60,  CURRENT_DATE + 720, 500000, 500000, 45.00, 2, 2),
('LOTE-ANTIB-03', CURRENT_DATE - 45,  CURRENT_DATE + 540, 500000, 500000, 21.00, 3, 3),
('LOTE-HIPER-04', CURRENT_DATE - 30,  CURRENT_DATE + 600, 500000, 500000, 12.50, 4, 4),
('LOTE-ANSIO-05', CURRENT_DATE - 25,  CURRENT_DATE + 480, 500000, 500000, 15.00, 5, 5),
('LOTE-VENC-06',  CURRENT_DATE - 400, CURRENT_DATE - 10,  200,    200,    8.00,  6, 1);

-- Lotes adicionais (id_lote 7 a 100) distribuídos entre os medicamentos 1 a 5 para alta seletividade nos índices
INSERT INTO lote (numero_lote, data_fabricacao, data_validade, quantidade_comprada, quantidade_atual, preco_custo, id_medicamento, id_fornecedor)
SELECT
    'LOTE-EXP-' || LPAD(g::text, 3, '0'),
    CURRENT_DATE - (20 + (g % 90)),
    CURRENT_DATE + (180 + (g * 5)),
    500000,
    500000,
    ROUND((m.preco_venda * 0.45)::numeric, 2),
    ((g - 1) % 5) + 1,
    ((g - 1) % 5) + 1
FROM generate_series(7, 100) AS g
INNER JOIN medicamento m
   ON m.id_medicamento = ((g - 1) % 5) + 1;

INSERT INTO ajuste_estoque (quantidade_ajustada, tipo_ajuste, motivo, id_lote, id_gerente) VALUES
(-5,  'AVARIA',              'Embalagens amassadas no recebimento.',                 1, 3),
(-10, 'VENCIMENTO',          'Segregação de unidades vencidas para descarte.',       6, 3),
(-3,  'PERDA',               'Blister violado durante conferência de prateleira.',   2, 3),
(-2,  'CORRECAO_INVENTARIO', 'Divergência apurada na contagem cíclica mensal.',      3, 3),
(-4,  'AVARIA',              'Frascos danificados por queda no estoque.',            4, 3),
(-1,  'PERDA',               'Unidade extraviada na separação interna.',             5, 3);

-- ============================================================================
-- 4. VENDAS MANUAIS DE EXEMPLO (CONTROLADOS COM RECEITA E MÚLTIPLOS ITENS)
-- ============================================================================

-- Venda 1: Medicamento controlado (Zoloft) com receita médica
INSERT INTO venda (data_hora, valor_total, forma_pagamento, id_cliente, id_atendente) VALUES
(CURRENT_TIMESTAMP - interval '10 days', 171.80, 'DINHEIRO', 1, 4);

INSERT INTO item_venda (quantidade, preco_unitario, id_venda, id_lote) VALUES
(2, 85.90, 1, 2);

INSERT INTO receita_medica (caminho_foto, data_emissao, nome_medico, crm_medico, uf_crm, id_item_venda) VALUES
('/fotos/receitas/rec_001.jpg', CURRENT_DATE - 10, 'Dr. Roberto Lemos', '123456', 'MG', 1);

-- Venda 2: Venda mista com antibiótico (Amoxil) + anti-hipertensivo (Aradois)
INSERT INTO venda (data_hora, valor_total, forma_pagamento, id_cliente, id_atendente) VALUES
(CURRENT_TIMESTAMP - interval '8 days', 182.80, 'CARTAO_CREDITO', 6, 5);

INSERT INTO item_venda (quantidade, preco_unitario, id_venda, id_lote) VALUES
(3, 42.00, 2, 3),
(2, 28.40, 2, 4);

INSERT INTO receita_medica (caminho_foto, data_emissao, nome_medico, crm_medico, uf_crm, id_item_venda) VALUES
('/fotos/receitas/rec_002.jpg', CURRENT_DATE - 8, 'Dra. Camila Prado', '987654', 'SP', 2);

-- Venda 3: Ansiolítico (Rivotril) + Analgésico (Novalgina)
INSERT INTO venda (data_hora, valor_total, forma_pagamento, id_cliente, id_atendente) VALUES
(CURRENT_TIMESTAMP - interval '6 days', 84.50, 'PIX', 2, 4);

INSERT INTO item_venda (quantidade, preco_unitario, id_venda, id_lote) VALUES
(2, 34.50, 3, 5),
(1, 15.50, 3, 1);

INSERT INTO receita_medica (caminho_foto, data_emissao, nome_medico, crm_medico, uf_crm, id_item_venda) VALUES
('/fotos/receitas/rec_003.jpg', CURRENT_DATE - 6, 'Dr. Henrique Vasconcelos', '451290', 'RJ', 4);

-- Venda 4: Dois controlados na mesma venda (Zoloft + Rivotril), cada um com sua receita
INSERT INTO venda (data_hora, valor_total, forma_pagamento, id_cliente, id_atendente) VALUES
(CURRENT_TIMESTAMP - interval '5 days', 120.40, 'CARTAO_DEBITO', 4, 5);

INSERT INTO item_venda (quantidade, preco_unitario, id_venda, id_lote) VALUES
(1, 85.90, 4, 2),
(1, 34.50, 4, 5);

INSERT INTO receita_medica (caminho_foto, data_emissao, nome_medico, crm_medico, uf_crm, id_item_venda) VALUES
('/fotos/receitas/rec_004.jpg', CURRENT_DATE - 5, 'Dra. Mariana Siqueira', '782311', 'MG', 6),
('/fotos/receitas/rec_005.jpg', CURRENT_DATE - 5, 'Dra. Mariana Siqueira', '782311', 'MG', 7);

-- Venda 5: Antibiótico (Amoxil) para cliente 1
INSERT INTO venda (data_hora, valor_total, forma_pagamento, id_cliente, id_atendente) VALUES
(CURRENT_TIMESTAMP - interval '3 days', 84.00, 'PIX', 1, 5);

INSERT INTO item_venda (quantidade, preco_unitario, id_venda, id_lote) VALUES
(2, 42.00, 5, 3);

INSERT INTO receita_medica (caminho_foto, data_emissao, nome_medico, crm_medico, uf_crm, id_item_venda) VALUES
('/fotos/receitas/rec_006.jpg', CURRENT_DATE - 3, 'Dr. Tiago Rezende', '330912', 'ES', 8);

-- Venda 6: Ansiolítico (Rivotril) para cliente 6
INSERT INTO venda (data_hora, valor_total, forma_pagamento, id_cliente, id_atendente) VALUES
(CURRENT_TIMESTAMP - interval '2 days', 69.00, 'DINHEIRO', 6, 4);

INSERT INTO item_venda (quantidade, preco_unitario, id_venda, id_lote) VALUES
(2, 34.50, 6, 5);

INSERT INTO receita_medica (caminho_foto, data_emissao, nome_medico, crm_medico, uf_crm, id_item_venda) VALUES
('/fotos/receitas/rec_007.jpg', CURRENT_DATE - 2, 'Dra. Beatriz Nogueira', '119845', 'SP', 9);

-- Venda 7: Antidepressivo (Zoloft) para cliente 2
INSERT INTO venda (data_hora, valor_total, forma_pagamento, id_cliente, id_atendente) VALUES
(CURRENT_TIMESTAMP - interval '1 day', 85.90, 'CARTAO_CREDITO', 2, 4);

INSERT INTO item_venda (quantidade, preco_unitario, id_venda, id_lote) VALUES
(1, 85.90, 7, 2);

INSERT INTO receita_medica (caminho_foto, data_emissao, nome_medico, crm_medico, uf_crm, id_item_venda) VALUES
('/fotos/receitas/rec_008.jpg', CURRENT_DATE - 1, 'Dr. Felipe Macedo', '665432', 'MG', 10);

-- ============================================================================
-- 5. CARGA MASSIVA DE DADOS COM ALTA SELETIVIDADE (200.000 LINHAS PARA SEÇÃO 8)
-- ============================================================================

INSERT INTO venda (data_hora, valor_total, forma_pagamento, id_cliente, id_atendente)
SELECT
    CURRENT_TIMESTAMP - (random() * interval '365 days'),
    0.00,
    CASE (g % 4)
        WHEN 0 THEN 'PIX'
        WHEN 1 THEN 'CARTAO_CREDITO'
        WHEN 2 THEN 'CARTAO_DEBITO'
        ELSE 'DINHEIRO'
    END,
    CASE (g % 4)
        WHEN 0 THEN 1
        WHEN 1 THEN 2
        WHEN 2 THEN 4
        ELSE 6
    END,
    CASE WHEN (g % 2 = 0) THEN 4 ELSE 5 END
FROM generate_series(1, 200000) AS g;

-- Variação determinística de 99 lotes válidos (1..5 e 7..100), 20 quantidades (1..20) e 31 variações de preço
INSERT INTO item_venda (quantidade, preco_unitario, id_venda, id_lote)
SELECT
    1 + (v.id_venda % 20) AS quantidade,
    ROUND((m.preco_venda * (0.85 + ((v.id_venda % 31) * 0.01)))::numeric, 2) AS preco_unitario,
    v.id_venda,
    l.id_lote
FROM venda v
INNER JOIN lote l
   ON l.id_lote = CASE
       WHEN ((v.id_venda % 99) + 1) = 6 THEN 1
       ELSE ((v.id_venda % 99) + 1)
   END
INNER JOIN medicamento m
   ON m.id_medicamento = l.id_medicamento
WHERE v.id_venda > 7;

-- Atualização consistente do valor_total de cada venda gerada
UPDATE venda v
   SET valor_total = sub.total
  FROM (
      SELECT id_venda, SUM(quantidade * preco_unitario) AS total
        FROM item_venda
       WHERE id_venda > 7
       GROUP BY id_venda
  ) AS sub
 WHERE v.id_venda = sub.id_venda;

-- Atualização dinâmica e consistente do saldo atual de cada lote após vendas e ajustes
UPDATE lote l
   SET quantidade_atual = l.quantidade_comprada
                        - COALESCE((SELECT SUM(iv.quantidade) FROM item_venda iv WHERE iv.id_lote = l.id_lote), 0)
                        + COALESCE((SELECT SUM(ae.quantidade_ajustada) FROM ajuste_estoque ae WHERE ae.id_lote = l.id_lote), 0);


-- ============================================================================
-- 6. ATUALIZAÇÃO DAS ESTATÍSTICAS DO OTIMIZADOR (REQUISITO OBRIGATÓRIO)
-- ============================================================================
ANALYZE;










