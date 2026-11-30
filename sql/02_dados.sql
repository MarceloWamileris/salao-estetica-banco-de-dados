-- =====================================================================
-- DADOS DE EXEMPLO (rode depois de 01_modelo_fisico.sql)
-- Datas: 2026-12-07 é uma segunda-feira.
-- =====================================================================
USE salao_estetica;

INSERT INTO cliente (nome, telefone, email) VALUES
 ('Maria Silva',     '(21) 99999-1111', 'maria@email.com'),
 ('Joana Pereira',   '(21) 98888-2222', 'joana@email.com'),
 ('Paula Costa',     '(21) 97777-3333', 'paula@email.com'),
 ('Fernanda Alves',  '(21) 96666-4444', 'fernanda@email.com');

INSERT INTO especialidade (nome, unidade) VALUES
 ('Cabelo',            'SALAO'),
 ('Unhas',             'SALAO'),
 ('Estética Facial',   'ESTETICA'),
 ('Estética Corporal', 'ESTETICA');

INSERT INTO profissional (nome) VALUES
 ('Ana Souza'), ('Bia Lima'), ('Carla Mendes'), ('Dani Rocha');

INSERT INTO profissional_especialidade (id_profissional, id_especialidade) VALUES
 (1,1), (2,2), (3,3), (3,4), (4,4);

INSERT INTO servico (id_especialidade, nome, valor, duracao_minutos) VALUES
 (1, 'Corte feminino',       80.00,  60),   -- 1
 (1, 'Escova',               60.00,  45),   -- 2
 (2, 'Manicure',             40.00,  45),   -- 3
 (2, 'Pedicure',             50.00,  60),   -- 4
 (3, 'Limpeza de pele',     120.00,  60),   -- 5
 (4, 'Massagem relaxante',  150.00,  60),   -- 6
 (4, 'Drenagem linfática',  130.00,  50);   -- 7

INSERT INTO pacote (nome, valor) VALUES
 ('Dia de Spa',    240.00),   -- 1
 ('Dia da Noiva',  200.00);   -- 2

INSERT INTO pacote_servico (id_pacote, id_servico) VALUES
 (1,5), (1,6),
 (2,1), (2,2), (2,3), (2,4);

INSERT INTO disponibilidade (id_profissional, dia_semana, hora_inicio, hora_fim) VALUES
 (1,'SEG','09:00','18:00'),   -- 1 Ana
 (1,'TER','09:00','18:00'),   -- 2 Ana
 (2,'SEG','09:00','18:00'),   -- 3 Bia
 (3,'SEG','09:00','17:00'),   -- 4 Carla
 (4,'SEG','10:00','18:00'),   -- 5 Dani
 (4,'TER','10:00','18:00');   -- 6 Dani

-- Reserva 1: Maria, dois serviços avulsos no mesmo dia
INSERT INTO reserva (id_cliente, valor_total) VALUES (1, 120.00);
INSERT INTO item_reserva (id_reserva, id_servico, id_profissional, id_disponibilidade,
                          id_pacote, data, horario_inicio, horario_fim, valor) VALUES
 (1, 1, 1, 1, NULL, '2026-12-07', '14:00', '15:00',  80.00),
 (1, 3, 2, 3, NULL, '2026-12-07', '15:00', '15:45',  40.00);

-- Reserva 2: Joana, pacote "Dia de Spa"
INSERT INTO reserva (id_cliente, valor_total) VALUES (2, 240.00);
INSERT INTO item_reserva (id_reserva, id_servico, id_profissional, id_disponibilidade,
                          id_pacote, data, horario_inicio, horario_fim, valor) VALUES
 (2, 5, 3, 4, 1, '2026-12-07', '10:00', '11:00', 100.00),
 (2, 6, 4, 5, 1, '2026-12-07', '11:00', '12:00', 140.00);

-- Reserva 3: Paula, faltou ao serviço (gera crédito de 50%)
INSERT INTO reserva (id_cliente, valor_total, status_geral) VALUES (3, 150.00, 'CONCLUIDA');
INSERT INTO item_reserva (id_reserva, id_servico, id_profissional, id_disponibilidade,
                          id_pacote, data, horario_inicio, horario_fim, valor, status) VALUES
 (3, 6, 4, 5, NULL, '2026-12-07', '14:00', '15:00', 150.00, 'FALTOU');

INSERT INTO pagamento (id_reserva, valor_pago, credito_utilizado, bandeira_cartao,
                       final_cartao, num_parcelas) VALUES
 (1, 120.00, 0, 'Visa',       '4242', 2),
 (2, 240.00, 0, 'Mastercard', '1111', 1),
 (3, 150.00, 0, 'Visa',       '9876', 1);

-- Crédito: metade (75,00) do item que faltou (id_item = 5)
INSERT INTO credito (id_cliente, id_item, valor, data) VALUES (3, 5, 75.00, '2026-12-07');

-- Fila de espera: cliente sem reserva aguardando um corte
INSERT INTO fila_espera (id_cliente, id_servico, data, horario_entrada) VALUES
 (4, 1, '2026-12-07', '13:40');
