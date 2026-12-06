-- ============================================================================
-- PROJETO: Sistema de Gestão de Farmácia
-- ARQUIVO: sql/06_triggers.sql
-- ============================================================================

-- ============================================================================
-- GATILHO 01: Bloqueio de venda de lote vencido e baixa automática de estoque
-- Regras implementadas:
--   * RN03: Não é permitida a inclusão em itens de venda de medicamentos de
--           lotes com data de validade vencida em relação à data atual.
--   * RN05: Ao confirmar a inclusão de um item na venda, a quantidade vendida
--           deve ser automaticamente deduzida de lote.quantidade_atual.
-- Por que não cabe como restrição declarativa?
--   * Restrições CHECK não permitem subconsultas em outras tabelas (lote) e
--     são avaliadas apenas na escrita da própria linha de item_venda, além de
--     não executarem efeitos colaterais de atualização de saldo (UPDATE) em
--     tabela distinta.
-- ============================================================================
CREATE OR REPLACE FUNCTION fn_validar_e_baixar_estoque_item()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_validade DATE;
    v_numero_lote VARCHAR(50);
BEGIN
    SELECT data_validade, numero_lote
      INTO v_validade, v_numero_lote
      FROM lote
     WHERE id_lote = NEW.id_lote
       FOR UPDATE;

    IF v_validade <= CURRENT_DATE THEN
        RAISE EXCEPTION 'RN03 violada: o lote % (id_lote = %) encontra-se vencido (validade: %) e não pode ser comercializado.',
            v_numero_lote, NEW.id_lote, v_validade;
    END IF;

    -- Dedução automática do estoque (dispara chk_lote_qtd_atual se saldo ficar negativo - RN06)
    UPDATE lote
       SET quantidade_atual = quantidade_atual - NEW.quantidade
     WHERE id_lote = NEW.id_lote;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_item_venda_validar_estoque
BEFORE INSERT ON item_venda
FOR EACH ROW
EXECUTE FUNCTION fn_validar_e_baixar_estoque_item();

-- ============================================================================
-- GATILHO 02: Recálculo automático do valor total da venda
-- Regra implementada:
--   * RN08: O valor total da venda (venda.valor_total) deve ser atualizado
--           automaticamente pelo somatório exato do produto da quantidade
--           pelo preço unitário dos itens cadastrados.
-- Por que não cabe como restrição declarativa?
--   * Restrições CHECK no PostgreSQL avaliam apenas colunas da própria linha
--     inserida/alterada e não suportam agregações (SUM) sobre tabelas filhas
--     nem atualização automática derivada entre tabelas.
-- ============================================================================
CREATE OR REPLACE FUNCTION fn_atualizar_valor_total_venda()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_id_venda INT;
BEGIN
    v_id_venda := COALESCE(NEW.id_venda, OLD.id_venda);

    UPDATE venda
       SET valor_total = COALESCE((
           SELECT SUM(quantidade * preco_unitario)
             FROM item_venda
            WHERE id_venda = v_id_venda
       ), 0.00)
     WHERE id_venda = v_id_venda;

    RETURN COALESCE(NEW, OLD);
END;
$$;

CREATE TRIGGER trg_item_venda_atualizar_total
AFTER INSERT OR UPDATE OR DELETE ON item_venda
FOR EACH ROW
EXECUTE FUNCTION fn_atualizar_valor_total_venda();

-- ============================================================================
-- GATILHO 03: Exigência de receita médica para medicamentos controlados e
--             consistência do vínculo da receita
-- Regra implementada:
--   * RN04: A venda de qualquer medicamento marcado como controlado
--           (eh_controlado = TRUE) exige obrigatoriamente o registro da
--           receita médica vinculada ao item vendido.
-- Por que não cabe como restrição declarativa?
--   * A obrigatoriedade depende de um predicado condicional em outra tabela
--     (medicamento.eh_controlado = TRUE alcançado via item_venda -> lote ->
--     medicamento), o que exige consulta cruzada e validação deferida ao fim
--     da transação (CONSTRAINT TRIGGER ... INITIALLY DEFERRED), permitindo
--     inserir primeiro o item_venda e logo em seguida a receita_medica na
--     mesma transação antes do COMMIT.
-- ============================================================================
CREATE OR REPLACE FUNCTION fn_exigir_receita_controlado()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_eh_controlado BOOLEAN;
    v_nome_med VARCHAR(150);
    v_tem_receita BOOLEAN;
