-- Justificativa: Compara NEW e OLD com IS DISTINCT FROM para tratar com segurança qualquer alteração estrutural na matrícula.

CREATE OR REPLACE FUNCTION fn_bloquear_alteracao_vinculo()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.aluno_id IS DISTINCT FROM OLD.aluno_id
       OR NEW.disciplina_id IS DISTINCT FROM OLD.disciplina_id THEN
        RAISE EXCEPTION 'Não é permitido alterar o aluno ou a disciplina de uma matrícula existente.';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_bloquear_alteracao_vinculo
BEFORE UPDATE ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_bloquear_alteracao_vinculo();