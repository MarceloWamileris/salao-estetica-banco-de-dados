-- =====================================================================
-- CRUD - Sistema de reservas de serviços
-- Rode depois de 01_modelo_fisico.sql e 02_dados.sql.
-- Dica: no phpMyAdmin, execute bloco por bloco (cada seção separadamente).
-- =====================================================================
USE salao_estetica;

-- =====================================================================
-- C - CREATE (INSERT)
-- =====================================================================

-- C1) Cadastrar um novo cliente
INSERT INTO cliente (nome, telefone, email)
VALUES ('Luciana Rocha', '(21) 95555-5555', 'luciana@email.com');

-- C2) Nova reserva da Paula usando o crédito de 75,00 que ela ganhou
--     Drenagem linfática (130,00) = 55,00 no cartão + 75,00 de crédito
INSERT INTO reserva (id_cliente, valor_total) VALUES (3, 130.00);
SET @nova_reserva = LAST_INSERT_ID();

INSERT INTO item_reserva (id_reserva, id_servico, id_profissional, id_disponibilidade,
                          id_pacote, data, horario_inicio, horario_fim, valor)
VALUES (@nova_reserva, 7, 4, 5, NULL, '2026-12-14', '10:00', '10:50', 130.00);

INSERT INTO pagamento (id_reserva, valor_pago, credito_utilizado, bandeira_cartao,
                       final_cartao, num_parcelas)
VALUES (@nova_reserva, 55.00, 75.00, 'Visa', '9876', 1);
SET @novo_pagamento = LAST_INSERT_ID();

-- C3) Cliente chega sem reserva e entra na fila de espera
INSERT INTO fila_espera (id_cliente, id_servico, data, horario_entrada)
VALUES (1, 2, '2026-12-07', '14:20');

-- =====================================================================
-- R - READ (SELECT)
-- =====================================================================

-- R1) Serviços por especialidade e unidade (base dos filtros do site)
SELECT e.unidade, e.nome AS especialidade, s.nome AS servico,
       s.valor, s.duracao_minutos
FROM servico s
JOIN especialidade e ON e.id_especialidade = s.id_especialidade
ORDER BY e.unidade, e.nome, s.nome;

-- R2) Profissionais LIVRES para um serviço em dia/horário escolhidos
--     (serviço 1 = Corte, dia 2026-12-07, início 16:00; às 14:00 a Ana já está ocupada e a consulta volta vazia)
--     Só aparece quem: tem a especialidade, atende naquele dia/horário
--     e não tem outro item sobreposto.
SELECT p.id_profissional, p.nome
FROM servico s
JOIN profissional_especialidade pe ON pe.id_especialidade = s.id_especialidade
JOIN profissional p    ON p.id_profissional = pe.id_profissional
JOIN disponibilidade d ON d.id_profissional = p.id_profissional
WHERE s.id_servico = 1
  AND d.dia_semana = ELT(WEEKDAY('2026-12-07') + 1,'SEG','TER','QUA','QUI','SEX','SAB','DOM')
  AND TIME('16:00:00') >= d.hora_inicio
  AND ADDTIME('16:00:00', SEC_TO_TIME(s.duracao_minutos * 60)) <= d.hora_fim
  AND NOT EXISTS (
        SELECT 1 FROM item_reserva i
        WHERE i.id_profissional = p.id_profissional
          AND i.data = '2026-12-07'
          AND i.status <> 'CANCELADO'
          AND i.horario_inicio < ADDTIME('16:00:00', SEC_TO_TIME(s.duracao_minutos * 60))
          AND i.horario_fim    > TIME('16:00:00'));

-- R3) Reservas de um cliente com todos os itens (Maria = cliente 1)
SELECT r.id_reserva, c.nome AS cliente, s.nome AS servico, p.nome AS profissional,
       i.data, i.horario_inicio, i.horario_fim, i.valor, i.status
FROM reserva r
JOIN cliente c       ON c.id_cliente = r.id_cliente
JOIN item_reserva i  ON i.id_reserva = r.id_reserva
JOIN servico s       ON s.id_servico = i.id_servico
JOIN profissional p  ON p.id_profissional = i.id_profissional
WHERE c.id_cliente = 1
ORDER BY i.data, i.horario_inicio;

-- R4) Pacotes e os serviços que os compõem
SELECT pa.nome AS pacote, pa.valor AS valor_pacote,
       SUM(s.valor) AS soma_avulsa,
       GROUP_CONCAT(s.nome ORDER BY s.nome SEPARATOR ', ') AS servicos
FROM pacote pa
JOIN pacote_servico ps ON ps.id_pacote = pa.id_pacote
JOIN servico s         ON s.id_servico = ps.id_servico
GROUP BY pa.id_pacote, pa.nome, pa.valor;

-- R5) Pagamentos por reserva (valor no cartão + crédito usado)
SELECT r.id_reserva, c.nome, r.valor_total,
       pg.valor_pago, pg.credito_utilizado, pg.bandeira_cartao,
       pg.final_cartao, pg.num_parcelas
