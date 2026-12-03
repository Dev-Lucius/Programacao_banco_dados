# Banco de Questões Extras — Triggers em PL/pgSQL (`sistema_academico`)

**Instituição:** Instituto Federal de Educação, Ciência e Tecnologia (IFRS)  
**Tema:** Regras de Negócio Avançadas, Limites, Rastreabilidade e Integridade com Triggers  
**SGBD:** PostgreSQL  
**Base de Dados:** `sistema_academico`

---

## 1. Apresentação

Este documento complementa a primeira avaliação prática com **10 novos cenários de triggers** elaborados especificamente sobre as tabelas `aluno`, `disciplina`, `matricula` e `log_matricula`. As questões exploram limites de carga horária, bloqueio de edição pós-aprovação, arredondamento, proteção de logs e regras de limpeza de cadastro.

---

## 2. Enunciados das Questões (11 a 20)

### Questão 11 — Normalização e Unicidade de Nome de Disciplina
Crie uma trigger na tabela `disciplina` que remova espaços excedentes nas pontas (`TRIM`), converta o nome da disciplina para letras maiúsculas (`UPPER`) e impeça o cadastro ou atualização caso já exista outra disciplina com o mesmo nome normalizado.

### Questão 12 — Limite Máximo de Disciplinas por Aluno
Crie uma trigger na tabela `matricula` que limite cada estudante a cursar no máximo **3 disciplinas simultaneamente** (considerando matrículas em andamento, ou seja, aquelas em que `aprovado = FALSE`). Caso um aluno ativo tente realizar uma quarta matrícula em aberto, a operação deve ser bloqueada.

### Questão 13 — Bloqueio de Alteração em Matrícula já Aprovada
Crie uma trigger na tabela `matricula` que impeça qualquer alteração (`UPDATE`) em uma matrícula cujo status anterior já seja `aprovado = TRUE`, garantindo a imutabilidade do histórico acadêmico após a aprovação.

### Questão 14 — Arredondamento Automático de Nota
Crie uma trigger na tabela `matricula` que, antes de inserir ou atualizar um registro, arredonde automaticamente o valor da coluna `nota` para **1 casa decimal** utilizando a função `ROUND(NEW.nota, 1)` sempre que o valor não for `NULL`.

### Questão 15 — Proteção de Imutabilidade da Tabela de Auditoria
Crie uma trigger na tabela `log_matricula` que proíba qualquer tentativa de alteração (`UPDATE`) ou exclusão (`DELETE`) dos registros de auditoria já gravados, garantindo que a trilha de eventos seja estritamente somente-leitura após a inserção.

### Questão 16 — Bloqueio de Exclusão de Disciplina em Uso
Crie uma trigger na tabela `disciplina` que impeça a exclusão (`DELETE`) de uma disciplina caso ela possua qualquer matrícula associada na tabela `matricula` (independentemente de o aluno ter sido aprovado ou reprovado).

### Questão 17 — Bloqueio de Matrícula Duplicada para Disciplina já Aprovada
Crie uma trigger na tabela `matricula` que impeça que um aluno se matricule novamente em uma disciplina na qual ele **já obteve aprovação** (`aprovado = TRUE`) anteriormente, permitindo nova matrícula apenas se o histórico anterior for de reprovação (`aprovado = FALSE`).

### Questão 18 — Impedir Inativação de Aluno com Matrículas em Andamento
Crie uma trigger na tabela `aluno` que impeça que o campo `ativo` seja alterado de `TRUE` para `FALSE` caso o estudante possua matrículas em andamento (onde `nota IS NULL` ou `frequencia IS NULL`). O aluno só poderá ser inativado após o fechamento de todas as suas notas e frequências.

### Questão 19 — Impedir Exclusão de Matrícula com Lançamento Parcial
Crie uma trigger na tabela `matricula` que impeça a exclusão (`DELETE`) de uma matrícula caso ela já possua nota **ou** frequência lançada (`nota IS NOT NULL OR frequencia IS NOT NULL`), permitindo excluir apenas matrículas recém-criadas que ainda não tiveram avaliação registrada.

