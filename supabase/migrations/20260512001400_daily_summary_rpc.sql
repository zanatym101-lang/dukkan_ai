create or replace function public.generate_daily_business_summary(
  p_store_id uuid,
  p_business_date date default current_date
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_actor_id uuid := auth.uid();
  v_summary_id uuid;
  v_day_start timestamptz := p_business_date::timestamptz;
  v_day_end timestamptz := (p_business_date + 1)::timestamptz;
  v_total_sales numeric(14, 2);
  v_total_profit numeric(14, 2);
  v_inflow numeric(14, 2);
  v_expenses numeric(14, 2);
  v_low_stock_count integer;
  v_discrepancy_count integer;
begin
  if v_actor_id is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;

  if not public.current_user_is_store_member(p_store_id) then
    raise exception 'User is not an active store member' using errcode = '42501';
  end if;

  select coalesce(sum(total_amount), 0), coalesce(sum(profit_amount), 0)
  into v_total_sales, v_total_profit
  from public.sales
  where store_id = p_store_id
    and completed_at >= v_day_start
    and completed_at < v_day_end
    and status <> 'voided';

  select coalesce(sum(amount), 0)
  into v_inflow
  from public.treasury_transactions
  where store_id = p_store_id
    and direction = 'in'
    and created_at >= v_day_start
    and created_at < v_day_end;

  select coalesce(sum(amount), 0)
  into v_expenses
  from public.treasury_transactions
  where store_id = p_store_id
    and direction = 'out'
    and created_at >= v_day_start
    and created_at < v_day_end;

  select count(*)
  into v_low_stock_count
  from public.products p
  join public.product_stock_balances psb on psb.product_id = p.id
  where p.store_id = p_store_id
    and p.track_stock = true
    and p.is_active = true
    and psb.quantity_on_hand <= p.reorder_point;

  select count(*)
  into v_discrepancy_count
  from public.cashier_sessions
  where store_id = p_store_id
    and status = 'closed'
    and closed_at >= v_day_start
    and closed_at < v_day_end
    and discrepancy_amount <> 0;

  insert into public.daily_business_summaries (
    store_id,
    business_date,
    total_sales_amount,
    total_profit_amount,
    treasury_inflow_amount,
    expense_amount,
    low_stock_count,
    discrepancy_count,
    warnings
  )
  values (
    p_store_id,
    p_business_date,
    v_total_sales,
    v_total_profit,
    v_inflow,
    v_expenses,
    v_low_stock_count,
    v_discrepancy_count,
    jsonb_build_array()
  )
  on conflict (store_id, business_date)
  do update set
    total_sales_amount = excluded.total_sales_amount,
    total_profit_amount = excluded.total_profit_amount,
    treasury_inflow_amount = excluded.treasury_inflow_amount,
    expense_amount = excluded.expense_amount,
    low_stock_count = excluded.low_stock_count,
    discrepancy_count = excluded.discrepancy_count,
    generated_at = now()
  returning id into v_summary_id;

  insert into public.domain_events(store_id, aggregate_type, aggregate_id, event_type, payload, created_by)
  values (
    p_store_id,
    'DailyBusinessSummary',
    v_summary_id,
    'DailySummaryGenerated',
    jsonb_build_object('business_date', p_business_date, 'total_sales_amount', v_total_sales),
    v_actor_id
  );

  return v_summary_id;
end;
$$;

revoke all on function public.generate_daily_business_summary(uuid, date) from public;
grant execute on function public.generate_daily_business_summary(uuid, date) to authenticated;
