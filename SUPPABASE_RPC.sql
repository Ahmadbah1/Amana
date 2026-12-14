-- ============================================================
-- AMANA — Fonctions RPC métier (Supabase)
-- À exécuter dans Supabase : SQL Editor > New query > Coller tout > Run
-- Ces fonctions existent déjà dans schema.sql ; ce fichier les
-- isole pour une ré-exécution rapide si besoin.
-- ============================================================

-- 1. create_receipt — crée un reçu, gère les articles et le stock
create or replace function create_receipt(
  p_shop uuid,
  p_customer text,
  p_phone text,
  p_method text,
  p_tx text,
  p_status text,
  p_paid_at timestamptz,
  p_items jsonb
)
returns receipts
language plpgsql
security definer
set search_path=public
as $$
declare
  v_org uuid;
  v_no int;
  v_total numeric;
  r receipts;
  v_i jsonb;
  v_p products;
begin
  if auth.uid() is null then raise exception 'auth_required'; end if;
  if not has_perm(p_shop,'create_receipt') then raise exception 'forbidden'; end if;
  if jsonb_typeof(p_items)<>'array' or jsonb_array_length(p_items)=0 then raise exception 'items_required'; end if;
  if jsonb_array_length(p_items)>100 then raise exception 'too_many_items'; end if;
  if exists(select 1 from jsonb_array_elements(p_items) i
            where coalesce(trim(i->>'label'),'')='' or char_length(i->>'label')>200
               or coalesce(i->>'qty','')   !~ '^\d{1,4}(\.\d{1,2})?$'
               or coalesce(i->>'price','') !~ '^\d{1,10}(\.\d{1,2})?$') then
    raise exception 'invalid_item';
  end if;
  if exists(select 1 from jsonb_array_elements(p_items) i where (i->>'qty')::numeric<=0) then
    raise exception 'invalid_item';
  end if;
  if p_method is not null and p_method not in ('mtn','om','cash','bank','card') then raise exception 'invalid_method'; end if;
  if p_status is not null and p_status not in ('ok','pend','chk') then raise exception 'invalid_status'; end if;
  if char_length(coalesce(p_customer,''))>120 or char_length(coalesce(p_phone,''))>40 or char_length(coalesce(p_tx,''))>120 then
    raise exception 'invalid_customer';
  end if;
  select org_id into v_org from shops where id=p_shop;
  if v_org is null then raise exception 'shop_not_found'; end if;
  update shops set next_receipt_no=next_receipt_no+1 where id=p_shop returning next_receipt_no-1 into v_no;
  select coalesce(sum((i->>'qty')::numeric*(i->>'price')::numeric),0) into v_total from jsonb_array_elements(p_items) i;
  if v_total is null or v_total>99999999999999 then raise exception 'total_too_large'; end if;
  insert into receipts(org_id,shop_id,number,created_by,customer_name,customer_phone,method,tx_id,pay_status,paid_at,total)
  values (v_org,p_shop,v_no,auth.uid(),p_customer,p_phone,coalesce(p_method,'mtn'),p_tx,coalesce(p_status,'ok'),coalesce(p_paid_at,now()),v_total)
  returning * into r;
  insert into receipt_items(receipt_id,label,qty,unit_price)
    select r.id,trim(i->>'label'),(i->>'qty')::numeric,(i->>'price')::numeric from jsonb_array_elements(p_items) i;
  insert into audit_log(org_id,shop_id,user_id,action,entity_id,details)
    values (v_org,p_shop,auth.uid(),'receipt.create',r.id,jsonb_build_object('number',v_no,'total',v_total));
  -- Synchronisation du stock : décrémente les produits dont le nom correspond à un article
  for v_i in select * from jsonb_array_elements(p_items) loop
    select * into v_p from products
      where shop_id=p_shop
        and regexp_replace(lower(btrim(name)),'[^0-9a-z]+','','g')
            = regexp_replace(lower(btrim(v_i->>'label')),'[^0-9a-z]+','','g')
      limit 1;
    if v_p.id is not null then
      update products set qty=qty-(v_i->>'qty')::numeric, updated_at=now() where id=v_p.id;
      insert into stock_movements(org_id,shop_id,product_id,product_name,delta,reason,source,ref_id,user_id)
        values (v_org,p_shop,v_p.id,v_p.name,-(v_i->>'qty')::numeric,'vente REC-'||lpad(v_no::text,4,'0'),'receipt',r.id,auth.uid());
    end if;
  end loop;
  return r;