### Questão 20 — Rastreamento Detalhado de Alteração de Nota e Frequência
Crie uma trigger na tabela `matricula` que, durante um `UPDATE`, verifique se houve mudança na `nota` ou na `frequencia`. Caso positivo, insira um registro na tabela `log_matricula` informando na coluna `operacao` o detalhamento exato da mudança no formato:  
`'UPDATE - Nota: <OLD.nota> -> <NEW.nota> | Freq: <OLD.frequencia> -> <NEW.frequencia>'` (substituindo valores `NULL` pelo texto `'N/A'`).

---

## 3. Gabarito Oficial e Resoluções Comentadas

### Resolução Questão 11
**Justificativa:** Normaliza o texto antes da verificação para evitar duplicidades disfarçadas por letras minúsculas ou espaços em branco.

```sql
CREATE OR REPLACE FUNCTION fn_normalizar_validar_disciplina()
RETURNS TRIGGER AS $$
BEGIN
    NEW.nome := UPPER(TRIM(NEW.nome));

    IF EXISTS (
        SELECT 1
        FROM disciplina
        WHERE UPPER(TRIM(nome)) = NEW.nome
          AND id <> COALESCE(NEW.id, -1)
    ) THEN
        RAISE EXCEPTION 'Já existe uma disciplina cadastrada com o nome "%".', NEW.nome;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_normalizar_validar_disciplina
BEFORE INSERT OR UPDATE OF nome ON disciplina
FOR EACH ROW
EXECUTE FUNCTION fn_normalizar_validar_disciplina();
```

---

### Resolução Questão 12
**Justificativa:** Conta as matrículas não aprovadas (`aprovado IS NOT TRUE`) do aluno antes de aceitar a nova inserção.

```sql
CREATE OR REPLACE FUNCTION fn_limitar_matriculas_simultaneas()
RETURNS TRIGGER AS $$
DECLARE
    v_qtd_em_andamento INTEGER;
BEGIN
    SELECT COUNT(*)
    INTO v_qtd_em_andamento
    FROM matricula
    WHERE aluno_id = NEW.aluno_id
      AND aprovado IS NOT TRUE;

    IF v_qtd_em_andamento >= 3 THEN
        RAISE EXCEPTION 'Limite excedido: o aluno (ID %) já possui % matrículas em andamento.',
            NEW.aluno_id, v_qtd_em_andamento;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_limitar_matriculas_simultaneas
BEFORE INSERT ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_limitar_matriculas_simultaneas();
```

---

### Resolução Questão 13
**Justificativa:** Verifica `OLD.aprovado IS TRUE` antes de permitir qualquer modificação na linha.

```sql
CREATE OR REPLACE FUNCTION fn_bloquear_edicao_matricula_aprovada()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.aprovado IS TRUE THEN
        RAISE EXCEPTION 'Operação negada: a matrícula ID % já está aprovada e não pode ser alterada.', OLD.id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_bloquear_edicao_matricula_aprovada
BEFORE UPDATE ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_bloquear_edicao_matricula_aprovada();
```

---

### Resolução Questão 14
**Justificativa:** Ajusta o valor da coluna `NEW.nota` em momento `BEFORE` antes da gravação no banco.

```sql
CREATE OR REPLACE FUNCTION fn_arredondar_nota_matricula()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.nota IS NOT NULL THEN
        NEW.nota := ROUND(NEW.nota, 1);
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_arredondar_nota_matricula
BEFORE INSERT OR UPDATE OF nota ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_arredondar_nota_matricula();
```

---

### Resolução Questão 15
**Justificativa:** Garante a integridade forense dos logs bloqueando `UPDATE` e `DELETE` na tabela `log_matricula`.

