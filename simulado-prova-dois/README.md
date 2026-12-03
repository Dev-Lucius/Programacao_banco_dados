# Avaliação Prática — Banco de Dados II (Triggers em PL/pgSQL)

**Instituição:** Instituto Federal de Educação, Ciência e Tecnologia (IFRS)  
**Tema:** Integridade de Dados, Regras de Negócio e Auditoria com Triggers  
**SGBD:** PostgreSQL  
**Duração sugerida:** 120 minutos  
**Valor total:** 10,0 pontos (1,0 ponto por questão)

---

## 1. Instruções Gerais

1. Leia atentamente o esquema relacional e o dicionário de dados do banco `sistema_academico` antes de iniciar.
2. Todas as soluções devem ser implementadas utilizando funções de gatilho (`RETURNS TRIGGER`) em **PL/pgSQL** e associadas às respectivas tabelas via `CREATE TRIGGER`.
3. Observe atentamente o momento de disparo (`BEFORE` ou `AFTER`), o evento (`INSERT`, `UPDATE`, `DELETE`) e o escopo (`FOR EACH ROW`).
4. Utilize `RAISE EXCEPTION` sempre que uma regra de negócio exigir o bloqueio de uma operação inválida.

---

## 2. Descrição do Banco de Dados (`sistema_academico`)

O banco de dados modela o controle básico de matrículas, notas, frequência e auditoria de um sistema acadêmico.

### 2.1. Dicionário de Dados

| Tabela | Coluna | Tipo | Restrições / Descrição |
| :--- | :--- | :--- | :--- |
| **`aluno`** | `id` | `SERIAL` | Chave primária (`PRIMARY KEY`). |
| | `nome` | `TEXT` | Nome completo do estudante (`NOT NULL`). |
| | `ativo` | `BOOLEAN` | Indica se o aluno possui vínculo ativo (`DEFAULT TRUE`). |
| **`disciplina`** | `id` | `SERIAL` | Chave primária (`PRIMARY KEY`). |
| | `nome` | `TEXT` | Nome da componente curricular (`NOT NULL`). |
| **`matricula`** | `id` | `SERIAL` | Chave primária (`PRIMARY KEY`). |
| | `aluno_id` | `INTEGER` | Chave estrangeira para `aluno(id)`. |
| | `disciplina_id` | `INTEGER` | Chave estrangeira para `disciplina(id)`. |
| | `nota` | `NUMERIC(4,2)` | Nota final do aluno na disciplina (escala $0.00$ a $10.00$). |
| | `frequencia` | `INTEGER` | Percentual de presença do aluno (escala $0$ a $100$). |
| | `aprovado` | `BOOLEAN` | Situação final de aprovação (`DEFAULT FALSE`). |
| **`log_matricula`** | `id` | `SERIAL` | Chave primária (`PRIMARY KEY`). |
| | `matricula_id` | `INTEGER` | Identificador da matrícula auditada. |
| | `operacao` | `TEXT` | Tipo de evento registrado (`INSERT`, `UPDATE`, `DELETE`). |
| | `data_evento` | `TIMESTAMP` | Data e hora do registro (`DEFAULT CURRENT_TIMESTAMP`). |

### 2.2. Script de Criação e Carga Inicial

```sql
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

INSERT INTO matricula (aluno_id, disciplina_id, nota, frequencia, aprovado) VALUES
    (1, 1, 8.50, 90, TRUE),
    (1, 2, 7.00, 85, TRUE),
    (2, 1, 5.50, 70, FALSE),
    (2, 3, 9.00, 95, TRUE),
    (3, 1, 6.50, 80, TRUE),
    (3, 4, 4.00, 60, FALSE),
    (4, 2, 7.50, 80, TRUE),
    (5, 3, 8.00, 90, TRUE);

INSERT INTO log_matricula (matricula_id, operacao) VALUES
    (1, 'INSERT'), (2, 'INSERT'), (3, 'INSERT'), (4, 'INSERT'),
    (5, 'INSERT'), (6, 'INSERT'), (7, 'INSERT'), (8, 'INSERT');
```

---

## 3. Questões da Avaliação

### Questão 01 — Normalização de Cadastro (1,0 ponto)
Crie uma trigger na tabela `aluno` que, antes de inserir ou atualizar um registro, remova espaços em branco excedentes nas extremidades do campo `nome` e converta todo o texto para letras maiúsculas.

### Questão 02 — Validação de Intervalos de Nota e Frequência (1,0 ponto)
Crie uma trigger na tabela `matricula` para impedir que sejam inseridas ou atualizadas notas fora do intervalo $[0.00, 10.00]$ ou frequências fora do intervalo $[0, 100]$. Valores `NULL` devem ser permitidos (representando avaliações ainda não lançadas).

