-- campeonato — BEFORE INSERT OR UPDATE 	Validar o ano e impedir valores anteriores a 1900.
CREATE OR REPLACE FUNCTION validar_ano_campeonato()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.ano IS NULL OR NEW.ano < 1900 THEN
        RAISE EXCEPTION 'O ano do campeonato não pode ser anterior a 1900.';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validar_ano_campeonato
BEFORE INSERT OR UPDATE OF ano ON campeonato
FOR EACH ROW
EXECUTE FUNCTION validar_ano_campeonato();

-- Testes
DO $$
BEGIN
    INSERT INTO campeonato (nome, ano) VALUES ('Copa Antiga', 1899);
    RAISE WARNING '[FALHA NO TESTE 14] Permitiu campeonato anterior a 1900!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[OK - Trigger 14] Bloqueado corretamente: %', SQLERRM;
END $$;

INSERT INTO campeonato (nome, ano) VALUES ('Gauchão', 2026);
SELECT * FROM campeonato;