```sql
CREATE OR REPLACE FUNCTION fn_proteger_log_matricula()
RETURNS TRIGGER AS $$
BEGIN
    RAISE EXCEPTION 'Operação (%) proibida: registros da tabela log_matricula são imutáveis.', TG_OP;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_proteger_log_matricula
BEFORE UPDATE OR DELETE ON log_matricula
FOR EACH ROW
EXECUTE FUNCTION fn_proteger_log_matricula();
```

---

### Resolução Questão 16
**Justificativa:** Verifica a existência de vínculos na tabela filha `matricula` antes de permitir a exclusão da disciplina.

```sql
CREATE OR REPLACE FUNCTION fn_bloquear_exclusao_disciplina_em_uso()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM matricula WHERE disciplina_id = OLD.id) THEN
        RAISE EXCEPTION 'Não é possível excluir a disciplina "%" pois existem matrículas vinculadas a ela.', OLD.nome;
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_bloquear_exclusao_disciplina_em_uso
BEFORE DELETE ON disciplina
FOR EACH ROW
EXECUTE FUNCTION fn_bloquear_exclusao_disciplina_em_uso();
```

---

### Resolução Questão 17
**Justificativa:** Filtra especificamente por `aprovado IS TRUE` para o par `(aluno_id, disciplina_id)`, permitindo refazer a disciplina apenas em caso de reprovação.

```sql
CREATE OR REPLACE FUNCTION fn_impedir_rematricula_ja_aprovada()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM matricula
        WHERE aluno_id = NEW.aluno_id
          AND disciplina_id = NEW.disciplina_id
          AND aprovado IS TRUE
    ) THEN
        RAISE EXCEPTION 'O aluno (ID %) já foi aprovado na disciplina (ID %) e não pode se matricular novamente.',
            NEW.aluno_id, NEW.disciplina_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_impedir_rematricula_ja_aprovada
BEFORE INSERT ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_impedir_rematricula_ja_aprovada();
```

---

### Resolução Questão 18
**Justificativa:** Detecta a transição de ativo para inativo e verifica se há pendências de lançamento de notas ou frequências.

```sql
CREATE OR REPLACE FUNCTION fn_validar_inativacao_aluno()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.ativo IS TRUE AND NEW.ativo IS FALSE THEN
        IF EXISTS (
            SELECT 1
            FROM matricula
            WHERE aluno_id = NEW.id
              AND (nota IS NULL OR frequencia IS NULL)
        ) THEN
            RAISE EXCEPTION 'Não é possível inativar o aluno "%" pois existem matrículas com nota ou frequência pendente.',
                NEW.nome;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validar_inativacao_aluno
BEFORE UPDATE OF ativo ON aluno
FOR EACH ROW
EXECUTE FUNCTION fn_validar_inativacao_aluno();
```

---

### Resolução Questão 19
**Justificativa:** Impede a exclusão de matrículas que já possuem qualquer dado avaliativo registrado.

```sql
CREATE OR REPLACE FUNCTION fn_proteger_matricula_avaliada()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.nota IS NOT NULL OR OLD.frequencia IS NOT NULL THEN
        RAISE EXCEPTION 'Não é permitido excluir a matrícula ID % pois já existem lançamentos de nota ou frequência.', OLD.id;
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_proteger_matricula_avaliada
BEFORE DELETE ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_proteger_matricula_avaliada();
```

---

### Resolução Questão 20
**Justificativa:** Usa `IS DISTINCT FROM` para detectar alterações mesmo envolvendo `NULL` e `COALESCE` para formatar a mensagem detalhada no log.