end $$;

-- 2. cancel_receipt — annule un reçu et restaure le stock
create or replace function cancel_receipt(p_id uuid,p_reason text)
returns void
language plpgsql
security definer
set search_path=public
as $$
declare r receipts; v_i record; v_p products;
begin
  select * into r from receipts where id=p_id;
  if not found or not has_perm(r.shop_id,'cancel_receipt') then raise exception 'forbidden'; end if;
  if shop_scope(r.shop_id)<>'all' and r.created_by<>auth.uid() then raise exception 'forbidden'; end if;
  if r.canceled_at is not null then raise exception 'already_canceled'; end if;
  if coalesce(trim(p_reason),'')='' then raise exception 'reason_required'; end if;
  update receipts set canceled_at=now(),canceled_by=auth.uid(),cancel_reason=p_reason where id=p_id;
  insert into audit_log(org_id,shop_id,user_id,action,entity_id,details)
    values (r.org_id,r.shop_id,auth.uid(),'receipt.cancel',p_id,jsonb_build_object('reason',p_reason));
  -- Restauration du stock
  for v_i in select label,qty from receipt_items where receipt_id=r.id loop
    select * into v_p from products
      where shop_id=r.shop_id
        and regexp_replace(lower(btrim(name)),'[^0-9a-z]+','','g')
            = regexp_replace(lower(btrim(v_i.label)),'[^0-9a-z]+','','g')
      limit 1;
    if v_p.id is not null then
      update products set qty=qty+v_i.qty, updated_at=now() where id=v_p.id;
      insert into stock_movements(org_id,shop_id,product_id,product_name,delta,reason,source,ref_id,user_id)
        values (r.org_id,r.shop_id,v_p.id,v_p.name,v_i.qty,'annulation REC-'||lpad(r.number::text,4,'0'),'receipt_cancel',r.id,auth.uid());
    end if;
  end loop;
end $$;

-- 3. set_permissions — définit ou retire les droits d'un employé sur une boutique
create or replace function set_permissions(p_member uuid,p_shop uuid,p_perms jsonb)
returns void
language plpgsql
security definer
set search_path=public
as $$
declare v_org uuid; v jsonb;
begin
  select org_id into v_org from members where id=p_member and role='employee';
  if v_org is null or not is_owner(v_org) or not exists(select 1 from shops where id=p_shop and org_id=v_org) then raise exception 'forbidden'; end if;
  if p_perms is null then
    delete from member_shops where member_id=p_member and shop_id=p_shop;
    insert into audit_log(org_id,shop_id,user_id,action,entity_id,details)
      values (v_org,p_shop,auth.uid(),'permissions.remove',p_member,'{}'::jsonb);
    return;
  end if;
  v:=jsonb_build_object(
    'create_receipt',coalesce((p_perms->>'create_receipt')::boolean,false),
    'view_scope',case when p_perms->>'view_scope'='all' then 'all' else 'own' end,
    'cancel_receipt',coalesce((p_perms->>'cancel_receipt')::boolean,false),
    'export',coalesce((p_perms->>'export')::boolean,false),
    'view_stats',coalesce((p_perms->>'view_stats')::boolean,false),
    'edit_shop',coalesce((p_perms->>'edit_shop')::boolean,false));
  insert into member_shops(member_id,shop_id,permissions) values (p_member,p_shop,v)
    on conflict(member_id,shop_id) do update set permissions=excluded.permissions;
  insert into audit_log(org_id,shop_id,user_id,action,entity_id,details)
    values (v_org,p_shop,auth.uid(),'permissions.set',p_member,v);
