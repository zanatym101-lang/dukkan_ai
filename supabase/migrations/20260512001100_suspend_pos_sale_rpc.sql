create or replace function public.suspend_pos_sale(
  p_store_id uuid,
  p_cart_snapshot jsonb,
  p_customer_id uuid default null,
  p_note text default null
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_suspended_sale_id uuid;
  v_actor_id uuid := auth.uid();
begin
  if v_actor_id is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;

  if not public.current_user_is_store_member(p_store_id) then
    raise exception 'User is not an active store member' using errcode = '42501';
  end if;

  if jsonb_typeof(p_cart_snapshot) <> 'object' then
    raise exception 'Cart snapshot must be a JSON object' using errcode = '22023';
  end if;

  if p_customer_id is not null then
    perform 1
    from public.customers
    where id = p_customer_id
      and store_id = p_store_id
      and is_active = true;

    if not found then
      raise exception 'Customer does not belong to store or is inactive' using errcode = '23503';
    end if;
  end if;

  insert into public.suspended_sales (
    store_id,
    cashier_profile_id,
    customer_id,
    note,
    cart_snapshot
  )
  values (
    p_store_id,
    v_actor_id,
    p_customer_id,
    p_note,
    p_cart_snapshot
  )
  returning id into v_suspended_sale_id;

  insert into public.domain_events (
    store_id,
    aggregate_type,
    aggregate_id,
    event_type,
    payload,
    created_by
  )
  values (
    p_store_id,
    'SuspendedSale',
    v_suspended_sale_id,
    'SaleSuspended',
    jsonb_build_object('suspended_sale_id', v_suspended_sale_id),
    v_actor_id
  );

  insert into public.audit_logs (
    store_id,
    actor_profile_id,
    action,
    table_name,
    record_id,
    new_values
  )
  values (
    p_store_id,
    v_actor_id,
    'pos.sale.suspended',
    'suspended_sales',
    v_suspended_sale_id,
    jsonb_build_object('customer_id', p_customer_id)
  );

  return v_suspended_sale_id;
end;
$$;

revoke all on function public.suspend_pos_sale(uuid, jsonb, uuid, text) from public;
grant execute on function public.suspend_pos_sale(uuid, jsonb, uuid, text) to authenticated;

comment on function public.suspend_pos_sale(uuid, jsonb, uuid, text)
  is 'Persists a suspended POS cart and emits SaleSuspended plus audit trail.';
