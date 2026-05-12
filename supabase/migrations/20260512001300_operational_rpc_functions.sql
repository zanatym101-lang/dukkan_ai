create or replace function public.apply_inventory_adjustment(
  p_store_id uuid,
  p_product_id uuid,
  p_quantity_delta numeric,
  p_reason text,
  p_inventory_count_item_id uuid default null
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_adjustment_id uuid;
  v_actor_id uuid := auth.uid();
  v_unit_cost numeric(14, 2);
begin
  if v_actor_id is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;

  if not public.current_user_is_store_member(p_store_id) then
    raise exception 'User is not an active store member' using errcode = '42501';
  end if;

  if p_quantity_delta = 0 then
    raise exception 'Adjustment quantity cannot be zero' using errcode = '22023';
  end if;

  select cost_price
  into v_unit_cost
  from public.products
  where id = p_product_id
    and store_id = p_store_id
  for update;

  if not found then
    raise exception 'Product does not belong to store' using errcode = '23503';
  end if;

  insert into public.product_stock_balances(product_id, store_id, quantity_on_hand)
  values (p_product_id, p_store_id, 0)
  on conflict (product_id) do nothing;

  perform 1
  from public.product_stock_balances
  where product_id = p_product_id
  for update;

  insert into public.inventory_adjustments (
    store_id,
    product_id,
    inventory_count_item_id,
    quantity_delta,
    unit_cost,
    reason,
    created_by
  )
  values (
    p_store_id,
    p_product_id,
    p_inventory_count_item_id,
    p_quantity_delta,
    v_unit_cost,
    p_reason,
    v_actor_id
  )
  returning id into v_adjustment_id;

  insert into public.stock_movements (
    store_id,
    product_id,
    movement_type,
    quantity_delta,
    unit_cost,
    reason,
    created_by
  )
  values (
    p_store_id,
    p_product_id,
    'adjustment',
    p_quantity_delta,
    v_unit_cost,
    p_reason,
    v_actor_id
  );

  update public.product_stock_balances
  set quantity_on_hand = quantity_on_hand + p_quantity_delta
  where product_id = p_product_id;

  if p_inventory_count_item_id is not null then
    update public.inventory_count_items
    set status = 'adjusted'
    where id = p_inventory_count_item_id
      and store_id = p_store_id;
  end if;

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
    'InventoryAdjustment',
    v_adjustment_id,
    'InventoryAdjusted',
    jsonb_build_object('product_id', p_product_id, 'quantity_delta', p_quantity_delta),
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
    'inventory.adjustment.posted',
    'inventory_adjustments',
    v_adjustment_id,
    jsonb_build_object('product_id', p_product_id, 'quantity_delta', p_quantity_delta, 'reason', p_reason)
  );

  return v_adjustment_id;
end;
$$;

