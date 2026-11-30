# Sistema de Gestão de Salão de Beleza e Centro de Estética — Banco de Dados

## Sobre o projeto

Projeto de banco de dados relacional desenvolvido para representar o funcionamento de um salão de beleza e centro de estética, contemplando o gerenciamento de clientes, profissionais, especialidades, serviços, pacotes, reservas, pagamentos, créditos e fila de espera.

Desenvolvido como atividade acadêmica da disciplina de Banco de Dados, com foco em modelagem de dados, relacionamentos entre entidades, integridade referencial e operações SQL.

## Modelagem do banco de dados

O desenvolvimento foi dividido em duas etapas:

- **Modelo lógico:** representação das entidades, atributos, relacionamentos e cardinalidades do sistema.
- **Modelo físico:** implementação da estrutura do banco de dados, com tabelas, chaves primárias, chaves estrangeiras e restrições de integridade.

Os arquivos de modelagem estão disponíveis na pasta `modelagem/`.

## Funcionalidades modeladas

- Cadastro de clientes.
- Cadastro de profissionais e suas especialidades.
- Cadastro de serviços e pacotes.
- Gerenciamento da disponibilidade dos profissionais.
- Agendamento de reservas e serviços.
- Registro de pagamentos.
- Gerenciamento de créditos decorrentes de faltas.
- Fila de espera para serviços.

## Estrutura do banco de dados

O banco de dados possui 13 tabelas:

| Tabela | Finalidade |
|---|---|
| `cliente` | Armazena os dados dos clientes. |
| `especialidade` | Registra as especialidades profissionais. |
| `profissional` | Armazena os dados dos profissionais. |
| `pacote` | Registra os pacotes de serviços. |
| `servico` | Armazena os serviços oferecidos. |
| `profissional_especialidade` | Relaciona profissionais e especialidades. |
| `pacote_servico` | Relaciona pacotes e serviços. |
| `disponibilidade` | Registra os horários disponíveis dos profissionais. |
| `reserva` | Armazena as reservas realizadas. |
| `item_reserva` | Registra os serviços vinculados a cada reserva. |
| `pagamento` | Armazena os pagamentos das reservas. |
| `credito` | Registra créditos disponíveis para os clientes. |
| `fila_espera` | Gerencia clientes aguardando disponibilidade. |

## Tecnologias utilizadas

- SQL
- MySQL
- phpMyAdmin

## Organização dos arquivos

```