end $$;

-- 4. update_member_skills — met à jour les compétences d'un employé
create or replace function update_member_skills(p_member uuid, p_skills text)
returns members
language plpgsql
security definer
set search_path=public
as $$
declare m members; v_skills text; v_ownership boolean;
begin
  if auth.uid() is null then raise exception 'auth_required'; end if;
  select * into m from members where id=p_member;
  if not found then raise exception 'not_found'; end if;
  select exists(select 1 from members x where x.org_id=m.org_id and x.user_id=auth.uid() and x.active=true and x.role='owner') into v_ownership;
  if not v_ownership then raise exception 'forbidden'; end if;
  v_skills := left(btrim(coalesce(p_skills,'')),500);
  update members set skills=v_skills where id=p_member returning * into m;
  insert into audit_log(org_id,shop_id,user_id,action,entity_id,details)
    values (m.org_id,null,auth.uid(),'member.skills',p_member,jsonb_build_object('name',m.display_name,'skills',v_skills));
  return m;
end $$;

-- 5. log_auth_self_service — journalise un changement de mot de passe self-service
create or replace function log_auth_self_service(p_action text, p_member uuid)
returns void
language plpgsql
security definer
set search_path=public
as $$
declare v_user uuid := auth.uid(); v_org uuid;
begin
  if v_user is null then raise exception 'auth_required'; end if;
  if p_action not in ('auth.password') then raise exception 'forbidden'; end if;
  select m.org_id into v_org from members m where m.user_id=v_user and m.active=true and m.id=p_member limit 1;
  if v_org is null then raise exception 'not_found'; end if;
  insert into audit_log(org_id,user_id,action,entity_id,details)
    values (v_org,v_user,p_action,p_member,jsonb_build_object('self_service',true));
end $$;

-- 6. create_product — crée un produit (gérant uniquement)
create or replace function create_product(
  p_shop uuid,p_name text,p_unit text,p_qty numeric,p_min_qty numeric,p_price numeric
)
returns products
language plpgsql
security definer
set search_path=public
as $$
declare v_org uuid; v_name text; v_unit text; v_qty numeric(12,2); v_min numeric(12,2); v_price numeric(14,0); r products;
begin
  if auth.uid() is null then raise exception 'auth_required'; end if;
  v_name := btrim(coalesce(p_name,''));
  if char_length(v_name)=0 or char_length(v_name)>200 then raise exception 'invalid_name'; end if;
  v_unit := left(btrim(coalesce(p_unit,'u')),30); if v_unit='' then v_unit := 'u'; end if;
  v_qty := coalesce(p_qty,0); v_min := coalesce(p_min_qty,0); v_price := coalesce(p_price,0);
  if v_qty is null or v_qty < 0 then raise exception 'invalid_qty'; end if;
  if v_min is null or v_min < 0 then raise exception 'invalid_min_qty'; end if;
  if v_price is null or v_price < 0 then raise exception 'invalid_price'; end if;
  select s.org_id into v_org from shops s join members m on m.org_id=s.org_id
    where s.id=p_shop and m.user_id=auth.uid() and m.active=true and m.role='owner';
  if v_org is null then raise exception 'forbidden'; end if;
  insert into products(org_id,shop_id,name,unit,qty,min_qty,price_fcfa,created_by)
    values (v_org,p_shop,v_name,v_unit,v_qty,v_min,v_price,auth.uid()) returning * into r;
  insert into stock_movements(org_id,shop_id,product_id,product_name,delta,reason,source,user_id)
    values (v_org,p_shop,r.id,v_name,v_qty,'création du produit','manual',auth.uid());
  insert into audit_log(org_id,shop_id,user_id,action,entity_id,details)
    values (v_org,p_shop,auth.uid(),'stock.create',r.id,jsonb_build_object('name',v_name,'qty',v_qty));
  return r;
end $$;

