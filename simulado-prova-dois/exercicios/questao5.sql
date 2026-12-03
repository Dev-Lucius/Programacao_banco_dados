-- Justificativa: Ao alterar atributos da própria linha (NEW.aprovado), o momento obrigatório é BEFORE, evitando recursão infinita de UPDATE.
CREATE OR REPLACE FUNCTION fn_calcular_aprovacao()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.nota IS NOT NULL AND NEW.frequencia IS NOT NULL
       AND NEW.nota >= 6.00 AND NEW.frequencia >= 75 THEN
        NEW.aprovado := TRUE;
    ELSE
        NEW.aprovado := FALSE;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_calcular_aprovacao
BEFORE INSERT OR UPDATE OF nota, frequencia ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_calcular_aprovacao();