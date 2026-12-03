-- Teste Q01: Normalização de nome
INSERT INTO aluno (nome) VALUES ('   fernando costa   ');
SELECT id, nome FROM aluno WHERE nome = 'FERNANDO COSTA'; -- Esperado: 'FERNANDO COSTA'

-- Teste Q02: Nota inválida (Deve lançar exceção)
DO $$ BEGIN
    INSERT INTO matricula (aluno_id, disciplina_id, nota, frequencia) VALUES (1, 3, 11.50, 80);
EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'Q02 OK: %', SQLERRM; END $$;

-- Teste Q03: Aluno inativo (Diego Santos, id = 4, ativo = FALSE) (Deve lançar exceção)
DO $$ BEGIN
    INSERT INTO matricula (aluno_id, disciplina_id, nota, frequencia) VALUES (4, 1, 7.00, 80);
EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'Q03 OK: %', SQLERRM; END $$;

-- Teste Q04: Matrícula duplicada (Ana Silva id=1 já cursa disciplina id=1) (Deve lançar exceção)
DO $$ BEGIN
    INSERT INTO matricula (aluno_id, disciplina_id, nota, frequencia) VALUES (1, 1, 9.00, 90);
EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'Q04 OK: %', SQLERRM; END $$;

-- Teste Q05 e Q06: Cálculo automático de aprovação e gravação de log
INSERT INTO matricula (aluno_id, disciplina_id, nota, frequencia) VALUES (1, 4, 7.50, 80);
SELECT id, aprovado FROM matricula WHERE aluno_id = 1 AND disciplina_id = 4; -- Esperado: TRUE
SELECT * FROM log_matricula ORDER BY id DESC LIMIT 1; -- Esperado: INSERT da nova matrícula

-- Teste Q07: Alteração de aluno_id na matrícula (Deve lançar exceção)
DO $$ BEGIN
    UPDATE matricula SET aluno_id = 2 WHERE id = 1;
EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'Q07 OK: %', SQLERRM; END $$;

-- Teste Q08: Exclusão de aluno com matrícula (Deve lançar exceção)
DO $$ BEGIN
    DELETE FROM aluno WHERE id = 1;
EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'Q08 OK: %', SQLERRM; END $$;

-- Teste Q09: Exclusão de matrícula aprovada (id = 1 possui aprovado = TRUE) (Deve lançar exceção)
DO $$ BEGIN
    DELETE FROM matricula WHERE id = 1;
EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'Q09 OK: %', SQLERRM; END $$;

-- Teste Q10: Inativação de aluno remove apenas matrículas sem nota e sem frequência
INSERT INTO matricula (aluno_id, disciplina_id, nota, frequencia) VALUES (5, 1, NULL, NULL); -- Em aberto
UPDATE aluno SET ativo = FALSE WHERE id = 5; -- Inativa Eduarda Lima (id = 5)
SELECT * FROM matricula WHERE aluno_id = 5; -- Deve restar apenas a matrícula de disciplina_id = 3 (nota 8.00)