### Questão 03 — Bloqueio de Matrícula para Aluno Inativo (1,0 ponto)
Crie uma trigger na tabela `matricula` que impeça a realização de novas matrículas (`INSERT`) caso o aluno referenciado esteja com o status `ativo = FALSE` (ou `NULL`).

### Questão 04 — Prevenção de Matrícula Duplicada (1,0 ponto)
Crie uma trigger na tabela `matricula` que impeça que um mesmo aluno seja matriculado mais de uma vez na mesma disciplina (`aluno_id` e `disciplina_id` repetidos). Considere tanto operações de `INSERT` quanto alterações de vínculo em `UPDATE`.

### Questão 05 — Cálculo Automático de Aprovação (1,0 ponto)
Crie uma trigger na tabela `matricula` que calcule automaticamente o valor da coluna `aprovado` sempre que uma matrícula for inserida ou tiver sua `nota` ou `frequencia` atualizada:
* O aluno deve ser marcado como `aprovado = TRUE` somente se `nota >= 6.00` **e** `frequencia >= 75`.
* Caso contrário (incluindo quando `nota` ou `frequencia` forem `NULL`), o campo deve receber `aprovado = FALSE`.

### Questão 06 — Auditoria Completa de Matrículas (1,0 ponto)
Crie uma trigger na tabela `matricula` que registre automaticamente na tabela `log_matricula` todas as operações de `INSERT`, `UPDATE` e `DELETE` realizadas, gravando o `id` da matrícula afetada (utilizando `OLD.id` no caso de exclusão e `NEW.id` nos demais casos) e o nome da operação (`TG_OP`).

### Questão 07 — Proteção contra Alteração de Vínculos em Matrícula (1,0 ponto)
Crie uma trigger na tabela `matricula` que impeça a alteração dos campos `aluno_id` e `disciplina_id` durante um `UPDATE`. Caso o usuário tente modificar o aluno ou a disciplina de uma matrícula já existente, a operação deve ser abortada.

### Questão 08 — Bloqueio de Exclusão de Aluno com Histórico (1,0 ponto)
Crie uma trigger na tabela `aluno` que impeça a exclusão (`DELETE`) de um estudante caso ele possua qualquer registro vinculado na tabela `matricula`, orientando via mensagem de erro que o cadastro deve ser apenas inativado (`ativo = FALSE`).

### Questão 09 — Trava de Segurança em Matrícula já Aprovada (1,0 ponto)
Crie uma trigger na tabela `matricula` que impeça a exclusão (`DELETE`) de uma matrícula cujo status já esteja consolidado como `aprovado = TRUE`.

### Questão 10 — Integridade Referencial de Histórico em Cadeia (1,0 ponto)
Quando um aluno tem seu status alterado de `ativo = TRUE` para `ativo = FALSE` na tabela `aluno`, crie uma trigger que remova automaticamente todas as suas matrículas em aberto (onde `nota IS NULL` e `frequencia IS NULL`), preservando intactas as matrículas que já possuem lançamento de nota ou frequência.

---

## 4. Gabarito Oficial e Resoluções Comentadas

### Resolução Questão 01
**Justificativa:** Utiliza-se `BEFORE INSERT OR UPDATE` para modificar a linha `NEW` antes da gravação física no disco.

```sql
CREATE OR REPLACE FUNCTION fn_normalizar_nome_aluno()
RETURNS TRIGGER AS $$
BEGIN
    NEW.nome := UPPER(TRIM(NEW.nome));
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_normalizar_nome_aluno
BEFORE INSERT OR UPDATE OF nome ON aluno
FOR EACH ROW
EXECUTE FUNCTION fn_normalizar_nome_aluno();
```

---

### Resolução Questão 02
**Justificativa:** Validações de domínio são executadas em `BEFORE INSERT OR UPDATE` para abortar a transação antes da persistência.

```sql
CREATE OR REPLACE FUNCTION fn_validar_nota_frequencia()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.nota IS NOT NULL AND (NEW.nota < 0.00 OR NEW.nota > 10.00) THEN
        RAISE EXCEPTION 'Nota inválida (%). O valor deve estar entre 0.00 e 10.00.', NEW.nota;
    END IF;

    IF NEW.frequencia IS NOT NULL AND (NEW.frequencia < 0 OR NEW.frequencia > 100) THEN
        RAISE EXCEPTION 'Frequência inválida (%). O valor deve estar entre 0 e 100.', NEW.frequencia;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validar_nota_frequencia
BEFORE INSERT OR UPDATE OF nota, frequencia ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_validar_nota_frequencia();
```

---

### Resolução Questão 03
**Justificativa:** Consulta a tabela `aluno` utilizando `NEW.aluno_id` antes de efetivar a matrícula.

