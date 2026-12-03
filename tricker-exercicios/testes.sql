-- ============================================================================
-- PREPARAÇÃO: Criar um jogo futuro (id = 2) para testes válidos de aposta
-- (O jogo id = 1 do script original já terá data_hora <= CURRENT_TIMESTAMP)
-- ============================================================================
INSERT INTO jogo (data_hora, equipe_casa_id, equipe_visitante_id)
VALUES (CURRENT_TIMESTAMP + INTERVAL '2 hours', 2, 3);

-- ============================================================================
-- TESTE TRIGGER 1: Valor de aposta <= 0 ou NULL (Deve falhar)
-- ============================================================================
DO $$
BEGIN
    INSERT INTO aposta (usuario_id, valor, jogo_id, gols_da_casa, gols_do_visitante, odd)
    VALUES (1, 0::money, 2, 1, 0, 0.5);
    RAISE WARNING '[FALHA NO TESTE 1] Permitiu aposta com valor zero!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[OK - Trigger 1] Bloqueado corretamente: %', SQLERRM;
END $$;

-- ============================================================================
-- TESTE TRIGGER 2: Saldo insuficiente (Deve falhar)
-- ============================================================================
DO $$
BEGIN
    INSERT INTO aposta (usuario_id, valor, jogo_id, gols_da_casa, gols_do_visitante, odd)
    VALUES (1, 5000::money, 2, 2, 1, 0.5);
    RAISE WARNING '[FALHA NO TESTE 2] Permitiu aposta acima do saldo!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[OK - Trigger 2] Bloqueado corretamente: %', SQLERRM;
END $$;

-- ============================================================================
-- TESTE TRIGGER 3: Aposta em jogo já iniciado (jogo id = 1) (Deve falhar)
-- ============================================================================
DO $$
BEGIN
    INSERT INTO aposta (usuario_id, valor, jogo_id, gols_da_casa, gols_do_visitante, odd)
    VALUES (1, 50::money, 1, 1, 1, 0.4);
    RAISE WARNING '[FALHA NO TESTE 3] Permitiu aposta em jogo já iniciado!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[OK - Trigger 3] Bloqueado corretamente: %', SQLERRM;
END $$;

-- ============================================================================
-- TESTE TRIGGER 4: Gols previstos negativos na aposta (Deve falhar)
-- ============================================================================
DO $$
BEGIN
    INSERT INTO aposta (usuario_id, valor, jogo_id, gols_da_casa, gols_do_visitante, odd)
    VALUES (1, 50::money, 2, -1, 2, 0.4);
    RAISE WARNING '[FALHA NO TESTE 4] Permitiu gols negativos na aposta!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[OK - Trigger 4] Bloqueado corretamente: %', SQLERRM;
END $$;

-- ============================================================================
-- TESTE TRIGGERS 6, 16 e 17: Aposta válida -> desconta saldo + gera auditorias
-- Saldo inicial de IGOR (id=1): R$ 1.000,00 -> Após aposta de R$ 200,00: R$ 800,00
-- ============================================================================
INSERT INTO aposta (usuario_id, valor, jogo_id, gols_da_casa, gols_do_visitante, odd)
VALUES (1, 200::money, 2, 2, 1, 0.5);

-- Verificação visual (Triggers 6, 16 e 17):
SELECT id, nome, saldo FROM usuario WHERE id = 1;
SELECT * FROM auditoria_aposta;
SELECT * FROM auditoria_saldo WHERE usuario_id = 1;

-- ============================================================================
-- TESTE TRIGGER 8: Tentar alterar aposta já registrada (Deve falhar)
-- ============================================================================
DO $$
BEGIN
    UPDATE aposta SET gols_da_casa = 5 WHERE usuario_id = 1 AND jogo_id = 2;
    RAISE WARNING '[FALHA NO TESTE 8] Permitiu alterar aposta registrada!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[OK - Trigger 8] Bloqueado corretamente: %', SQLERRM;
END $$;

-- ============================================================================
-- TESTE TRIGGER 7: Cancelar (DELETE) aposta -> estorna o valor ao usuário
-- Criando uma aposta temporária de R$ 100,00 para ROGERIO (id=2, saldo R$ 900,00)
-- Saldo cai para R$ 800,00 no INSERT e volta para R$ 900,00 no DELETE
-- ============================================================================
INSERT INTO aposta (usuario_id, valor, jogo_id, gols_da_casa, gols_do_visitante, odd)
VALUES (2, 100::money, 2, 0, 0, 0.3);

