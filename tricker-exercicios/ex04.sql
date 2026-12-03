-- aposta — BEFORE INSERT 	Validar se os gols previstos são valores não negativos.
CREATE OR REPLACE FUNCTION validar_gols_aposta()
RETURNS TRIGGER 
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.gols_da_casa IS NULL OR NEW.gols_do_visitante IS NULL
        OR NEW.gols_da_casa < 0 OR NEW.gols_do_visitante < 0 THEN
            RAISE EXCEPTION 'Os gols previstos na aposta devem ser maiores ou iguais a Zero';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_validar_gols_apostas
BEFORE INSERT ON aposta
FOR EACH ROW
EXECUTE FUNCTION validar_gols_aposta();

-- Testes
DO $$
BEGIN
    INSERT INTO aposta (usuario_id, valor, jogo_id, gols_da_casa, gols_do_visitante, odd)
    VALUES (1, 50::money, 2, -1, 2, 0.4);
    RAISE WARNING '[FALHA NO TESTE 4] Permitiu gols negativos na aposta!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[OK - Trigger 4] Bloqueado corretamente: %', SQLERRM;
END $$;