```sql
CREATE OR REPLACE FUNCTION fn_validar_aluno_ativo()
RETURNS TRIGGER AS $$
DECLARE
    v_ativo BOOLEAN;
BEGIN
    SELECT ativo INTO v_ativo
    FROM aluno
    WHERE id = NEW.aluno_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Aluno com ID % não encontrado.', NEW.aluno_id;
    END IF;

    IF v_ativo IS NOT TRUE THEN
        RAISE EXCEPTION 'Operação bloqueada: o aluno (ID %) está inativo no sistema.', NEW.aluno_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validar_aluno_ativo
BEFORE INSERT ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_validar_aluno_ativo();
```

---

### Resolução Questão 04
**Justificativa:** O filtro `id <> COALESCE(NEW.id, -1)` garante que, durante um `UPDATE`, o próprio registro sendo editado não gere falso positivo de duplicidade.

```sql
CREATE OR REPLACE FUNCTION fn_impedir_matricula_duplicada()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM matricula
        WHERE aluno_id = NEW.aluno_id
          AND disciplina_id = NEW.disciplina_id
          AND id <> COALESCE(NEW.id, -1)
    ) THEN
        RAISE EXCEPTION 'O aluno (ID %) já está matriculado na disciplina (ID %).',
            NEW.aluno_id, NEW.disciplina_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_impedir_matricula_duplicada
BEFORE INSERT OR UPDATE OF aluno_id, disciplina_id ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_impedir_matricula_duplicada();
```

---

### Resolução Questão 05
**Justificativa:** Ao alterar atributos da própria linha (`NEW.aprovado`), o momento obrigatório é `BEFORE`, evitando recursão infinita de `UPDATE`.

```sql
CREATE OR REPLACE FUNCTION fn_calcular_aprovacao()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.nota IS NOT NULL AND NEW.frequencia IS NOT NULL
       AND NEW.nota >= 6.00 AND NEW.frequencia >= 75 THEN
        NEW.aprovado := TRUE;
    ELSE
        NEW.aprovado := FALSE;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_calcular_aprovacao
BEFORE INSERT OR UPDATE OF nota, frequencia ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_calcular_aprovacao();
```

---

### Resolução Questão 06
**Justificativa:** Logs de auditoria devem ocorrer em `AFTER` para garantir que apenas operações efetivamente concluídas sejam gravadas no histórico.

```sql
CREATE OR REPLACE FUNCTION fn_auditar_matricula()
RETURNS TRIGGER AS $$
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
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_auditar_matricula
AFTER INSERT OR UPDATE OR DELETE ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_auditar_matricula();
```

---

### Resolução Questão 07
**Justificativa:** Compara `NEW` e `OLD` com `IS DISTINCT FROM` para tratar com segurança qualquer alteração estrutural na matrícula.

```sql
CREATE OR REPLACE FUNCTION fn_bloquear_alteracao_vinculo()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.aluno_id IS DISTINCT FROM OLD.aluno_id
       OR NEW.disciplina_id IS DISTINCT FROM OLD.disciplina_id THEN
        RAISE EXCEPTION 'Não é permitido alterar o aluno ou a disciplina de uma matrícula existente.';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_bloquear_alteracao_vinculo
BEFORE UPDATE ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_bloquear_alteracao_vinculo();
```

---

### Resolução Questão 08
**Justificativa:** Intercepta o `DELETE` antes da verificação padrão de chave estrangeira, fornecendo uma regra de negócio clara ao usuário.

```sql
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
```

---

### Resolução Questão 09
**Justificativa:** Protege registros consolidados contra exclusão acidental.

```sql
CREATE OR REPLACE FUNCTION fn_proteger_matricula_aprovada()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.aprovado IS TRUE THEN
        RAISE EXCEPTION 'Não é permitido excluir a matrícula ID % pois o aluno já consta como aprovado.', OLD.id;
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_proteger_matricula_aprovada
BEFORE DELETE ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_proteger_matricula_aprovada();
```

---

### Resolução Questão 10
**Justificativa:** Executa em `AFTER UPDATE` na tabela `aluno` somente quando há transição efetiva de `TRUE` para `FALSE`.

```sql
CREATE OR REPLACE FUNCTION fn_limpar_matriculas_em_aberto()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.ativo IS TRUE AND NEW.ativo IS FALSE THEN
        DELETE FROM matricula
        WHERE aluno_id = NEW.id
          AND nota IS NULL
          AND frequencia IS NULL;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_limpar_matriculas_em_aberto
AFTER UPDATE OF ativo ON aluno
FOR EACH ROW
EXECUTE FUNCTION fn_limpar_matriculas_em_aberto();
```

---

## 5. Script de Validação (Casos de Teste)

Execute o bloco abaixo após criar todas as triggers para validar o comportamento esperado de cada questão:

```sql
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
```