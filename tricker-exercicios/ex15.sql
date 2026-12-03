-- jogo — BEFORE INSERT OR UPDATE 	Impedir datas de jogos anteriores à data atual, se essa for a regra adotada.


-- Criando a Tabela
CREATE OR REPLACE FUNCTION validar_data_jogo()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' OR (NEW.data_hora IS DISTINCT FROM OLD.data_hora) THEN
        IF NEW.data_hora < CURRENT_TIMESTAMP THEN
            RAISE EXCEPTION 'A data e hora do jogo não podem ser anteriores ao momento atual.';
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validar_data_jogo
BEFORE INSERT OR UPDATE OF data_hora ON jogo
FOR EACH ROW
EXECUTE FUNCTION validar_data_jogo();

-- Testes