FROM pagamento pg
JOIN reserva r ON r.id_reserva = pg.id_reserva
JOIN cliente c ON c.id_cliente = r.id_cliente
ORDER BY pg.data_pagamento;

-- R6) Créditos disponíveis por cliente
SELECT c.nome, cr.valor, cr.valor_utilizado,
       (cr.valor - cr.valor_utilizado) AS saldo, cr.status
FROM credito cr
JOIN cliente c ON c.id_cliente = cr.id_cliente
ORDER BY c.nome;

-- R7) Fila de espera por serviço, na ordem de chegada (posição calculada)
SELECT s.nome AS servico, c.nome AS cliente, f.horario_entrada,
       ROW_NUMBER() OVER (PARTITION BY f.id_servico, f.data
                          ORDER BY f.horario_entrada) AS posicao
FROM fila_espera f
JOIN cliente c ON c.id_cliente = f.id_cliente
JOIN servico s ON s.id_servico = f.id_servico
WHERE f.status = 'AGUARDANDO'
ORDER BY s.nome, posicao;

-- R8) Faturamento por especialidade (itens em que o cliente compareceu ou faltou)
SELECT e.nome AS especialidade, COUNT(*) AS qtd_itens, SUM(i.valor) AS total
FROM item_reserva i
JOIN servico s       ON s.id_servico = i.id_servico
JOIN especialidade e ON e.id_especialidade = s.id_especialidade
WHERE i.status <> 'CANCELADO'
GROUP BY e.id_especialidade, e.nome
ORDER BY total DESC;

-- =====================================================================
-- U - UPDATE
-- =====================================================================

-- U1) Atualizar o telefone de um cliente
UPDATE cliente SET telefone = '(21) 94444-0000' WHERE id_cliente = 1;

-- U2) Registrar comparecimento dos itens da reserva 1
UPDATE item_reserva SET status = 'COMPARECEU' WHERE id_reserva = 1;

-- U3) Registrar FALTA e gerar crédito de 50% do valor do item
--     (item 3 = Limpeza de pele da Joana; o item da Paula já está no 02_dados.sql)
UPDATE item_reserva SET status = 'FALTOU' WHERE id_item = 3;

INSERT INTO credito (id_cliente, id_item, valor, data)
SELECT r.id_cliente, i.id_item, i.valor / 2, CURDATE()
FROM item_reserva i
JOIN reserva r ON r.id_reserva = i.id_reserva
WHERE i.id_item = 3 AND i.status = 'FALTOU';

-- U4) Usar o crédito da Paula (C2): liga o crédito ao pagamento e marca como utilizado
UPDATE credito
SET id_pagamento    = @novo_pagamento,
    valor_utilizado = valor,
    status          = 'UTILIZADO'
WHERE id_cliente = 3 AND id_item = 5 AND status = 'DISPONIVEL';

-- U5) Recalcular o valor_total (campo derivado) de todas as reservas
UPDATE reserva r
SET r.valor_total = (SELECT COALESCE(SUM(i.valor), 0)
                     FROM item_reserva i
                     WHERE i.id_reserva = r.id_reserva
                       AND i.status <> 'CANCELADO');

-- U6) Atender o primeiro da fila (cliente ocupa o horário que vagou)
UPDATE fila_espera SET status = 'ATENDIDO' WHERE id_fila = 1;

-- U7) Marcar reserva como concluída
UPDATE reserva SET status_geral = 'CONCLUIDA' WHERE id_reserva = 1;

-- =====================================================================
-- D - DELETE
-- =====================================================================

-- D1) Cliente desistiu da fila: remove o registro
DELETE FROM fila_espera WHERE id_fila = 2;

-- D2) Remover o cliente cadastrado em C1 (não tem reservas, então pode)
DELETE FROM cliente WHERE email = 'luciana@email.com';

-- D3) Excluir uma reserva sem pagamento nem crédito. Seus itens somem junto
--     (ON DELETE CASCADE). Cria e apaga uma reserva de teste:
INSERT INTO reserva (id_cliente, valor_total) VALUES (2, 40.00);
SET @teste = LAST_INSERT_ID();
INSERT INTO item_reserva (id_reserva, id_servico, id_profissional, id_disponibilidade,
                          id_pacote, data, horario_inicio, horario_fim, valor)
VALUES (@teste, 3, 2, 3, NULL, '2026-12-14', '09:00', '09:45', 40.00);
DELETE FROM reserva WHERE id_reserva = @teste;

-- D4) ATENÇÃO: este comando FALHA de propósito (integridade referencial).
--     A Maria tem reservas e pagamentos, então o banco bloqueia a exclusão (FK).
-- DELETE FROM cliente WHERE id_cliente = 1;
-- Para "excluir" na prática, prefira CANCELAR:
UPDATE reserva SET status_geral = 'CANCELADA' WHERE id_reserva = 2;
UPDATE item_reserva SET status = 'CANCELADO' WHERE id_reserva = 2 AND status = 'CONFIRMADO';
