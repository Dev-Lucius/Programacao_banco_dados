CREATE OR REPLACE FUNCTION validar_equipes_jogo()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.equipe_casa_id = NEW.equipe_visitante_id THEN
        RAISE EXCEPTION
            'A equipe da casa deve ser diferente da visitante.';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validar_equipes_jogo
BEFORE INSERT OR UPDATE OF equipe_casa_id, equipe_visitante_id
ON jogo
FOR EACH ROW
EXECUTE FUNCTION validar_equipes_jogo();

-- Testes
DO $$
BEGIN
    INSERT INTO aposta (usuario_id, valor, jogo_id, gols_da_casa, gols_do_visitante, odd)
    VALUES (1, 50::money, 1, 1, 1, 0.4);
    RAISE WARNING '[FALHA NO TESTE 3] Permitiu aposta em jogo já iniciado!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[OK - Trigger 3] Bloqueado corretamente: %', SQLERRM;
END $$;