-- jogo — AFTER UPDATE 	Identificar o encerramento de um jogo e processar apostas vencedoras.

CREATE OR REPLACE FUNCTION processar_apostas_vencedoras()
RETURNS TRIGGER AS $$
DECLARE
    rec_aposta RECORD;
    valor_premio numeric;
BEGIN
    -- Dispara somente na transição de placar aberto (NULL) para placar definido
    IF OLD.gols_da_casa IS NULL AND OLD.gols_do_visitante IS NULL
       AND NEW.gols_da_casa IS NOT NULL AND NEW.gols_do_visitante IS NOT NULL THEN

        FOR rec_aposta IN
            SELECT id, usuario_id, valor, odd
            FROM aposta
            WHERE jogo_id = NEW.id
              AND gols_da_casa = NEW.gols_da_casa
              AND gols_do_visitante = NEW.gols_do_visitante
        LOOP
            valor_premio := rec_aposta.valor::numeric + (rec_aposta.valor::numeric * rec_aposta.odd::numeric);

            UPDATE usuario
            SET saldo = (saldo::numeric + valor_premio)::money
            WHERE id = rec_aposta.usuario_id;

            RAISE NOTICE 'Aposta % vencedora! Usuário % recebeu %.',
                rec_aposta.id, rec_aposta.usuario_id, valor_premio::money;
        END LOOP;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_processar_apostas_vencedoras
AFTER UPDATE OF gols_da_casa, gols_do_visitante ON jogo
FOR EACH ROW
EXECUTE FUNCTION processar_apostas_vencedoras();