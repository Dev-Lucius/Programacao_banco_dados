-- jogo — BEFORE UPDATE 	Impedir a alteração do resultado de um jogo já encerrado.
CREATE OR REPLACE FUNCTION fn_impedir_alterar_jogo_encerrado()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.gols_da_casa IS NOT NULL AND OLD.gols_do_visitante IS NOT NULL THEN
        IF NEW.gols_da_casa IS DISTINCT FROM OLD.gols_da_casa
            OR NEW.gols_do_visitante IS DISTINCT FROM OLD.gols_do_visitante THEN
                RAISE EXCEPTION 'Não pode Realizar Alterações em jogo Encerrados';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_impedir_alterar_jogo_encerrado
BEFORE UPDATE OF gols_da_casa, gols_do_visitante
ON jogo
FOR EACH ROW
EXECUTE FUNCTION fn_descontar_saldo_usuario();

-- Testes
DO $$
BEGIN
    INSERT INTO jogo (data_hora, equipe_casa_id, equipe_visitante_id)
    VALUES (CURRENT_TIMESTAMP - INTERVAL '1 hour', 3, 4);
    RAISE WARNING '[FALHA NO TESTE 15] Permitiu criar jogo no passado!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[OK - Trigger 15] Bloqueado corretamente: %', SQLERRM;
END $$;