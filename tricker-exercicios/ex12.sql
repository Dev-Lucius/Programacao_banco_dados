-- usuario — BEFORE UPDATE 	Impedir que o saldo fique negativo.
CREATE OR REPLACE FUNCTION fn_impedir_saldo_negativo()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.saldo:: NUMERIC < 0 OR NEW.saldo IS NULL THEN
        RAISE EXCEPTION 'Saldo não deve assumir valores negativos';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_impedir_saldo_negativo
BEFORE UPDATE OF saldo
ON usuario
FOR EACH ROW
EXECUTE FUNCTION fn_impedir_saldo_negativo();

-- Testes
DO $$
BEGIN
    UPDATE usuario SET saldo = (-10)::money WHERE id = 1;
    RAISE WARNING '[FALHA NO TESTE 12] Permitiu saldo negativo!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[OK - Trigger 12] Bloqueado corretamente: %', SQLERRM;
END $$;