BEGIN
    SELECT m.eh_controlado, m.nome_comercial
      INTO v_eh_controlado, v_nome_med
      FROM lote l
     INNER JOIN medicamento m
        ON l.id_medicamento = m.id_medicamento
     WHERE l.id_lote = NEW.id_lote;

    IF v_eh_controlado THEN
        SELECT EXISTS (
            SELECT 1
              FROM receita_medica rm
             WHERE rm.id_item_venda = NEW.id_item_venda
        ) INTO v_tem_receita;

        IF NOT v_tem_receita THEN
            RAISE EXCEPTION 'RN04 violada: o medicamento controlado "%" (id_item_venda = %) exige o cadastro de receita médica antes da confirmação da transação.',
                v_nome_med, NEW.id_item_venda;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

CREATE CONSTRAINT TRIGGER trg_item_venda_exigir_receita
AFTER INSERT ON item_venda
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION fn_exigir_receita_controlado();

-- ============================================================================
-- GATILHO 04: Imutabilidade do registro de receita médica retida (ANVISA)
-- Regra implementada:
--   * RN10: Uma receita médica armazenada não pode ter sua imagem ou dados
--           alterados ou excluídos após o registro (retenção regulatória).
-- Por que não cabe como restrição declarativa?
--   * Restrições declarativas (PRIMARY KEY, FOREIGN KEY, CHECK, UNIQUE) não
--     impedem seletivamente operações DML de UPDATE ou DELETE sobre uma tabela
--     já populada com base em política de auditoria/retenção fiscal.
-- ============================================================================
CREATE OR REPLACE FUNCTION fn_bloquear_alteracao_receita()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    RAISE EXCEPTION 'RN10 violada: registros de receita_medica (id_receita = %) são imutáveis para conformidade regulatória com a ANVISA e não podem ser alterados ou excluídos.',
        OLD.id_receita;
END;
$$;

CREATE TRIGGER trg_receita_medica_imutavel
BEFORE UPDATE OR DELETE ON receita_medica
FOR EACH ROW
EXECUTE FUNCTION fn_bloquear_alteracao_receita();

-- ============================================================================
-- GATILHO 05: Totalidade da especialização de funcionário
-- Regra implementada:
--   * RN11: Todo funcionário cadastrado na tabela funcionario deve possuir
--           obrigatoriamente um registro correspondente em sua subclasse
--           específica (gerente ou atendente) conforme o atributo cargo.
-- Por que não cabe como restrição declarativa?
--   * A disjunção é garantida por chave estrangeira composta (id_pessoa, cargo)
--     das subclasses para funcionario, mas a totalidade exige verificar no
--     sentido inverso (funcionario -> gerente/atendente) ao final da transação
--     (CONSTRAINT TRIGGER ... INITIALLY DEFERRED), pois a linha pai precisa
--     existir antes da inserção na tabela filha.
-- ============================================================================
CREATE OR REPLACE FUNCTION fn_exigir_subclasse_funcionario()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.cargo = 'GERENTE'
       AND NOT EXISTS (SELECT 1 FROM gerente WHERE id_pessoa = NEW.id_pessoa) THEN
        RAISE EXCEPTION 'RN11 violada: o funcionário % com cargo GERENTE não possui registro em gerente.', NEW.id_pessoa;
    ELSIF NEW.cargo = 'ATENDENTE'
       AND NOT EXISTS (SELECT 1 FROM atendente WHERE id_pessoa = NEW.id_pessoa) THEN
        RAISE EXCEPTION 'RN11 violada: o funcionário % com cargo ATENDENTE não possui registro em atendente.', NEW.id_pessoa;
    END IF;
    RETURN NULL;
END;
$$;

CREATE CONSTRAINT TRIGGER trg_funcionario_exigir_subclasse
AFTER INSERT ON funcionario
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION fn_exigir_subclasse_funcionario();
