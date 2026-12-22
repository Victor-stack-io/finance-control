-- Auditoria somente leitura: não cria, altera ou exclui dados.
-- Execute no SQL Editor do Supabase para verificar se os objetos esperados existem.
select '01 - schema base' as etapa, 'public.fin_workspaces' as objeto, to_regclass('public.fin_workspaces') is not null as presente
union all select '01 - schema base','public.fin_members',to_regclass('public.fin_members') is not null
union all select '01 - schema base','public.fin_categories',to_regclass('public.fin_categories') is not null
union all select '01 - schema base','public.fin_entries',to_regclass('public.fin_entries') is not null
union all select '04 - premium','public.fin_recurring',to_regclass('public.fin_recurring') is not null
union all select '04 - premium','public.fin_budgets',to_regclass('public.fin_budgets') is not null
union all select '04 - premium','public.fin_goals',to_regclass('public.fin_goals') is not null
union all select '06 - cartões','public.fin_card_statements',to_regclass('public.fin_card_statements') is not null
union all select '06 - cartões','public.fin_card_items',to_regclass('public.fin_card_items') is not null
union all select '08 - bancos e cartões','public.fin_banks',to_regclass('public.fin_banks') is not null
union all select '08 - bancos e cartões','public.fin_credit_cards',to_regclass('public.fin_credit_cards') is not null
union all select '10 - análise de cartões','public.fin_card_categories',to_regclass('public.fin_card_categories') is not null
union all select '10 - análise de cartões','public.fin_card_rules',to_regclass('public.fin_card_rules') is not null
union all select '10 - análise de cartões','public.fin_card_limits',to_regclass('public.fin_card_limits') is not null
union all select '11 - conciliação','fin_save_card_statement_v6',to_regprocedure('public.fin_save_card_statement_v6(uuid,uuid,date,bigint,text,jsonb,uuid,bigint,jsonb)') is not null
order by 1,2;
