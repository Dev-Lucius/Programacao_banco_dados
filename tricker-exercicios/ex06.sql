-- aposta — AFTER INSERT 	
-- Descontar automaticamente o valor da aposta do saldo do usuário.
CREATE OR REPLACE FUNCTION fn_descontar_saldo_usuario()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE usuario
    SET saldo = (saldo::NUMERIC - NEW.valor::NUMERIC)::MONEY
    WHERE id = NEW.usuario_id;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_descontar_saldo_apostas
AFTER INSERT ON aposta
FOR EACH ROW
EXECUTE FUNCTION fn_descontar_saldo_usuario();


-- Testes
INSERT INTO aposta (usuario_id, valor, jogo_id, gols_da_casa, gols_do_visitante, odd)
VALUES (1, 200::money, 2, 2, 1, 0.5);

-- Verificação visual (Triggers 6, 16 e 17):
SELECT id, nome, saldo FROM usuario WHERE id = 1;
SELECT * FROM auditoria_aposta;
SELECT * FROM auditoria_saldo WHERE usuario_id = 1;