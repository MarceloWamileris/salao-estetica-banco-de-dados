-- =====================================================================
-- MODELO FÍSICO - Sistema de reservas de serviços (salão + estética)
-- SGBD: MySQL / MariaDB (phpMyAdmin)
-- Ordem: 1) este arquivo  2) 02_dados.sql  3) 03_crud.sql
-- =====================================================================

DROP DATABASE IF EXISTS salao_estetica;
CREATE DATABASE salao_estetica
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE salao_estetica;

-- ---------------------------------------------------------------------
-- 1) Tabelas independentes (não possuem FK)
-- ---------------------------------------------------------------------

CREATE TABLE cliente (
  id_cliente INT          NOT NULL AUTO_INCREMENT,
  nome       VARCHAR(100) NOT NULL,
  telefone   VARCHAR(20),
  email      VARCHAR(100) NOT NULL,
  CONSTRAINT pk_cliente PRIMARY KEY (id_cliente),
  CONSTRAINT uq_cliente_email UNIQUE (email)
) ENGINE=InnoDB;

CREATE TABLE especialidade (
  id_especialidade INT         NOT NULL AUTO_INCREMENT,
  nome             VARCHAR(60) NOT NULL,
  unidade          ENUM('SALAO','ESTETICA') NOT NULL,  -- distingue salão x centro de estética
  CONSTRAINT pk_especialidade PRIMARY KEY (id_especialidade),
  CONSTRAINT uq_especialidade_nome UNIQUE (nome)
) ENGINE=InnoDB;

CREATE TABLE profissional (
  id_profissional INT          NOT NULL AUTO_INCREMENT,
  nome            VARCHAR(100) NOT NULL,
  CONSTRAINT pk_profissional PRIMARY KEY (id_profissional)
) ENGINE=InnoDB;

CREATE TABLE pacote (
  id_pacote INT           NOT NULL AUTO_INCREMENT,
  nome      VARCHAR(80)   NOT NULL,
  valor     DECIMAL(10,2) NOT NULL,
  CONSTRAINT pk_pacote PRIMARY KEY (id_pacote),
  CONSTRAINT uq_pacote_nome UNIQUE (nome),
  CONSTRAINT ck_pacote_valor CHECK (valor > 0)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2) Serviço, disponibilidade e tabelas associativas (N:N)
-- ---------------------------------------------------------------------

CREATE TABLE servico (
  id_servico       INT           NOT NULL AUTO_INCREMENT,
  id_especialidade INT           NOT NULL,
  nome             VARCHAR(80)   NOT NULL,
  valor            DECIMAL(10,2) NOT NULL,
  duracao_minutos  INT           NOT NULL,   -- duração fixa de cada serviço
  CONSTRAINT pk_servico PRIMARY KEY (id_servico),
  CONSTRAINT fk_servico_especialidade FOREIGN KEY (id_especialidade)
    REFERENCES especialidade (id_especialidade),
  CONSTRAINT ck_servico_valor   CHECK (valor > 0),
  CONSTRAINT ck_servico_duracao CHECK (duracao_minutos > 0)
) ENGINE=InnoDB;

CREATE TABLE profissional_especialidade (
  id_profissional  INT NOT NULL,
  id_especialidade INT NOT NULL,
  CONSTRAINT pk_prof_esp PRIMARY KEY (id_profissional, id_especialidade),
  CONSTRAINT fk_pe_profissional  FOREIGN KEY (id_profissional)
    REFERENCES profissional (id_profissional),
  CONSTRAINT fk_pe_especialidade FOREIGN KEY (id_especialidade)
    REFERENCES especialidade (id_especialidade)
) ENGINE=InnoDB;

CREATE TABLE pacote_servico (
  id_pacote  INT NOT NULL,
  id_servico INT NOT NULL,
  CONSTRAINT pk_pacote_servico PRIMARY KEY (id_pacote, id_servico),
  CONSTRAINT fk_ps_pacote  FOREIGN KEY (id_pacote)
    REFERENCES pacote (id_pacote) ON DELETE CASCADE,
  CONSTRAINT fk_ps_servico FOREIGN KEY (id_servico)
    REFERENCES servico (id_servico)
) ENGINE=InnoDB;

CREATE TABLE disponibilidade (
  id_disponibilidade INT NOT NULL AUTO_INCREMENT,
  id_profissional    INT NOT NULL,
  dia_semana ENUM('SEG','TER','QUA','QUI','SEX','SAB','DOM') NOT NULL,
  hora_inicio TIME NOT NULL,
  hora_fim    TIME NOT NULL,
  CONSTRAINT pk_disponibilidade PRIMARY KEY (id_disponibilidade),
  CONSTRAINT fk_disp_profissional FOREIGN KEY (id_profissional)
    REFERENCES profissional (id_profissional),
  CONSTRAINT uq_disp UNIQUE (id_profissional, dia_semana, hora_inicio),
  CONSTRAINT ck_disp_horas CHECK (hora_fim > hora_inicio)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 3) Reserva, itens, pagamento, crédito e fila
-- ---------------------------------------------------------------------

CREATE TABLE reserva (
  id_reserva   INT           NOT NULL AUTO_INCREMENT,
  id_cliente   INT           NOT NULL,
  data_criacao DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  valor_total  DECIMAL(10,2) NOT NULL DEFAULT 0,   -- derivado: soma dos itens
  status_geral ENUM('CONFIRMADA','CONCLUIDA','CANCELADA') NOT NULL DEFAULT 'CONFIRMADA',
  CONSTRAINT pk_reserva PRIMARY KEY (id_reserva),
  CONSTRAINT fk_reserva_cliente FOREIGN KEY (id_cliente)
    REFERENCES cliente (id_cliente),
  CONSTRAINT ck_reserva_total CHECK (valor_total >= 0)
) ENGINE=InnoDB;

