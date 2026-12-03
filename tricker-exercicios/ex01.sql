-- A seguir, três exemplos completos, incluindo as funções que executam as triggers.

-- ### Trigger 1 — Impedir apostas com valor inválido

-- ```
-- CREATE OR REPLACE FUNCTION validar_valor_aposta()
-- RETURNS TRIGGER AS $$
-- BEGIN
--     IF NEW.valor IS NULL OR NEW.valor <= 0::money THEN
--         RAISE EXCEPTION
--             'O valor da aposta deve ser maior que zero.';
--     END IF;

--     RETURN NEW;
-- END;
-- $$ LANGUAGE plpgsql;

-- CREATE TRIGGER trg_validar_valor_aposta
-- BEFORE INSERT OR UPDATE OF valor ON aposta
-- FOR EACH ROW
-- EXECUTE FUNCTION validar_valor_aposta();
-- ```

CREATE OR REPLACE FUNCTION validar_saldo_aposta()
RETURNS TRIGGER AS $$
DECLARE
    var_saldo money;
BEGIN
    SELECT saldo INTO var_saldo
    FROM usuario
    WHERE id = NEW.usuario_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Usuário inexistente.';
    END IF;

    IF NEW.valor::numeric > var_saldo::numeric THEN
        RAISE EXCEPTION 'Saldo insuficiente para realizar a aposta.';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validar_saldo_aposta
BEFORE INSERT ON aposta
FOR EACH ROW
EXECUTE FUNCTION validar_saldo_aposta();
