-- usuario — AFTER UPDATE 	Registrar alterações de saldo para auditoria.

-- Criando a Tabela
CREATE TABLE IF NOT EXISTS auditoria_saldo (
    id serial primary key,
    usuario_id integer not null,
    saldo_anterior money not null,
    saldo_novo money not null,
    data_alteracao timestamp default current_timestamp
);

CREATE OR REPLACE FUNCTION registrar_auditoria_saldo()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.saldo IS DISTINCT FROM OLD.saldo THEN
        INSERT INTO auditoria_saldo (usuario_id, saldo_anterior, saldo_novo)
        VALUES (NEW.id, OLD.saldo, NEW.saldo);
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_auditoria_saldo
AFTER UPDATE OF saldo ON usuario
FOR EACH ROW
EXECUTE FUNCTION registrar_auditoria_saldo();