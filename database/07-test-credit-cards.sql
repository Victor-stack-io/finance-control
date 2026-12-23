-- Homologação da rotina base de faturas após 08-banks-and-cards.sql.
-- Compatível com o esquema atual (cartão identificado por UUID).
-- O teste V6 completo permanece em 12-test-card-reconciliation.sql.
-- Usa dados sintéticos em uma transação e reverte tudo no ROLLBACK final.
begin;
select set_config('fin.test_a',(select m.user_id::text from public.fin_members m join public.fin_workspaces w on w.id=m.workspace_id where w.slug='pessoal-a'),true);
select set_config('fin.test_b',(select m.user_id::text from public.fin_members m join public.fin_workspaces w on w.id=m.workspace_id where w.slug='pessoal-b'),true);
select set_config('fin.test_wa',(select id::text from public.fin_workspaces where slug='pessoal-a'),true);
select set_config('fin.test_wb',(select id::text from public.fin_workspaces where slug='pessoal-b'),true);
set local role authenticated;
select set_config('request.jwt.claim.sub',current_setting('fin.test_a'),true);
do $$
declare
 wa uuid:=current_setting('fin.test_wa')::uuid;
 wb uuid:=current_setting('fin.test_wb')::uuid;
 v_bank uuid;
 v_card uuid;
 v_other_card uuid;
 v_id uuid;
 v_existing uuid;
 v_cat uuid;
 d date:=current_date;
 n text:='Teste-'||gen_random_uuid()::text;
 items jsonb;
 h text:=replace(gen_random_uuid()::text,'-','')||replace(gen_random_uuid()::text,'-','');
begin
 insert into public.fin_banks(workspace_id,name) values(wa,n) returning id into v_bank;
 insert into public.fin_credit_cards(workspace_id,bank_id,name) values(wa,v_bank,'Principal') returning id into v_card;
 insert into public.fin_credit_cards(workspace_id,bank_id,name) values(wa,v_bank,'Alternativo') returning id into v_other_card;

 items:=jsonb_build_array(
  jsonb_build_object('purchase_date',d,'description','Compra teste','category','Transporte','amount_cents',15000),
  jsonb_build_object('purchase_date',d,'description','Estorno teste','category','Crédito','amount_cents',-2000)
 );

 -- Grava fatura e confere o lançamento consolidado e os itens detalhados.
 select s.id into strict v_id
 from public.fin_save_card_statement(wa,v_card,d,13000::bigint,h,items,null::uuid) s;
 if (select count(*) from public.fin_entries where id=v_id and amount_cents=13000 and status='pending')<>1
    or (select sum(amount_cents) from public.fin_card_items where statement_id=v_id)<>13000 then
  raise exception 'Fatura inconsistente';
 end if;

 -- Mesmo cartão e vencimento não podem ser importados duas vezes.
 begin
  perform public.fin_save_card_statement(wa,v_card,d,13000::bigint,null::text,items,null::uuid);
  raise exception 'Duplicidade de fatura permitida';
 exception when unique_violation then null;
 end;

 -- O hash não pode ser reutilizado em outro cartão ou ciclo.
 begin
  perform public.fin_save_card_statement(wa,v_other_card,d+1,13000::bigint,h,items,null::uuid);
  raise exception 'Arquivo duplicado permitido';
 exception when unique_violation then null;
 end;

 -- Total divergente dos itens deve ser rejeitado.
 begin
  perform public.fin_save_card_statement(wa,v_card,d+2,13001::bigint,null::text,items,null::uuid);
  raise exception 'Total divergente permitido';
 exception when raise_exception then
  if sqlerrm<>'Itens inválidos ou total divergente' then raise; end if;
 end;

 -- A fatura não pode ter o valor editado diretamente pelo lançamento consolidado.
 begin
  update public.fin_entries set amount_cents=1 where id=v_id;
  raise exception 'Alteração indevida permitida';
 exception when raise_exception then
  if sqlerrm not like 'Fatura vinculada:%' then raise; end if;
 end;

 -- Alterar somente o status de pagamento deve continuar permitido.
 update public.fin_entries set status='paid',paid_date=d where id=v_id;
 if not exists(select 1 from public.fin_entries where id=v_id and status='paid') then
  raise exception 'Pagamento não gravado';
 end if;

 -- Permite vincular um lançamento existente sem duplicar a despesa.
 insert into public.fin_categories(workspace_id,name,kind)
 values(wa,n,'expense') returning id into v_cat;
 insert into public.fin_entries(workspace_id,category_id,kind,description,amount_cents,due_date,status)
 values(wa,v_cat,'expense',n,13000,d+3,'pending') returning id into v_existing;
 perform public.fin_save_card_statement(wa,v_card,d+3,13000::bigint,null::text,items,v_existing);
 if not exists(select 1 from public.fin_card_statements where id=v_existing) then
  raise exception 'Lançamento anterior não vinculado';
 end if;

 -- Excluir o lançamento deve remover detalhes vinculados em cascata.
 delete from public.fin_entries where id=v_existing;
 if exists(select 1 from public.fin_card_statements where id=v_existing)
    or exists(select 1 from public.fin_card_items where statement_id=v_existing) then
  raise exception 'Exclusão inconsistente';
 end if;

 perform set_config('fin.test_card',v_id::text,true);
end $$;
select set_config('request.jwt.claim.sub',current_setting('fin.test_b'),true);
do $$
begin
 if exists(select 1 from public.fin_card_statements where id=current_setting('fin.test_card')::uuid)
    or exists(select 1 from public.fin_card_items where statement_id=current_setting('fin.test_card')::uuid) then
  raise exception 'RLS: B visualiza fatura pessoal de A';
 end if;
 -- O usuário B não pode gravar no workspace pessoal de A.
 begin
  perform public.fin_save_card_statement(
   current_setting('fin.test_wa')::uuid,
   (select c.id from public.fin_credit_cards c join public.fin_banks b on b.id=c.bank_id where c.workspace_id=current_setting('fin.test_wa')::uuid order by c.name limit 1),
   current_date+4,13000::bigint,null::text,
   jsonb_build_array(jsonb_build_object('purchase_date',current_date,'description','Teste','category','Outros','amount_cents',13000)),
   null::uuid
  );
  raise exception 'Acesso indevido permitido';
 exception when insufficient_privilege then null;
 end;
end $$;
reset role;
rollback;