DELETE FROM aposta WHERE usuario_id = 2 AND jogo_id = 2;

SELECT id, nome, saldo FROM usuario WHERE id = 2; -- Deve retornar R$ 900,00

-- ============================================================================
-- TESTE TRIGGER 9: Equipe jogando contra si mesma (Deve falhar)
-- ============================================================================
DO $$
BEGIN
    INSERT INTO jogo (data_hora, equipe_casa_id, equipe_visitante_id)
    VALUES (CURRENT_TIMESTAMP + INTERVAL '1 day', 4, 4);
    RAISE WARNING '[FALHA NO TESTE 9] Permitiu jogo da equipe contra si mesma!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[OK - Trigger 9] Bloqueado corretamente: %', SQLERRM;
END $$;

-- ============================================================================
-- TESTE TRIGGER 10: Resultado de jogo com gols negativos (Deve falhar)
-- ============================================================================
DO $$
BEGIN
    UPDATE jogo SET gols_da_casa = -2, gols_do_visitante = 1 WHERE id = 2;
    RAISE WARNING '[FALHA NO TESTE 10] Permitiu gols negativos no jogo!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[OK - Trigger 10] Bloqueado corretamente: %', SQLERRM;
END $$;

-- ============================================================================
-- TESTE TRIGGER 15: Inserir jogo com data no passado (Deve falhar)
-- ============================================================================
DO $$
BEGIN
    INSERT INTO jogo (data_hora, equipe_casa_id, equipe_visitante_id)
    VALUES (CURRENT_TIMESTAMP - INTERVAL '1 hour', 3, 4);
    RAISE WARNING '[FALHA NO TESTE 15] Permitiu criar jogo no passado!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[OK - Trigger 15] Bloqueado corretamente: %', SQLERRM;
END $$;

-- ============================================================================
-- TESTE TRIGGER 12: Forçar saldo negativo diretamente na tabela usuario (Deve falhar)
-- ============================================================================
DO $$
BEGIN
    UPDATE usuario SET saldo = (-10)::money WHERE id = 1;
    RAISE WARNING '[FALHA NO TESTE 12] Permitiu saldo negativo!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[OK - Trigger 12] Bloqueado corretamente: %', SQLERRM;
END $$;

-- ============================================================================
-- TESTE TRIGGER 13: Normalização de e-mail para minúsculas (Deve converter)
-- ============================================================================
INSERT INTO usuario (nome, email, senha, saldo)
VALUES ('MARIA', '  Maria.Silva@IFRS.EDU.BR  ', md5('123'), 500);

SELECT id, nome, email FROM usuario WHERE nome = 'MARIA'; -- Deve exibir 'maria.silva@ifrs.edu.br'

-- ============================================================================
-- TESTE TRIGGER 14: Campeonato com ano anterior a 1900 (Falha) e >= 1900 (Sucesso)
-- ============================================================================
DO $$
BEGIN
    INSERT INTO campeonato (nome, ano) VALUES ('Copa Antiga', 1899);
    RAISE WARNING '[FALHA NO TESTE 14] Permitiu campeonato anterior a 1900!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[OK - Trigger 14] Bloqueado corretamente: %', SQLERRM;
END $$;

INSERT INTO campeonato (nome, ano) VALUES ('Gauchão', 2026);
SELECT * FROM campeonato;

-- ============================================================================
-- TESTE TRIGGERS 18 e 11: Encerrar jogo (paga vencedor) e tentar reabrir placar
-- IGOR (id=1) apostou R$ 200,00 no placar 2x1 (odd 0.5) no jogo id=2.
-- Saldo antes do encerramento: R$ 800,00.
-- Prêmio: 200 + (200 * 0.5) = R$ 300,00 -> Novo saldo esperado: R$ 1.100,00.
-- ============================================================================
UPDATE jogo SET gols_da_casa = 2, gols_do_visitante = 1 WHERE id = 2;

SELECT id, nome, saldo FROM usuario WHERE id = 1; -- Deve retornar R$ 1.100,00

-- Tentar alterar o placar do jogo já encerrado (Testa Trigger 11 - Deve falhar):
DO $$
BEGIN
    UPDATE jogo SET gols_da_casa = 3, gols_do_visitante = 1 WHERE id = 2;
    RAISE WARNING '[FALHA NO TESTE 11] Permitiu alterar resultado de jogo encerrado!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE '[OK - Trigger 11] Bloqueado corretamente: %', SQLERRM;
END $$;