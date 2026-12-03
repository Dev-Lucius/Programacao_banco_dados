-- jogo — BEFORE INSERT OR UPDATE 	Impedir resultados com gols negativos.
CREATE OR REPLACE FUNCTION fn_impedir_resultados_gols_negativos()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.gols_da_casa < 0 OR NEW.gols_do_visitante < 0  THEN
            RAISE EXCEPTION 'Os gols não podem ser negativos';
    END IF;
END;
$$;

CREATE TRIGGER trg_impedir_resultados_gols_negativos
BEFORE INSERT OR UPDATE OF gols_da_casa, gols_do_visitante
ON jogo
FOR EACH ROW
EXECUTE FUNCTION fn_impedir_resultados_gols_negativos();

-- Testes
DO $$
BEGIN
    UPDATE jogo SET gols_da_casa = -2, gols_do_visitante = 1 WHERE id = 2;
    RAISE WARNING '[FALHA NO TESTE 10] Permitiu gols negativos no jogo!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[OK - Trigger 10] Bloqueado corretamente: %', SQLERRM;
END $$;