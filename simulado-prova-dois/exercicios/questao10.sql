-- Justificativa: Executa em AFTER UPDATE na tabela aluno somente quando há transição efetiva de TRUE para FALSE.

CREATE OR REPLACE FUNCTION fn_limpar_matriculas_em_aberto()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.ativo IS TRUE AND NEW.ativo IS FALSE THEN
        DELETE FROM matricula
        WHERE aluno_id = NEW.id
          AND nota IS NULL
          AND frequencia IS NULL;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_limpar_matriculas_em_aberto
AFTER UPDATE OF ativo ON aluno
FOR EACH ROW
EXECUTE FUNCTION fn_limpar_matriculas_em_aberto();