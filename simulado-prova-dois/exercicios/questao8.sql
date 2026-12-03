-- Justificativa: Intercepta o DELETE antes da verificação padrão de chave estrangeira, fornecendo uma regra de negócio clara ao usuário.

CREATE OR REPLACE FUNCTION fn_impedir_exclusao_aluno_com_historico()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM matricula WHERE aluno_id = OLD.id) THEN
        RAISE EXCEPTION 'Não é possível excluir o aluno % pois existem matrículas vinculadas. Inative o cadastro (ativo = FALSE).',
            OLD.nome;
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_impedir_exclusao_aluno_com_historico
BEFORE DELETE ON aluno
FOR EACH ROW
EXECUTE FUNCTION fn_impedir_exclusao_aluno_com_historico();