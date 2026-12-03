-- Justificativa: Logs de auditoria devem ocorrer em AFTER para garantir que apenas operações efetivamente concluídas sejam gravadas no histórico.

CREATE OR REPLACE FUNCTION fn_auditar_matricula()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        INSERT INTO log_matricula (matricula_id, operacao)
        VALUES (OLD.id, TG_OP);
        RETURN OLD;
    ELSE
        INSERT INTO log_matricula (matricula_id, operacao)
        VALUES (NEW.id, TG_OP);
        RETURN NEW;
    END IF;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_auditar_matricula
AFTER INSERT OR UPDATE OR DELETE ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_auditar_matricula();