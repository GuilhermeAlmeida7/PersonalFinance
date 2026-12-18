# Banco de dados do PersonalFinance

Este diretório contém a estrutura relacional inicial do PersonalFinance para PostgreSQL. Os scripts criam somente o esquema; não inserem dados e não devem ser executados automaticamente em ambientes reais.

## Entidades

- `users`: usuários e credenciais representadas somente pelo hash da senha.
- `accounts`: contas correntes, poupanças, carteiras digitais e dinheiro em espécie.
- `categories`: classificação de receitas e despesas por usuário.
- `credit_cards`: cartões, limites e dias de fechamento e vencimento, sem dados bancários sensíveis.
- `invoices`: ciclos de faturamento e a transação que representa o pagamento integral.
- `transactions`: receitas e despesas vinculadas a uma conta ou compras vinculadas a um cartão.
- `budgets`: limites mensais de gasto por categoria.
- `financial_goals`: metas e valores acumulados informados manualmente.
- `investments`: posição simplificada de investimentos informada manualmente.

## Relacionamentos

```mermaid
erDiagram
    USERS ||--o{ ACCOUNTS : owns
    USERS ||--o{ CATEGORIES : defines
    USERS ||--o{ TRANSACTIONS : records
    USERS ||--o{ CREDIT_CARDS : owns
    USERS ||--o{ BUDGETS : plans
    USERS ||--o{ FINANCIAL_GOALS : sets
    USERS ||--o{ INVESTMENTS : tracks
    ACCOUNTS ||--o{ TRANSACTIONS : receives
    ACCOUNTS o|--o{ CREDIT_CARDS : pays
    ACCOUNTS o|--o{ INVESTMENTS : holds
    CATEGORIES ||--o{ TRANSACTIONS : classifies
    CATEGORIES ||--o{ BUDGETS : limits
    CREDIT_CARDS ||--o{ INVOICES : generates
    CREDIT_CARDS ||--o{ TRANSACTIONS : charges
    INVOICES o|--o{ TRANSACTIONS : groups
    TRANSACTIONS o|--o| INVOICES : pays
```

Uma transação comum possui uma conta e não possui cartão ou fatura. Uma compra no cartão possui cartão, não possui conta diretamente e pode pertencer a uma fatura. Uma fatura pode apontar para no máximo uma transação de pagamento, e uma transação pode pagar no máximo uma fatura.

## Criação e ordem de execução

Crie um banco vazio com codificação UTF-8 (por exemplo, com um usuário PostgreSQL que possua permissão para criar bancos):

```bash
createdb --host=localhost --username=SEU_USUARIO --encoding=UTF8 personal_finance
```

Depois execute os arquivos, na mesma conexão ou em conexões sucessivas, nesta ordem:

1. `001_create_users.sql`
2. `002_create_accounts.sql`
3. `003_create_categories.sql`
4. `004_create_credit_cards.sql`
5. `005_create_invoices.sql`
6. `006_create_transactions.sql`
7. `007_create_budgets.sql`
8. `008_create_financial_goals.sql`
9. `009_create_investments.sql`
10. `010_add_remaining_constraints.sql`

Exemplo somente para um ambiente local de desenvolvimento, após criar o banco e substituir os valores:

```bash
psql --host=localhost --username=SEU_USUARIO --dbname=personal_finance --file=database/001_create_users.sql
```

Repita o comando para os demais arquivos na ordem indicada. `gen_random_uuid()` está disponível nativamente nas versões atuais do PostgreSQL. Em versões antigas que não o ofereçam, o administrador deverá habilitar a extensão `pgcrypto` antes de executar os scripts.

## Decisões técnicas

- UUIDs são gerados por `gen_random_uuid()` e valores monetários usam `NUMERIC(18,2)`.
- O e-mail tem unicidade sem distinção entre maiúsculas e minúsculas por um índice único em `LOWER(email)`, sem depender da extensão `citext`.
- Categorias também são comparadas por nome sem distinção de caixa dentro do mesmo usuário e tipo.
- As FKs compostas `(entidade_id, user_id)` impedem referências a contas, categorias e cartões de outro usuário. A FK `(invoice_id, credit_card_id)` impede associar uma compra à fatura de outro cartão.
- `RESTRICT` evita exclusões acidentais de históricos. Não há exclusões em cascata.
- O saldo atual, total de fatura, consumo de orçamento, rentabilidade e percentual das metas não são armazenados porque são valores calculados.
- Índices cobrem FKs e consultas esperadas por usuário, data, conta, categoria, cartão e fatura. Índices já atendidos pelo prefixo de uma constraint `UNIQUE` não foram duplicados.
- A FK de pagamento da fatura é adicionada no último script para resolver a dependência circular.
- Tipos e status são textos com `CHECK`, mantendo o esquema simples e permitindo evolução explícita das listas.

## Regras atribuídas ao backend

As operações abaixo devem ocorrer em transações de banco de dados quando envolverem mais de uma gravação:

- normalizar e validar e-mail, nomes e textos, incluindo rejeitar valores vazios ou compostos apenas por espaços;
- manter o tipo da transação coerente com o tipo da categoria;
- permitir orçamento somente para categoria do tipo `expense`;
- ao pagar uma fatura, criar ou selecionar uma transação de despesa vinculada a uma conta do mesmo usuário do cartão, garantir que ela represente exatamente o pagamento integral e atualizar a fatura para `paid` na mesma operação;
- impedir que uma transação de pagamento de fatura seja usada como compra do cartão ou contabilizada novamente como despesa de consumo nos relatórios;
- atribuir compras aos ciclos corretos e impedir intervalos de faturas sobrepostos do mesmo cartão;
- ajustar datas de fechamento e vencimento em meses com menos de 31 dias;
- autorizar toda leitura e alteração pelo usuário autenticado, mesmo nas tabelas cuja integridade entre proprietários já é reforçada por FKs;
- atualizar manualmente os valores de metas e investimentos e calcular os valores derivados.

## Limitações iniciais

- A unicidade de ciclos impede períodos exatamente duplicados, mas períodos parcialmente sobrepostos exigiriam uma exclusion constraint com recursos adicionais; isso fica sob responsabilidade do backend nesta versão.
- Como `invoices` não possui `user_id`, uma constraint declarativa simples não consegue provar que a transação de pagamento pertence ao dono do cartão. A FK garante que a transação existe e a regra completa deve ser validada pelo backend.
- A modelagem contempla apenas pagamento integral de fatura, uma moeda implícita (BRL), valores manuais de investimentos e metas, e não mantém histórico das alterações desses valores.
- Não há parcelamento de compras, transferências modeladas como uma unidade, pagamentos parciais, recorrência, auditoria, soft delete ou integração bancária.
- Alterar uma categoria ou transação já utilizada pode mudar a interpretação histórica; políticas de imutabilidade ou auditoria devem ser definidas na evolução do produto.
