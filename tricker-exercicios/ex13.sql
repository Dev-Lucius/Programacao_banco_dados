-- usuario — BEFORE INSERT OR UPDATE 	Converter o e-mail para letras minúsculas.
CREATE OR REPLACE FUNCTION fn_normalizar_email_usuario()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.email IS NOT NULL THEN
        NEW.email := LOWER(TRIM(NEW.email));
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_normalizar_email_usuario
BEFORE INSERT OR UPDATE OF email
ON usuario
FOR EACH ROW
EXECUTE FUNCTION fn_normalizar_email_usuario();

-- Testes
INSERT INTO usuario (nome, email, senha, saldo)
VALUES ('MARIA', '  Maria.Silva@IFRS.EDU.BR  ', md5('123'), 500);