```sql
CREATE OR REPLACE FUNCTION fn_auditar_detalhes_avaliacao()
RETURNS TRIGGER AS $$
DECLARE
    v_descricao TEXT;
BEGIN
    IF NEW.nota IS DISTINCT FROM OLD.nota OR NEW.frequencia IS DISTINCT FROM OLD.frequencia THEN
        v_descricao := FORMAT(
            'UPDATE - Nota: %s -> %s | Freq: %s -> %s',
            COALESCE(OLD.nota::TEXT, 'N/A'),
            COALESCE(NEW.nota::TEXT, 'N/A'),
            COALESCE(OLD.frequencia::TEXT, 'N/A'),
            COALESCE(NEW.frequencia::TEXT, 'N/A')
        );

        INSERT INTO log_matricula (matricula_id, operacao)
        VALUES (NEW.id, v_descricao);
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_auditar_detalhes_avaliacao
AFTER UPDATE OF nota, frequencia ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_auditar_detalhes_avaliacao();
```

---

## 4. Script de Validação (Casos de Teste)

```sql
-- Teste Q11: Normalização e bloqueio de disciplina duplicada
INSERT INTO disciplina (nome) VALUES ('  inteligência artificial  ');
SELECT id, nome FROM disciplina WHERE nome = 'INTELIGÊNCIA ARTIFICIAL';

DO $$ BEGIN
    INSERT INTO disciplina (nome) VALUES ('banco de dados'); -- Já existe ('Banco de Dados')
EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'Q11 OK: %', SQLERRM; END $$;

-- Teste Q12: Limite de 3 matrículas em andamento
-- Bruno Souza (id = 2) já possui 1 matrícula reprovada (id=3, disciplina 1). Inserindo mais 2 em aberto:
INSERT INTO matricula (aluno_id, disciplina_id, nota, frequencia, aprovado) VALUES (2, 2, NULL, NULL, FALSE);
INSERT INTO matricula (aluno_id, disciplina_id, nota, frequencia, aprovado) VALUES (2, 4, NULL, NULL, FALSE);

DO $$ BEGIN
    -- Tentativa de 4ª matrícula em andamento deve falhar
    INSERT INTO matricula (aluno_id, disciplina_id, nota, frequencia, aprovado) VALUES (2, 5, NULL, NULL, FALSE);
EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'Q12 OK: %', SQLERRM; END $$;

-- Teste Q13: Bloqueio de edição em matrícula aprovada (id = 1 possui aprovado = TRUE)
DO $$ BEGIN
    UPDATE matricula SET nota = 10.00 WHERE id = 1;
EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'Q13 OK: %', SQLERRM; END $$;

-- Teste Q14: Arredondamento automático de nota
UPDATE matricula SET nota = 7.46 WHERE id = 3;
SELECT id, nota FROM matricula WHERE id = 3; -- Esperado: 7.50

-- Teste Q15: Imutabilidade da tabela log_matricula
DO $$ BEGIN
    DELETE FROM log_matricula WHERE id = 1;
EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'Q15 OK: %', SQLERRM; END $$;

-- Teste Q16: Bloqueio de exclusão de disciplina em uso (id = 1)
DO $$ BEGIN
    DELETE FROM disciplina WHERE id = 1;
EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'Q16 OK: %', SQLERRM; END $$;

-- Teste Q17: Bloqueio de rematrícula em disciplina já aprovada (Ana id=1 aprovada na disciplina id=1)
DO $$ BEGIN
    INSERT INTO matricula (aluno_id, disciplina_id, nota, frequencia) VALUES (1, 1, NULL, NULL);
EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'Q17 OK: %', SQLERRM; END $$;

-- Teste Q18: Impedir inativação de aluno com matrícula em aberto (Bruno id=2 tem matrículas com nota NULL)
DO $$ BEGIN
    UPDATE aluno SET ativo = FALSE WHERE id = 2;
EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'Q18 OK: %', SQLERRM; END $$;

-- Teste Q19: Impedir exclusão de matrícula que já possui nota ou frequência (id = 3)
DO $$ BEGIN
    DELETE FROM matricula WHERE id = 3;
EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'Q19 OK: %', SQLERRM; END $$;

-- Teste Q20: Auditoria detalhada de alteração de nota e frequência
UPDATE matricula SET nota = 6.80, frequencia = 82 WHERE id = 6;
SELECT * FROM log_matricula ORDER BY id DESC LIMIT 1;
```