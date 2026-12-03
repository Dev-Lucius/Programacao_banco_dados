-- aposta — AFTER INSERT 	Registrar um histórico de auditoria das apostas realizadas.

-- Criando A Tabelas
CREATE TABLE IF NOT EXISTS auditoria_aposta (
    id serial primary key,
    aposta_id integer not null,
    usuario_id integer not null,
    jogo_id integer not null,
    valor money not null,
    data_registro timestamp default current_timestamp
);

CREATE OR REPLACE FUNCTION registrar_auditoria_aposta()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO auditoria_aposta (aposta_id, usuario_id, jogo_id, valor)
    VALUES (NEW.id, NEW.usuario_id, NEW.jogo_id, NEW.valor);

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_auditoria_aposta
AFTER INSERT ON aposta
FOR EACH ROW
EXECUTE FUNCTION registrar_auditoria_aposta();