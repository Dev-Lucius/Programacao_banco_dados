-- Justificativa: Protege registros consolidados contra exclusão acidental.

CREATE OR REPLACE FUNCTION fn_proteger_matricula_aprovada()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.aprovado IS TRUE THEN
        RAISE EXCEPTION 'Não é permitido excluir a matrícula ID % pois o aluno já consta como aprovado.', OLD.id;
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_proteger_matricula_aprovada
BEFORE DELETE ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_proteger_matricula_aprovada();