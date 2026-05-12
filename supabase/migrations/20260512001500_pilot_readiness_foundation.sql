-- Pilot readiness support: onboarding, treasury accounts, assistant history,
-- receipt logs, and offline operation tracking.

create table if not exists public.treasury_accounts (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  name text not null,
  account_type text not null check (account_type in ('cash', 'wallet', 'bank')),
  opening_balance numeric(14, 2) not null default 0,
  is_default boolean not null default false,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint treasury_accounts_name_not_blank check (length(trim(name)) > 0)
);

create index if not exists treasury_accounts_store_idx
  on public.treasury_accounts(store_id, is_active);

create trigger set_treasury_accounts_updated_at
before update on public.treasury_accounts
for each row execute function public.set_updated_at();

create table if not exists public.assistant_conversations (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  profile_id uuid not null references public.profiles(id) on delete cascade,
  title text not null default 'Assistant conversation',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger set_assistant_conversations_updated_at
before update on public.assistant_conversations
for each row execute function public.set_updated_at();

create table if not exists public.assistant_messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.assistant_conversations(id) on delete cascade,
  store_id uuid not null references public.stores(id) on delete cascade,
  role text not null check (role in ('user', 'assistant', 'system')),
  intent text,
  content text not null,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists assistant_messages_conversation_idx
  on public.assistant_messages(conversation_id, created_at);

create table if not exists public.receipt_logs (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  sale_id uuid references public.sales(id) on delete set null,
  format text not null check (format in ('thermal_text', 'pdf')),
  content_hash text,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.offline_operations (
  id uuid primary key,
  store_id uuid references public.stores(id) on delete cascade,
  operation_type text not null,
  payload jsonb not null,
  status text not null default 'pending' check (status in ('pending', 'syncing', 'failed', 'completed', 'conflict')),
  retry_count integer not null default 0,
  last_error text,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists offline_operations_store_status_idx
  on public.offline_operations(store_id, status, created_at);

create trigger set_offline_operations_updated_at
before update on public.offline_operations
for each row execute function public.set_updated_at();

alter table public.treasury_accounts enable row level security;
alter table public.assistant_conversations enable row level security;
alter table public.assistant_messages enable row level security;
alter table public.receipt_logs enable row level security;
alter table public.offline_operations enable row level security;

create policy "treasury_accounts_store_members"
on public.treasury_accounts for all to authenticated
using (public.current_user_is_store_member(store_id))
with check (public.current_user_is_store_member(store_id));

create policy "assistant_conversations_store_members"
on public.assistant_conversations for all to authenticated
using (profile_id = auth.uid() and public.current_user_is_store_member(store_id))
with check (profile_id = auth.uid() and public.current_user_is_store_member(store_id));

create policy "assistant_messages_store_members"
on public.assistant_messages for all to authenticated
using (public.current_user_is_store_member(store_id))
with check (public.current_user_is_store_member(store_id));

create policy "receipt_logs_store_members"
on public.receipt_logs for all to authenticated
using (public.current_user_is_store_member(store_id))
with check (public.current_user_is_store_member(store_id));

create policy "offline_operations_own_store"
on public.offline_operations for all to authenticated
using (
  (store_id is null or public.current_user_is_store_member(store_id))
  and (created_by is null or created_by = auth.uid())
)
with check (
  (store_id is null or public.current_user_is_store_member(store_id))
  and (created_by is null or created_by = auth.uid())
);

create or replace function public.complete_store_onboarding(
  p_name text,
  p_business_type text,
  p_country_code text default 'EG',
  p_currency_code text default 'EGP',
  p_opening_cash_amount numeric default 0,
  p_products jsonb default '[]'::jsonb
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_actor_id uuid := auth.uid();
  v_store_id uuid;
  v_owner_role_id uuid;
  v_product jsonb;
  v_product_id uuid;
begin
  if v_actor_id is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;

  if length(trim(p_name)) = 0 then
    raise exception 'Store name is required' using errcode = '22023';
  end if;

  insert into public.profiles(id, onboarding_completed)
  values (v_actor_id, true)
  on conflict (id) do update set onboarding_completed = true;

  insert into public.stores(owner_profile_id, name, country_code, currency_code, metadata)
  values (
    v_actor_id,
    trim(p_name),
    p_country_code,
    p_currency_code,
    jsonb_build_object('business_type', p_business_type)
  )
  returning id into v_store_id;

  insert into public.store_roles(store_id, role_key, name_ar, name_en, permissions, is_system)
  values (
    v_store_id,
    'owner',
    'المالك',
    'Owner',
    jsonb_build_object('store.manage', true, 'members.manage', true, 'settings.manage', true, 'audit.read', true),
    true
  )
  returning id into v_owner_role_id;

  insert into public.store_roles(store_id, role_key, name_ar, name_en, permissions, is_system)
  values (
    v_store_id,
    'cashier',
    'كاشير',
    'Cashier',
    jsonb_build_object('pos.sell', true),
    true
  );

  insert into public.store_members(store_id, profile_id, role_id, status, joined_at)
  values (v_store_id, v_actor_id, v_owner_role_id, 'active', now());

  insert into public.treasury_accounts(store_id, name, account_type, opening_balance, is_default)
  values (v_store_id, 'الصندوق الرئيسي', 'cash', p_opening_cash_amount, true);

  if p_opening_cash_amount > 0 then
    perform public.open_cashier_session(v_store_id, p_opening_cash_amount);
  end if;

  if jsonb_typeof(p_products) = 'array' then
    for v_product in select * from jsonb_array_elements(p_products)
    loop
      if length(trim(coalesce(v_product ->> 'name_ar', ''))) > 0 then
        insert into public.products(
          store_id,
          name_ar,
          barcode,
          sale_price,
          cost_price,
          reorder_point
        )
        values (
          v_store_id,
          trim(v_product ->> 'name_ar'),
          nullif(v_product ->> 'barcode', ''),
          coalesce((v_product ->> 'sale_price')::numeric, 0),
          coalesce((v_product ->> 'cost_price')::numeric, 0),
          coalesce((v_product ->> 'reorder_point')::numeric, 0)
        )
        returning id into v_product_id;

        insert into public.product_stock_balances(product_id, store_id, quantity_on_hand)
        values (v_product_id, v_store_id, coalesce((v_product ->> 'quantity_on_hand')::numeric, 0));
      end if;
    end loop;
  end if;

  insert into public.domain_events(store_id, aggregate_type, aggregate_id, event_type, payload, created_by)
  values (
    v_store_id,
    'Store',
    v_store_id,
    'StoreOnboardingCompleted',
    jsonb_build_object('business_type', p_business_type),
    v_actor_id
  );

  return v_store_id;
end;
$$;

revoke all on function public.complete_store_onboarding(text, text, text, text, numeric, jsonb) from public;
grant execute on function public.complete_store_onboarding(text, text, text, text, numeric, jsonb) to authenticated;