-- 7. update_product — modifie un produit (gérant uniquement)
create or replace function update_product(
  p_id uuid,p_name text,p_unit text,p_min_qty numeric,p_price numeric
)
returns products
language plpgsql
security definer
set search_path=public
as $$
declare cur products; v_org uuid; v_name text; v_unit text; v_min numeric(12,2); v_price numeric(14,0); r products;
begin
  if auth.uid() is null then raise exception 'auth_required'; end if;
  select * into cur from products where id=p_id;
  if cur is null then raise exception 'not_found'; end if;
  select s.org_id into v_org from shops s join members m on m.org_id=s.org_id
    where s.id=cur.shop_id and m.user_id=auth.uid() and m.active=true and m.role='owner';
  if v_org is null then raise exception 'forbidden'; end if;
  v_name := btrim(coalesce(p_name,cur.name));
  if char_length(v_name)=0 or char_length(v_name)>200 then raise exception 'invalid_name'; end if;
  v_unit := left(btrim(coalesce(p_unit,cur.unit)),30); if v_unit='' then v_unit := 'u'; end if;
  v_min := coalesce(p_min_qty,cur.min_qty);
  v_price := coalesce(p_price,cur.price_fcfa);
  if v_min is null or v_min < 0 then raise exception 'invalid_min_qty'; end if;
  if v_price is null or v_price < 0 then raise exception 'invalid_price'; end if;
  update products set name=v_name,unit=v_unit,min_qty=v_min,price_fcfa=v_price,updated_at=now() where id=p_id returning * into r;
  return r;
end $$;

-- 8. adjust_stock — ajuste le stock d'un produit (gérant uniquement)
create or replace function adjust_stock(p_id uuid,p_delta numeric,p_reason text)
returns products
language plpgsql
security definer
set search_path=public
as $$
declare cur products; v_org uuid; v_delta numeric(12,2); v_reason text; r products;
begin
  if auth.uid() is null then raise exception 'auth_required'; end if;
  select * into cur from products where id=p_id;
  if cur is null then raise exception 'not_found'; end if;
  select s.org_id into v_org from shops s join members m on m.org_id=s.org_id
    where s.id=cur.shop_id and m.user_id=auth.uid() and m.active=true and m.role='owner';
  if v_org is null then raise exception 'forbidden'; end if;
  v_delta := coalesce(p_delta,0);
  v_reason := left(btrim(coalesce(p_reason,'')),200);
  if v_delta=0 then raise exception 'invalid_delta'; end if;
  if abs(v_delta)>1e12 then raise exception 'invalid_delta'; end if;
  update products set qty=qty+v_delta, updated_at=now() where id=p_id returning * into r;
  insert into stock_movements(org_id,shop_id,product_id,product_name,delta,reason,source,user_id)
    values (v_org,cur.shop_id,p_id,cur.name,v_delta,nullif(v_reason,''),'manual',auth.uid());
  insert into audit_log(org_id,shop_id,user_id,action,entity_id,details)
    values (v_org,cur.shop_id,auth.uid(),'stock.adjust',p_id,jsonb_build_object('name',cur.name,'delta',v_delta,'reason',v_reason));
  return r;
end $$;

-- 9. delete_product — supprime un produit (gérant uniquement)
create or replace function delete_product(p_id uuid)
returns void
language plpgsql
security definer
set search_path=public
as $$
declare cur products; v_org uuid;
begin
  if auth.uid() is null then raise exception 'auth_required'; end if;
  select * into cur from products where id=p_id;
  if cur is null then return; end if;
  select s.org_id into v_org from shops s join members m on m.org_id=s.org_id
    where s.id=cur.shop_id and m.user_id=auth.uid() and m.active=true and m.role='owner';
  if v_org is null then raise exception 'forbidden'; end if;
  insert into audit_log(org_id,shop_id,user_id,action,entity_id,details)
    values (v_org,cur.shop_id,auth.uid(),'stock.delete',p_id,jsonb_build_object('name',cur.name));
  delete from products where id=p_id;
end $$;

-- ============================================================
-- FIN
-- ============================================================
