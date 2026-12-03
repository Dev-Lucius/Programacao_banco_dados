-- Justificativa: O filtro id <> COALESCE(NEW.id, -1) garante que, durante um UPDATE, o próprio registro sendo editado não gere falso positivo de duplicidade.

CREATE OR REPLACE FUNCTION fn_impedir_matricula_duplicada()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM matricula
        WHERE aluno_id = NEW.aluno_id
          AND disciplina_id = NEW.disciplina_id
          AND id <> COALESCE(NEW.id, -1)
    ) THEN
        RAISE EXCEPTION 'O aluno (ID %) já está matriculado na disciplina (ID %).',
            NEW.aluno_id, NEW.disciplina_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_impedir_matricula_duplicada
BEFORE INSERT OR UPDATE OF aluno_id, disciplina_id ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_impedir_matricula_duplicada();