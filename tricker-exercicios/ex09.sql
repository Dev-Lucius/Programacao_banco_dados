-- jogo — BEFORE INSERT OR UPDATE 	Impedir que uma equipe enfrente a si mesma.
CREATE OR REPLACE FUNCTION fn_impedir_time_se_autoenfrentar()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.equipe_casa_id = NEW.equipe_visitante_id THEN
            RAISE EXCEPTION 'O mesmo time não pode enfrentar a si mesmo';
    END IF;

    RETURN NEW; 
END;
$$;

CREATE OR REPLACE TRIGGER trg_impedir_time_se_autoenfrentar
BEFORE INSERT OR UPDATE OF equipe_casa_id, equipe_visitante_id 
ON jogo
FOR EACH ROW
EXECUTE FUNCTION fn_impedir_time_se_autoenfrentar();

-- Testes
DO $$
BEGIN
    INSERT INTO jogo (data_hora, equipe_casa_id, equipe_visitante_id)
    VALUES (CURRENT_TIMESTAMP + INTERVAL '1 day', 4, 4);
    RAISE WARNING '[FALHA NO TESTE 9] Permitiu jogo da equipe contra si mesma!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[OK - Trigger 9] Bloqueado corretamente: %', SQLERRM;
END $$;