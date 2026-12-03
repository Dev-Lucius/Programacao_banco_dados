-- aposta — BEFORE UPDATE 	Impedir alterações indevidas em apostas já registradas.
CREATE OR REPLACE FUNCTION fn_impedir_edicao_aposta()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.usuario_id IS DISTINCT FROM OLD.usuario_id
       OR NEW.valor IS DISTINCT FROM OLD.valor
       OR NEW.jogo_id IS DISTINCT FROM OLD.jogo_id
       OR NEW.gols_da_casa IS DISTINCT FROM OLD.gols_da_casa
       OR NEW.gols_do_visitante IS DISTINCT FROM OLD.gols_do_visitante
       OR NEW.odd IS DISTINCT FROM OLD.odd THEN
        RAISE EXCEPTION 'Não é permitido alterar os dados de uma aposta já registrada.';
    END IF;

    RETURN NEW;
END;    
$$;

CREATE TRIGGER trg_impedir_edicao_aposta
BEFORE UPDATE ON aposta
FOR EACH ROW
EXECUTE FUNCTION fn_impedir_edicao_aposta();

-- Testes
DO $$
BEGIN
    UPDATE aposta SET gols_da_casa = 5 WHERE usuario_id = 1 AND jogo_id = 2;
    RAISE WARNING '[FALHA NO TESTE 8] Permitiu alterar aposta registrada!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[OK - Trigger 8] Bloqueado corretamente: %', SQLERRM;
END $$;