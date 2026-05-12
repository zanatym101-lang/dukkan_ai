create or replace function public.process_pos_sale(
  p_store_id uuid,
  p_items jsonb,
  p_payments jsonb default '[]'::jsonb,
  p_customer_id uuid default null,
  p_discount_amount numeric default 0,
  p_allow_negative_stock boolean default false,
  p_idempotency_key text default null
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_sale_id uuid;
  v_actor_id uuid := auth.uid();
  v_item jsonb;
  v_payment jsonb;
  v_product record;
  v_balance numeric(14, 3);
  v_quantity numeric(14, 3);
  v_unit_price numeric(14, 2);
  v_line_discount numeric(14, 2);
  v_line_total numeric(14, 2);
  v_line_profit numeric(14, 2);
  v_subtotal numeric(14, 2) := 0;
  v_discount numeric(14, 2) := coalesce(p_discount_amount, 0);
  v_total numeric(14, 2);
  v_paid numeric(14, 2) := 0;
  v_due numeric(14, 2);
  v_profit numeric(14, 2) := 0;
  v_method text;
  v_amount numeric(14, 2);
  v_existing_sale_id uuid;
begin
  if v_actor_id is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;

  if not public.current_user_is_store_member(p_store_id) then
    raise exception 'User is not an active store member' using errcode = '42501';
  end if;

  if jsonb_typeof(p_items) <> 'array' or jsonb_array_length(p_items) = 0 then
    raise exception 'Sale requires at least one item' using errcode = '22023';
  end if;

  if jsonb_typeof(p_payments) <> 'array' then
    raise exception 'Payments payload must be an array' using errcode = '22023';
  end if;

  if v_discount < 0 then
    raise exception 'Discount cannot be negative' using errcode = '22023';
  end if;

  if p_idempotency_key is not null then
    select id
    into v_existing_sale_id
    from public.sales
    where store_id = p_store_id
      and idempotency_key = p_idempotency_key;

    if v_existing_sale_id is not null then
      return v_existing_sale_id;
    end if;
  end if;

  for v_item in select * from jsonb_array_elements(p_items)
  loop
    v_quantity := (v_item ->> 'quantity')::numeric;
    v_unit_price := (v_item ->> 'unit_price')::numeric;
    v_line_discount := coalesce((v_item ->> 'discount_amount')::numeric, 0);

    if v_quantity <= 0 or v_unit_price < 0 or v_line_discount < 0 then
      raise exception 'Invalid sale item quantity, price, or discount' using errcode = '22023';
    end if;

    v_line_total := greatest((v_quantity * v_unit_price) - v_line_discount, 0);
    v_subtotal := v_subtotal + (v_quantity * v_unit_price);
  end loop;

  v_total := greatest(v_subtotal - v_discount, 0);

  for v_payment in select * from jsonb_array_elements(p_payments)
  loop
    v_method := v_payment ->> 'method';
    v_amount := (v_payment ->> 'amount')::numeric;

    if v_method not in ('cash', 'wallet', 'bank') then
      raise exception 'Unsupported payment method: %', v_method using errcode = '22023';
    end if;

    if v_amount <= 0 then
      raise exception 'Payment amount must be positive' using errcode = '22023';
    end if;

    v_paid := v_paid + v_amount;
  end loop;

  if v_paid > v_total then
    raise exception 'Paid amount cannot exceed sale total' using errcode = '22023';
  end if;

  v_due := greatest(v_total - v_paid, 0);

  if v_due > 0 and p_customer_id is null then
    raise exception 'Customer is required for partial payment or debt sale' using errcode = '23514';
  end if;

  if p_customer_id is not null then
    perform 1
    from public.customers
    where id = p_customer_id
      and store_id = p_store_id
      and is_active = true
    for update;

    if not found then
      raise exception 'Customer does not belong to store or is inactive' using errcode = '23503';
    end if;
  end if;

  insert into public.sales (
    store_id,
    customer_id,
    status,
    subtotal_amount,
    discount_amount,
    total_amount,
    paid_amount,
    due_amount,
    profit_amount,
    cashier_profile_id,
    idempotency_key
  )
  values (
    p_store_id,
    p_customer_id,
    case
      when v_due = 0 then 'completed'
      when v_paid > 0 then 'partially_paid'
      else 'debt'
    end,
    v_subtotal,
    v_discount,
    v_total,
    v_paid,
    v_due,
    0,
    v_actor_id,
    p_idempotency_key
  )
  returning id into v_sale_id;

  for v_item in select * from jsonb_array_elements(p_items)
  loop
    select *
    into v_product
    from public.products
    where id = (v_item ->> 'product_id')::uuid
      and store_id = p_store_id
      and is_active = true
    for update;

    if not found then
      raise exception 'Product is inactive or does not belong to store' using errcode = '23503';
    end if;

    v_quantity := (v_item ->> 'quantity')::numeric;
    v_unit_price := (v_item ->> 'unit_price')::numeric;
    v_line_discount := coalesce((v_item ->> 'discount_amount')::numeric, 0);
    v_line_total := greatest((v_quantity * v_unit_price) - v_line_discount, 0);
    v_line_profit := v_line_total - (v_quantity * v_product.cost_price);
    v_profit := v_profit + v_line_profit;

    insert into public.sale_items (
      sale_id,
      store_id,
      product_id,
      product_name,
      quantity,
      unit_price,
      unit_cost,
      discount_amount,
      line_total,
      profit_amount
    )
    values (
      v_sale_id,
      p_store_id,
      v_product.id,
      v_product.name_ar,
      v_quantity,
      v_unit_price,
      v_product.cost_price,
      v_line_discount,
      v_line_total,
      v_line_profit
    );

    if v_product.track_stock then
      insert into public.product_stock_balances(product_id, store_id, quantity_on_hand)
      values (v_product.id, p_store_id, 0)
      on conflict (product_id) do nothing;

      select quantity_on_hand
      into v_balance
      from public.product_stock_balances
      where product_id = v_product.id
      for update;

      if not p_allow_negative_stock and v_balance < v_quantity then
        raise exception 'Insufficient stock for product %', v_product.id using errcode = '23514';
      end if;

      insert into public.stock_movements (
        store_id,
        product_id,
        sale_id,
        movement_type,
        quantity_delta,
        unit_cost,
        reason,
        created_by
      )
      values (
        p_store_id,
        v_product.id,
        v_sale_id,
        'sale_decrease',
        -v_quantity,
        v_product.cost_price,
        'POS sale',
        v_actor_id
      );

      update public.product_stock_balances
      set quantity_on_hand = quantity_on_hand - v_quantity
      where product_id = v_product.id;
    end if;
  end loop;

  update public.sales
  set profit_amount = v_profit
  where id = v_sale_id;

  for v_payment in select * from jsonb_array_elements(p_payments)
  loop
    v_method := v_payment ->> 'method';
    v_amount := (v_payment ->> 'amount')::numeric;

    insert into public.treasury_transactions (
      store_id,
      sale_id,
      customer_id,
      transaction_type,
      payment_method,
      direction,
      amount,
      reference,
      created_by
    )
    values (
      p_store_id,
      v_sale_id,
      p_customer_id,
      'sale_payment',
      v_method,
      'in',
      v_amount,
      v_payment ->> 'reference',
      v_actor_id
    );
  end loop;

  if v_due > 0 then
    update public.customers
    set current_debt = current_debt + v_due
    where id = p_customer_id;

    insert into public.treasury_transactions (
      store_id,
      sale_id,
      customer_id,
      transaction_type,
      payment_method,
      direction,
      amount,
      reference,
      created_by
    )
    values (
      p_store_id,
      v_sale_id,
      p_customer_id,
      'customer_debt',
      'debt',
      'none',
      v_due,
      'POS unpaid balance',
      v_actor_id
    );
  end if;

  insert into public.domain_events (
    store_id,
    aggregate_type,
    aggregate_id,
    event_type,
    payload,
    created_by
  )
  values
    (
      p_store_id,
      'Sale',
      v_sale_id,
      'SaleCreated',
      jsonb_build_object('sale_id', v_sale_id, 'total_amount', v_total, 'paid_amount', v_paid, 'due_amount', v_due),
      v_actor_id
    ),
    (
      p_store_id,
      'Payment',
      v_sale_id,
      'PaymentReceived',
      jsonb_build_object('sale_id', v_sale_id, 'paid_amount', v_paid),
      v_actor_id
    ),
    (
      p_store_id,
      'Stock',
      v_sale_id,
      'StockDecreased',
      jsonb_build_object('sale_id', v_sale_id),
      v_actor_id
    );

  if v_due > 0 then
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
      'Customer',
      p_customer_id,
      'CustomerDebtUpdated',
      jsonb_build_object('customer_id', p_customer_id, 'debt_delta', v_due, 'sale_id', v_sale_id),
      v_actor_id
    );
  end if;

  insert into public.audit_logs (
    store_id,
    actor_profile_id,
    action,
    table_name,
    record_id,
    new_values,
    metadata
  )
  values (
    p_store_id,
    v_actor_id,
    'pos.sale.processed',
    'sales',
    v_sale_id,
    jsonb_build_object('total_amount', v_total, 'paid_amount', v_paid, 'due_amount', v_due),
    jsonb_build_object('idempotency_key', p_idempotency_key)
  );

  return v_sale_id;
end;
$$;

revoke all on function public.process_pos_sale(uuid, jsonb, jsonb, uuid, numeric, boolean, text) from public;
grant execute on function public.process_pos_sale(uuid, jsonb, jsonb, uuid, numeric, boolean, text) to authenticated;

comment on function public.process_pos_sale(uuid, jsonb, jsonb, uuid, numeric, boolean, text)
  is 'Atomically processes a POS sale: sale rows, item rows, stock ledger, treasury ledger, customer debt, domain events, and audit log.';