CREATE TABLE item_reserva (
  id_item            INT           NOT NULL AUTO_INCREMENT,
  id_reserva         INT           NOT NULL,
  id_servico         INT           NOT NULL,
  id_profissional    INT           NOT NULL,
  id_disponibilidade INT           NOT NULL,
  id_pacote          INT               NULL,   -- opcional (0..1)
  data               DATE          NOT NULL,
  horario_inicio     TIME          NOT NULL,
  horario_fim        TIME          NOT NULL,
  valor              DECIMAL(10,2) NOT NULL,
  status ENUM('CONFIRMADO','COMPARECEU','FALTOU','CANCELADO')
         NOT NULL DEFAULT 'CONFIRMADO',
  CONSTRAINT pk_item_reserva PRIMARY KEY (id_item),
  CONSTRAINT fk_item_reserva FOREIGN KEY (id_reserva)
    REFERENCES reserva (id_reserva) ON DELETE CASCADE,
  CONSTRAINT fk_item_servico FOREIGN KEY (id_servico)
    REFERENCES servico (id_servico),
  CONSTRAINT fk_item_profissional FOREIGN KEY (id_profissional)
    REFERENCES profissional (id_profissional),
  CONSTRAINT fk_item_disp FOREIGN KEY (id_disponibilidade)
    REFERENCES disponibilidade (id_disponibilidade),
  CONSTRAINT fk_item_pacote FOREIGN KEY (id_pacote)
    REFERENCES pacote (id_pacote),
  -- impede o mesmo profissional em dois itens no mesmo horário de início
  CONSTRAINT uq_item_prof_horario UNIQUE (id_profissional, data, horario_inicio),
  CONSTRAINT ck_item_horario CHECK (horario_fim > horario_inicio),
  CONSTRAINT ck_item_valor   CHECK (valor >= 0)
) ENGINE=InnoDB;

CREATE TABLE pagamento (
  id_pagamento      INT           NOT NULL AUTO_INCREMENT,
  id_reserva        INT           NOT NULL,
  valor_pago        DECIMAL(10,2) NOT NULL,            -- valor cobrado no cartão
  credito_utilizado DECIMAL(10,2) NOT NULL DEFAULT 0,  -- parte abatida com crédito
  data_pagamento    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  bandeira_cartao   VARCHAR(20)   NOT NULL,
  final_cartao      CHAR(4)       NOT NULL,            -- só os 4 últimos dígitos
  num_parcelas      TINYINT       NOT NULL DEFAULT 1,
  CONSTRAINT pk_pagamento PRIMARY KEY (id_pagamento),
  CONSTRAINT fk_pagamento_reserva FOREIGN KEY (id_reserva)
    REFERENCES reserva (id_reserva),
  CONSTRAINT ck_pag_valores CHECK (valor_pago >= 0 AND credito_utilizado >= 0),
  CONSTRAINT ck_pag_parcelas CHECK (num_parcelas >= 1)
) ENGINE=InnoDB;

CREATE TABLE credito (
  id_credito      INT           NOT NULL AUTO_INCREMENT,
  id_cliente      INT           NOT NULL,
  id_item         INT           NOT NULL,   -- item que faltou e gerou o crédito
  id_pagamento    INT               NULL,   -- preenchido quando o crédito é usado
  valor           DECIMAL(10,2) NOT NULL,
  valor_utilizado DECIMAL(10,2) NOT NULL DEFAULT 0,
  data            DATE          NOT NULL,
  status ENUM('DISPONIVEL','UTILIZADO','EXPIRADO') NOT NULL DEFAULT 'DISPONIVEL',
  CONSTRAINT pk_credito PRIMARY KEY (id_credito),
  CONSTRAINT fk_credito_cliente FOREIGN KEY (id_cliente)
    REFERENCES cliente (id_cliente),
  CONSTRAINT fk_credito_item FOREIGN KEY (id_item)
    REFERENCES item_reserva (id_item),
  CONSTRAINT fk_credito_pagamento FOREIGN KEY (id_pagamento)
    REFERENCES pagamento (id_pagamento),
  CONSTRAINT uq_credito_item UNIQUE (id_item),   -- 1 falta gera no máx. 1 crédito
  CONSTRAINT ck_credito_valor CHECK (valor > 0 AND valor_utilizado >= 0
                                     AND valor_utilizado <= valor)
) ENGINE=InnoDB;

CREATE TABLE fila_espera (
  id_fila         INT  NOT NULL AUTO_INCREMENT,
  id_cliente      INT  NOT NULL,
  id_servico      INT  NOT NULL,
  data            DATE NOT NULL,
  horario_entrada TIME NOT NULL,   -- a ordem da fila vem de data + horario_entrada
  status ENUM('AGUARDANDO','ATENDIDO','DESISTIU') NOT NULL DEFAULT 'AGUARDANDO',
  CONSTRAINT pk_fila_espera PRIMARY KEY (id_fila),
  CONSTRAINT fk_fila_cliente FOREIGN KEY (id_cliente)
    REFERENCES cliente (id_cliente),
  CONSTRAINT fk_fila_servico FOREIGN KEY (id_servico)
    REFERENCES servico (id_servico)
) ENGINE=InnoDB;
