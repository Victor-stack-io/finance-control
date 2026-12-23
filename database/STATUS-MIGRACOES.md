# Estado das migrações do Finance Control

**Estado da execução no Supabase: NÃO VERIFICADO.** O repositório contém os scripts abaixo, mas o GitHub não informa se foram executados no banco remoto. Não marque uma etapa como aplicada sem conferir o projeto Supabase correto.

## Sequência prevista

| Ordem | Script | Verificação |
|---|---|---|
| 1 | `01-schema.sql` | Tabelas base e políticas RLS |
| 2 | `02-provision.sql` | 3 workspaces, 4 vínculos de membros e categorias iniciais |
| 3 | `03-test-rls.sql` | Teste de isolamento entre usuários e workspace familiar |
| 4 | `04-premium.sql` | Recorrências, orçamentos e metas |
| 5 | `05-test-premium.sql` | Testes transacionais premium |
| 6 | `06-credit-cards.sql` | Faturas e itens de cartão |
| 7 | `08-banks-and-cards.sql` | Cadastro de bancos e cartões (altera a função de faturas para receber cartão UUID) |
| 8 | `07-test-credit-cards.sql` | Testes da gravação de faturas no modelo com cartão UUID |
| 9 | `09-test-banks-and-cards.sql` | Testes de múltiplos bancos/cartões |
| 10 | `10-card-analytics.sql` | Categorias, regras e limites de cartões |
| 11 | `11-card-reconciliation.sql` | Saldo anterior e conciliação V6 |
| 12 | `12-test-card-reconciliation.sql` | Testes da conciliação V6 |

Execute somente scripts que ainda não foram aplicados, na ordem indicada e após backup adequado. Não reexecute scripts de instalação única ou migrações não idempotentes sem revisão.

## Compatibilidade do teste de cartões\n\nO arquivo `07-test-credit-cards.sql` deve ser executado **após** a migração `08-banks-and-cards.sql`, pois essa migração substitui o parâmetro textual do cartão pelo ID UUID de `fin_credit_cards`. O arquivo `09-test-banks-and-cards.sql` verifica bancos/cartões e o arquivo `12-test-card-reconciliation.sql` verifica a função V6.\n\n## Como conferir

1. Confirme que está no projeto Supabase correto (nome e Project ID).
2. Execute `00-audit-migrations.sql`. Ele é somente leitura e mostra se os objetos principais existem.
3. Se algum objeto estiver ausente, compare o banco com o script correspondente antes de executar a migração.
4. Execute os testes SQL na sequência e registre o resultado e a data da validação.

A consulta verifica a presença dos objetos, não o histórico exato de execução. Para um histórico auditável daqui para frente, mantenha um registro de migrações executadas com data, commit e resultado.

## Limite desta auditoria

A conexão GitHub permite inspecionar o código versionado, mas não fornece acesso ao SQL Editor nem ao histórico de execução do Supabase. Portanto, o estado remoto continua pendente de confirmação.
