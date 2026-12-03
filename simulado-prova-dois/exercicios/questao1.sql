-- Justificativa: Utiliza-se BEFORE INSERT OR UPDATE para modificar a linha NEW antes da gravação física no disco.

CREATE OR REPLACE FUNCTION fn_normalizar_nome_aluno()
RETURNS TRIGGER AS $$
BEGIN
    NEW.nome := UPPER(TRIM(NEW.nome));
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_normalizar_nome_aluno
BEFORE INSERT OR UPDATE OF nome ON aluno
FOR EACH ROW
EXECUTE FUNCTION fn_normalizar_nome_aluno();