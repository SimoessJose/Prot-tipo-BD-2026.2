-- ============================================================================
-- PROJETO: Sistema de Gestão de Farmácia
-- ARQUIVO: sql/01_esquema.sql
-- ============================================================================

-- O instalador usa um banco próprio e preserva o schema public.

-- ============================================================================
-- 1. HIERARQUIA DE PESSOAS E FUNCIONÁRIOS
-- ============================================================================

CREATE TABLE pessoa (
    id_pessoa     SERIAL PRIMARY KEY,
    nome_completo VARCHAR(150) NOT NULL,
    cpf           CHAR(11)     NOT NULL,
    email         VARCHAR(120) NOT NULL,
    telefone      VARCHAR(20)  NOT NULL,
    endereco      VARCHAR(255) NOT NULL,

    CONSTRAINT uq_pessoa_cpf   UNIQUE (cpf),
    CONSTRAINT uq_pessoa_email UNIQUE (email),
    CONSTRAINT chk_pessoa_cpf_formato CHECK (cpf ~ '^[0-9]{11}$')
);

CREATE TABLE cliente (
    id_pessoa     INT  PRIMARY KEY,
    data_cadastro DATE NOT NULL DEFAULT CURRENT_DATE,

    CONSTRAINT fk_cliente_pessoa FOREIGN KEY (id_pessoa)
        REFERENCES pessoa (id_pessoa)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE funcionario (
    id_pessoa INT          PRIMARY KEY,
    cargo     VARCHAR(20)  NOT NULL,
    senha     VARCHAR(255) NOT NULL,

    CONSTRAINT uq_funcionario_pessoa_cargo UNIQUE (id_pessoa, cargo),
    CONSTRAINT fk_funcionario_pessoa FOREIGN KEY (id_pessoa)
        REFERENCES pessoa (id_pessoa)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT chk_funcionario_cargo CHECK (cargo IN ('GERENTE', 'ATENDENTE'))
);

CREATE TABLE gerente (
    id_pessoa       INT           PRIMARY KEY,
    cargo           VARCHAR(20)   NOT NULL DEFAULT 'GERENTE',
    limite_desconto NUMERIC(5, 2) NOT NULL DEFAULT 15.00,

    CONSTRAINT chk_gerente_cargo CHECK (cargo = 'GERENTE'),
    CONSTRAINT fk_gerente_funcionario FOREIGN KEY (id_pessoa, cargo)
        REFERENCES funcionario (id_pessoa, cargo)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT chk_gerente_limite CHECK (limite_desconto >= 0 AND limite_desconto <= 100)
);

CREATE TABLE atendente (
    id_pessoa    INT         PRIMARY KEY,
    cargo        VARCHAR(20) NOT NULL DEFAULT 'ATENDENTE',
    numero_caixa INT         NOT NULL,

    CONSTRAINT chk_atendente_cargo CHECK (cargo = 'ATENDENTE'),
    CONSTRAINT fk_atendente_funcionario FOREIGN KEY (id_pessoa, cargo)
        REFERENCES funcionario (id_pessoa, cargo)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT chk_atendente_caixa CHECK (numero_caixa > 0)
);

-- ============================================================================
-- 2. CATÁLOGO DE MEDICAMENTOS, FABRICANTES E FORNECEDORES
-- ============================================================================

CREATE TABLE fabricante (
    id_fabricante SERIAL PRIMARY KEY,
    razao_social  VARCHAR(150) NOT NULL,
    cnpj          CHAR(14)     NOT NULL,
    telefone      VARCHAR(20)  NOT NULL,
    email         VARCHAR(120) NOT NULL,

    CONSTRAINT uq_fabricante_cnpj UNIQUE (cnpj),
    CONSTRAINT chk_fabricante_cnpj_formato CHECK (cnpj ~ '^[0-9]{14}$')
);

CREATE TABLE fornecedor (
    id_fornecedor SERIAL PRIMARY KEY,
    razao_social  VARCHAR(150) NOT NULL,
    cnpj          CHAR(14)     NOT NULL,
    telefone      VARCHAR(20)  NOT NULL,
    email         VARCHAR(120) NOT NULL,
    endereco      VARCHAR(255) NOT NULL,

    CONSTRAINT uq_fornecedor_cnpj UNIQUE (cnpj),
    CONSTRAINT chk_fornecedor_cnpj_formato CHECK (cnpj ~ '^[0-9]{14}$')
);

CREATE TABLE principio_ativo (
    id_principio_ativo SERIAL PRIMARY KEY,
    nome_substancia    VARCHAR(120) NOT NULL,
    descricao          TEXT,

    CONSTRAINT uq_principio_nome UNIQUE (nome_substancia)
);

CREATE TABLE categoria_medicamento (
    id_categoria   SERIAL PRIMARY KEY,
    nome_categoria VARCHAR(100) NOT NULL,
    descricao      TEXT,

    CONSTRAINT uq_categoria_nome UNIQUE (nome_categoria)
);

CREATE TABLE medicamento (
    id_medicamento     SERIAL PRIMARY KEY,
    nome_comercial     VARCHAR(150)   NOT NULL,
    dosagem            VARCHAR(50)    NOT NULL,
    forma_farmaceutica VARCHAR(60)    NOT NULL,
    eh_controlado      BOOLEAN        NOT NULL DEFAULT FALSE,
    preco_venda        NUMERIC(10, 2) NOT NULL,
    registro_anvisa    VARCHAR(30)    NOT NULL,
    id_fabricante      INT            NOT NULL,
    id_categoria       INT            NOT NULL,

    CONSTRAINT uq_medicamento_anvisa UNIQUE (registro_anvisa),
    CONSTRAINT chk_medicamento_preco CHECK (preco_venda > 0),

    CONSTRAINT fk_medicamento_fabricante FOREIGN KEY (id_fabricante)
        REFERENCES fabricante (id_fabricante)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_medicamento_categoria FOREIGN KEY (id_categoria)
        REFERENCES categoria_medicamento (id_categoria)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE medicamento_principio_ativo (
    id_medicamento     INT NOT NULL,
    id_principio_ativo INT NOT NULL,

    CONSTRAINT pk_med_principio PRIMARY KEY (id_medicamento, id_principio_ativo),

    CONSTRAINT fk_mpa_medicamento FOREIGN KEY (id_medicamento)
        REFERENCES medicamento (id_medicamento)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_mpa_principio FOREIGN KEY (id_principio_ativo)
        REFERENCES principio_ativo (id_principio_ativo)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

-- ============================================================================
-- 3. CONTROLE DE LOTES E AJUSTES DE ESTOQUE
-- ============================================================================

CREATE TABLE lote (
    id_lote             SERIAL PRIMARY KEY,
    numero_lote         VARCHAR(50)    NOT NULL,
    data_fabricacao     DATE           NOT NULL,
    data_validade       DATE           NOT NULL,
    quantidade_comprada INT            NOT NULL,
    quantidade_atual    INT            NOT NULL,
    preco_custo         NUMERIC(10, 2) NOT NULL,
    id_medicamento      INT            NOT NULL,
    id_fornecedor       INT            NOT NULL,

    CONSTRAINT uq_lote_numero_med UNIQUE (numero_lote, id_medicamento),
    CONSTRAINT chk_lote_validade CHECK (data_validade > data_fabricacao),
    CONSTRAINT chk_lote_qtd_comprada CHECK (quantidade_comprada > 0),
    CONSTRAINT chk_lote_qtd_atual CHECK (quantidade_atual >= 0 AND quantidade_atual <= quantidade_comprada),
    CONSTRAINT chk_lote_preco_custo CHECK (preco_custo > 0),

    CONSTRAINT fk_lote_medicamento FOREIGN KEY (id_medicamento)
        REFERENCES medicamento (id_medicamento)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_lote_fornecedor FOREIGN KEY (id_fornecedor)
        REFERENCES fornecedor (id_fornecedor)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE ajuste_estoque (
    id_ajuste           SERIAL PRIMARY KEY,
    data_hora           TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    quantidade_ajustada INT         NOT NULL,
    tipo_ajuste         VARCHAR(30) NOT NULL,
    motivo              TEXT        NOT NULL,
    id_lote             INT         NOT NULL,
    id_gerente          INT         NOT NULL,

    CONSTRAINT chk_ajuste_qtd CHECK (quantidade_ajustada <> 0),
    CONSTRAINT chk_ajuste_tipo CHECK (tipo_ajuste IN ('PERDA', 'AVARIA', 'VENCIMENTO', 'CORRECAO_INVENTARIO')),

    CONSTRAINT fk_ajuste_lote FOREIGN KEY (id_lote)
        REFERENCES lote (id_lote)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_ajuste_gerente FOREIGN KEY (id_gerente)
        REFERENCES gerente (id_pessoa)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

-- ============================================================================
-- 4. FLUXO COMERCIAL DE VENDAS E RETENÇÃO DE RECEITAS (ANVISA)
-- ============================================================================

CREATE TABLE venda (
    id_venda        SERIAL PRIMARY KEY,
    data_hora       TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    valor_total     NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    forma_pagamento VARCHAR(30)    NOT NULL,
    id_cliente      INT            NOT NULL,
    id_atendente    INT            NOT NULL,

    CONSTRAINT chk_venda_valor_total CHECK (valor_total >= 0),
    CONSTRAINT chk_venda_forma_pgto CHECK (forma_pagamento IN ('DINHEIRO', 'CARTAO_CREDITO', 'CARTAO_DEBITO', 'PIX')),

    CONSTRAINT fk_venda_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente (id_pessoa)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_venda_atendente FOREIGN KEY (id_atendente)
        REFERENCES atendente (id_pessoa)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE item_venda (
    id_item_venda  SERIAL PRIMARY KEY,
    quantidade     INT            NOT NULL,
    preco_unitario NUMERIC(10, 2) NOT NULL,
    id_venda       INT            NOT NULL,
    id_lote        INT            NOT NULL,

    CONSTRAINT chk_item_quantidade CHECK (quantidade > 0),
    CONSTRAINT chk_item_preco CHECK (preco_unitario > 0),

    CONSTRAINT fk_item_venda FOREIGN KEY (id_venda)
        REFERENCES venda (id_venda)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_item_lote FOREIGN KEY (id_lote)
        REFERENCES lote (id_lote)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE receita_medica (
    id_receita    SERIAL PRIMARY KEY,
    caminho_foto  VARCHAR(255) NOT NULL,
    data_emissao  DATE         NOT NULL,
    nome_medico   VARCHAR(150) NOT NULL,
    crm_medico    VARCHAR(20)  NOT NULL,
    uf_crm        CHAR(2)      NOT NULL,
    id_item_venda INT          NOT NULL,

    CONSTRAINT uq_receita_item_venda UNIQUE (id_item_venda),
    CONSTRAINT chk_receita_uf CHECK (uf_crm ~ '^[A-Z]{2}$'),
    CONSTRAINT chk_receita_data CHECK (data_emissao <= CURRENT_DATE),

    CONSTRAINT fk_receita_item_venda FOREIGN KEY (id_item_venda)
        REFERENCES item_venda (id_item_venda)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);










