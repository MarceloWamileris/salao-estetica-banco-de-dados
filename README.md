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

```text
salao-estetica-banco-de-dados/
│
├── README.md
│
├── modelagem/
│   └── modelo_logico.pdf
│
└── sql/
    ├── 01_modelo_fisico.sql
    ├── 02_dados.sql
    └── 03_crud.sql
```

## Scripts SQL

| Arquivo | Descrição |
|---|---|
| `01_modelo_fisico.sql` | Criação do banco de dados, tabelas, chaves primárias, chaves estrangeiras e restrições. |
| `02_dados.sql` | Inserção de dados de exemplo para testes e demonstração. |
| `03_crud.sql` | Exemplos de operações CREATE, READ, UPDATE e DELETE. |

## Como executar

1. Abra o phpMyAdmin ou outro cliente compatível com MySQL.
2. Execute `01_modelo_fisico.sql` para criar o banco de dados e suas tabelas.
3. Execute `02_dados.sql` para inserir os dados de exemplo.
4. Execute `03_crud.sql` para testar as operações de manipulação e consulta.

**Atenção:** o script de criação contém `DROP DATABASE IF EXISTS`. Portanto, sua execução recria o banco e apaga os dados anteriormente armazenados nele.

## Objetivo acadêmico

Aplicar conceitos de modelagem e implementação de bancos de dados relacionais, relacionamentos entre entidades, integridade referencial, consultas SQL e manipulação de dados por meio das operações CRUD.