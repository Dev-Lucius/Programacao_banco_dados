-- Justificativa: Consulta a tabela aluno utilizando NEW.aluno_id antes de efetivar a matrícula.

CREATE OR REPLACE FUNCTION fn_validar_aluno_ativo()
RETURNS TRIGGER AS $$
DECLARE
    v_ativo BOOLEAN;
BEGIN
    SELECT ativo INTO v_ativo
    FROM aluno
    WHERE id = NEW.aluno_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Aluno com ID % não encontrado.', NEW.aluno_id;
    END IF;

    IF v_ativo IS NOT TRUE THEN
        RAISE EXCEPTION 'Operação bloqueada: o aluno (ID %) está inativo no sistema.', NEW.aluno_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validar_aluno_ativo
BEFORE INSERT ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_validar_aluno_ativo();