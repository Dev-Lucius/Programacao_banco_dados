-- Justificativa: Validações de domínio são executadas em BEFORE INSERT OR UPDATE para abortar a transação antes da persistência.

CREATE OR REPLACE FUNCTION fn_validar_nota_frequencia()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.nota IS NOT NULL AND (NEW.nota < 0.00 OR NEW.nota > 10.00) THEN
        RAISE EXCEPTION 'Nota inválida (%). O valor deve estar entre 0.00 e 10.00.', NEW.nota;
    END IF;

    IF NEW.frequencia IS NOT NULL AND (NEW.frequencia < 0 OR NEW.frequencia > 100) THEN
        RAISE EXCEPTION 'Frequência inválida (%). O valor deve estar entre 0 e 100.', NEW.frequencia;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validar_nota_frequencia
BEFORE INSERT OR UPDATE OF nota, frequencia ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_validar_nota_frequencia();