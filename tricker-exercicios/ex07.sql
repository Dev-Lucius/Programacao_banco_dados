-- aposta — AFTER DELETE 	Devolver o valor da aposta ao usuário quando ela for cancelada.
CREATE OR REPLACE FUNCTION fn_devolver_saldo()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN 
    UPDATE usuario
    SET saldo = (saldo::NUMERIC + OLD.valor::NUMERIC)::MONEY
    WHERE id = OLD.usuario_id;

    RETURN OLD;
END;
$$;

CREATE TRIGGER trg_devoler_saldo
AFTER DELETE ON aposta
FOR EACH ROW
EXECUTE FUNCTION fn_devolver_saldo();

-- Testes
INSERT INTO aposta (usuario_id, valor, jogo_id, gols_da_casa, gols_do_visitante, odd)
VALUES (2, 100::money, 2, 0, 0, 0.3);

DELETE FROM aposta WHERE usuario_id = 2 AND jogo_id = 2;

SELECT id, nome, saldo FROM usuario WHERE id = 2; -- Deve retornar R$ 900,00