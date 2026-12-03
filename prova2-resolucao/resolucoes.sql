DROP DATABASE IF EXISTS sistema_academico;

CREATE DATABASE sistema_academico;
\c sistema_academico;

CREATE TABLE aluno (
    id SERIAL PRIMARY KEY,
    nome TEXT NOT NULL,
    ativo BOOLEAN DEFAULT TRUE
);

CREATE TABLE disciplina (
    id SERIAL PRIMARY KEY,
    nome TEXT NOT NULL
);


CREATE TABLE matricula (
    id SERIAL PRIMARY KEY,
    aluno_id INTEGER REFERENCES aluno(id),
    disciplina_id INTEGER REFERENCES disciplina(id),
    nota NUMERIC(4,2),
    frequencia INTEGER,
    aprovado BOOLEAN DEFAULT FALSE
);

-- Tabela log_matricula
CREATE TABLE log_matricula (
    id SERIAL PRIMARY KEY,
    matricula_id INTEGER,
    operacao TEXT,
    data_evento TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


INSERT INTO aluno (nome, ativo) VALUES
    ('Ana Silva', TRUE),
    ('Bruno Souza', TRUE),
    ('Carla Oliveira', TRUE),
    ('Diego Santos', FALSE),
    ('Eduarda Lima', TRUE);

INSERT INTO disciplina (nome) VALUES
    ('Banco de Dados'),
    ('Programação'),
    ('Engenharia de Software'),
    ('Sistemas Operacionais');


INSERT INTO matricula
    (aluno_id, disciplina_id, nota, frequencia, aprovado)
VALUES
    (1, 1, 8.50, 90, TRUE),
    (1, 2, 7.00, 85, TRUE),
    (2, 1, 5.50, 70, FALSE),
    (2, 3, 9.00, 95, TRUE),
    (3, 1, 6.50, 80, TRUE),
    (3, 4, 4.00, 60, FALSE),
    (4, 2, 7.50, 80, TRUE),
    (5, 3, 8.00, 90, TRUE);


INSERT INTO log_matricula (matricula_id, operacao) VALUES
    (1, 'INSERT'),
    (2, 'INSERT'),
    (3, 'INSERT'),
    (4, 'INSERT'),
    (5, 'INSERT'),
    (6, 'INSERT'),
    (7, 'INSERT'),
    (8, 'INSERT');

--
-- 1. Aprovação Automática de Alunos
--
CREATE OR REPLACE FUNCTION fn_calcular_aprovacao()
RETURNS TRIGGER 
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.nota IS NOT NULL AND NEW.frequencia IS NOT NULL
       AND NEW.nota >= 7.00 AND NEW.frequencia >= 75 THEN
        NEW.aprovado := TRUE;
    ELSE
        NEW.aprovado := FALSE;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_calcular_aprovacao
BEFORE INSERT OR UPDATE OF nota, frequencia 
ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_calcular_aprovacao();

INSERT INTO matricula (aluno_id, disciplina_id, nota, frequencia) VALUES (1, 4, 7.50, 80);
SELECT id, aprovado FROM matricula WHERE aluno_id = 1 AND disciplina_id = 4; -- Esperado: TRUE

--
-- 2. Auditoria de Matrículas
--
CREATE OR REPLACE FUNCTION fn_auditar_matricula()
RETURNS TRIGGER 
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        INSERT INTO log_matricula (matricula_id, operacao)
        VALUES (OLD.id, TG_OP);
        RETURN OLD;
    ELSE
        INSERT INTO log_matricula (matricula_id, operacao)
        VALUES (NEW.id, TG_OP);
        RETURN NEW;
    END IF;
END;
$$;

CREATE TRIGGER trg_auditar_matricula
AFTER INSERT OR UPDATE OR DELETE 
ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_auditar_matricula();

SELECT * FROM log_matricula ORDER BY id DESC LIMIT 1; -- Esperado: INSERT da nova matrícula

--
-- 3. Validação de Controle de Matrícula
--
CREATE OR REPLACE FUNCTION fn_controle_matricula()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    var_aluno_id INTEGER;
    var_aluno_ativo BOOLEAN;
    
    var_displina_id INTEGER;
BEGIN

    IF NEW.aluno_id IS NULL OR NEW.disciplina_id IS NULL THEN
        RAISE EXCEPTION 'Preencher os Dados de Matrícula Corretamente';
    END IF; 

    SELECT
        id,
        ativo
    INTO
        var_aluno_id,
        var_aluno_ativo
    FROM aluno
    WHERE id = NEW.aluno_id;

    IF var_aluno_ativo = FALSE THEN
        RAISE EXCEPTION 'Aluno Está Inativado';
    END IF;

    SELECT
        id
    INTO
        var_displina_id
    FROM disciplina
    WHERE id = NEW.disciplina_id;

    IF var_displina_id IS NULL THEN
        RAISE EXCEPTION 'Disciplina Não Existe';
    END IF;

    RETURN NEW;

END;
$$;

CREATE TRIGGER trg_controle_matricula
BEFORE INSERT ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_controle_matricula();

-- 1° Caso: Tentar Matricular um Aluno Inativo
INSERT INTO matricula
    (aluno_id, disciplina_id, nota, frequencia, aprovado)
VALUES
    (4, 1, 7.50, 80,TRUE);

-- 2° Caso: Tentar Matricular um Aluno em uma Disciplina Inexistente
INSERT INTO matricula
    (aluno_id, disciplina_id, nota, frequencia, aprovado)
VALUES
    (1, 5, 7.50, 80, TRUE);