create or replace function public.open_cashier_session(
  p_store_id uuid,
  p_opening_cash_amount numeric default 0
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_session_id uuid;
  v_actor_id uuid := auth.uid();
begin
  if v_actor_id is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;

  if not public.current_user_is_store_member(p_store_id) then
    raise exception 'User is not an active store member' using errcode = '42501';
  end if;

  insert into public.cashier_sessions (
    store_id,
    cashier_profile_id,
    opening_cash_amount,
    expected_cash_amount
  )
  values (
    p_store_id,
    v_actor_id,
    p_opening_cash_amount,
    p_opening_cash_amount
  )
  returning id into v_session_id;

  insert into public.domain_events(store_id, aggregate_type, aggregate_id, event_type, payload, created_by)
  values (
    p_store_id,
    'CashierSession',
    v_session_id,
    'CashierSessionOpened',
    jsonb_build_object('opening_cash_amount', p_opening_cash_amount),
    v_actor_id
  );

  insert into public.audit_logs(store_id, actor_profile_id, action, table_name, record_id, new_values)
  values (
    p_store_id,
    v_actor_id,
    'cashier.session.opened',
    'cashier_sessions',
    v_session_id,
    jsonb_build_object('opening_cash_amount', p_opening_cash_amount)
  );

  return v_session_id;
end;
$$;

create or replace function public.close_cashier_session(
  p_session_id uuid,
  p_actual_cash_amount numeric,
  p_closing_notes text default null
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_session record;
  v_actor_id uuid := auth.uid();
  v_expected_cash numeric(14, 2);
begin
  if v_actor_id is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;

  select *
  into v_session
  from public.cashier_sessions
  where id = p_session_id
  for update;

  if not found then
    raise exception 'Cashier session not found' using errcode = '23503';
  end if;

  if not public.current_user_is_store_member(v_session.store_id) then
    raise exception 'User is not an active store member' using errcode = '42501';
  end if;

  if v_session.status <> 'open' then
    raise exception 'Only open sessions can be closed' using errcode = '22023';
  end if;

  select v_session.opening_cash_amount + coalesce(sum(amount), 0)
  into v_expected_cash
  from public.treasury_transactions
  where store_id = v_session.store_id
    and created_by = v_session.cashier_profile_id
    and payment_method = 'cash'
    and direction = 'in'
    and created_at >= v_session.opened_at;

  update public.cashier_sessions
  set status = 'closed',
      expected_cash_amount = v_expected_cash,
      actual_cash_amount = p_actual_cash_amount,
      closed_at = now(),
      closing_notes = p_closing_notes
  where id = p_session_id;

  insert into public.domain_events(store_id, aggregate_type, aggregate_id, event_type, payload, created_by)
  values (
    v_session.store_id,
    'CashierSession',
    p_session_id,
    'CashierSessionClosed',
    jsonb_build_object(
      'expected_cash_amount', v_expected_cash,
      'actual_cash_amount', p_actual_cash_amount,
      'difference', p_actual_cash_amount - v_expected_cash
    ),
    v_actor_id
  );

  insert into public.audit_logs(store_id, actor_profile_id, action, table_name, record_id, new_values)
  values (
    v_session.store_id,
    v_actor_id,
    'cashier.session.closed',
    'cashier_sessions',
    p_session_id,
    jsonb_build_object(
      'expected_cash_amount', v_expected_cash,
      'actual_cash_amount', p_actual_cash_amount,
      'difference', p_actual_cash_amount - v_expected_cash
    )
  );

  return p_session_id;
end;
$$;

create or replace function public.generate_operational_insights(
  p_store_id uuid
)
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_actor_id uuid := auth.uid();
  v_count integer := 0;
  v_row record;
begin
  if v_actor_id is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;

  if not public.current_user_is_store_member(p_store_id) then
    raise exception 'User is not an active store member' using errcode = '42501';
  end if;

  for v_row in
    select p.id, p.name_ar, psb.quantity_on_hand, p.reorder_point
    from public.products p
    join public.product_stock_balances psb on psb.product_id = p.id
    where p.store_id = p_store_id
      and p.track_stock = true
      and p.is_active = true
      and psb.quantity_on_hand <= p.reorder_point
    limit 25
  loop
    insert into public.ai_insights(
      store_id,
      category,
      severity,
      title,
      message,
      related_entity_type,
      related_entity_id
    )
    values (
      p_store_id,
      'inventory',
      case when v_row.quantity_on_hand <= 0 then 'critical' else 'warning' end,
      'Low stock warning',
      'Product "' || v_row.name_ar || '" is at or below reorder point.',
      'products',
      v_row.id
    );
    v_count := v_count + 1;
  end loop;

  insert into public.domain_events(store_id, aggregate_type, event_type, payload, created_by)
  values (
    p_store_id,
    'AiInsight',
    'AiInsightGenerated',
    jsonb_build_object('count', v_count),
    v_actor_id
  );

  return v_count;
end;
$$;

revoke all on function public.apply_inventory_adjustment(uuid, uuid, numeric, text, uuid) from public;
revoke all on function public.open_cashier_session(uuid, numeric) from public;
revoke all on function public.close_cashier_session(uuid, numeric, text) from public;
revoke all on function public.generate_operational_insights(uuid) from public;

grant execute on function public.apply_inventory_adjustment(uuid, uuid, numeric, text, uuid) to authenticated;
grant execute on function public.open_cashier_session(uuid, numeric) to authenticated;
grant execute on function public.close_cashier_session(uuid, numeric, text) to authenticated;
grant execute on function public.generate_operational_insights(uuid) to authenticated;
