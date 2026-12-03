CREATE OR REPLACE FUNCTION validar_data_aposta()
RETURNS TRIGGER AS $$
DECLARE
    var_data_hora timestamp;
BEGIN
    SELECT data_hora
    INTO var_data_hora
    FROM jogo
    WHERE id = NEW.jogo_id;

    IF var_data_hora IS NULL THEN
        RAISE EXCEPTION 'Jogo inexistente.';
    END IF;

    IF var_data_hora <= CURRENT_TIMESTAMP THEN
        RAISE EXCEPTION
            'Não é permitido apostar em jogos já iniciados.';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validar_data_aposta
BEFORE INSERT OR UPDATE OF jogo_id ON aposta
FOR EACH ROW
EXECUTE FUNCTION validar_data_aposta();

-- Testes
DO $$
BEGIN
    INSERT INTO aposta (usuario_id, valor, jogo_id, gols_da_casa, gols_do_visitante, odd)
    VALUES (1, 5000::money, 2, 2, 1, 0.5);
    RAISE WARNING '[FALHA NO TESTE 2] Permitiu aposta acima do saldo!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[OK - Trigger 2] Bloqueado corretamente: %', SQLERRM;
END $$;