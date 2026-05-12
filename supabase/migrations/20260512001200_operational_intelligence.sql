-- Operational intelligence foundation for inventory counts, cashier closing,
-- deterministic insights, and daily summaries.

create table if not exists public.inventory_counts (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  status text not null default 'open' check (status in ('open', 'submitted', 'reconciled', 'cancelled')),
  title text not null,
  started_by uuid references public.profiles(id) on delete set null,
  submitted_by uuid references public.profiles(id) on delete set null,
  reconciled_by uuid references public.profiles(id) on delete set null,
  started_at timestamptz not null default now(),
  submitted_at timestamptz,
  reconciled_at timestamptz,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint inventory_counts_title_not_blank check (length(trim(title)) > 0)
);

create index if not exists inventory_counts_store_status_idx
  on public.inventory_counts(store_id, status, started_at desc);

create trigger set_inventory_counts_updated_at
before update on public.inventory_counts
for each row execute function public.set_updated_at();

create table if not exists public.inventory_count_items (
  id uuid primary key default gen_random_uuid(),
  inventory_count_id uuid not null references public.inventory_counts(id) on delete cascade,
  store_id uuid not null references public.stores(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete restrict,
  expected_quantity numeric(14, 3) not null,
  actual_quantity numeric(14, 3),
  discrepancy_quantity numeric(14, 3) generated always as (coalesce(actual_quantity, expected_quantity) - expected_quantity) stored,
  status text not null default 'pending' check (status in ('pending', 'counted', 'reviewed', 'adjusted')),
  counted_by uuid references public.profiles(id) on delete set null,
  counted_at timestamptz,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint inventory_count_items_unique_product unique (inventory_count_id, product_id)
);

create index if not exists inventory_count_items_count_idx
  on public.inventory_count_items(inventory_count_id);

create index if not exists inventory_count_items_discrepancy_idx
  on public.inventory_count_items(store_id, discrepancy_quantity)
  where discrepancy_quantity <> 0;

create trigger set_inventory_count_items_updated_at
before update on public.inventory_count_items
for each row execute function public.set_updated_at();

create table if not exists public.inventory_adjustments (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete restrict,
  inventory_count_item_id uuid references public.inventory_count_items(id) on delete set null,
  quantity_delta numeric(14, 3) not null check (quantity_delta <> 0),
  unit_cost numeric(14, 2) not null default 0 check (unit_cost >= 0),
  reason text not null,
  status text not null default 'posted' check (status in ('posted', 'voided')),
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  constraint inventory_adjustments_reason_not_blank check (length(trim(reason)) > 0)
);

create index if not exists inventory_adjustments_store_product_idx
  on public.inventory_adjustments(store_id, product_id, created_at desc);

create table if not exists public.cashier_sessions (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  cashier_profile_id uuid not null references public.profiles(id) on delete restrict,
  status text not null default 'open' check (status in ('open', 'closed', 'voided')),
  opening_cash_amount numeric(14, 2) not null default 0 check (opening_cash_amount >= 0),
  expected_cash_amount numeric(14, 2) not null default 0 check (expected_cash_amount >= 0),
  actual_cash_amount numeric(14, 2),
  discrepancy_amount numeric(14, 2) generated always as (coalesce(actual_cash_amount, expected_cash_amount) - expected_cash_amount) stored,
  opened_at timestamptz not null default now(),
  closed_at timestamptz,
  closing_notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists cashier_sessions_store_status_idx
  on public.cashier_sessions(store_id, status, opened_at desc);

create index if not exists cashier_sessions_cashier_idx
  on public.cashier_sessions(cashier_profile_id, opened_at desc);

create unique index if not exists cashier_sessions_one_open_per_cashier_idx
  on public.cashier_sessions(store_id, cashier_profile_id)
  where status = 'open';

create trigger set_cashier_sessions_updated_at
before update on public.cashier_sessions
for each row execute function public.set_updated_at();

create table if not exists public.ai_insights (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  category text not null check (category in ('inventory', 'sales', 'treasury', 'cashier', 'profit')),
  severity text not null check (severity in ('info', 'warning', 'critical')),
  title text not null,
  message text not null,
  source text not null default 'deterministic',
  related_entity_type text,
  related_entity_id uuid,
  status text not null default 'open' check (status in ('open', 'acknowledged', 'resolved')),
  generated_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  constraint ai_insights_title_not_blank check (length(trim(title)) > 0),
  constraint ai_insights_message_not_blank check (length(trim(message)) > 0)
);

create index if not exists ai_insights_store_status_idx
  on public.ai_insights(store_id, status, generated_at desc);

create index if not exists ai_insights_category_severity_idx
  on public.ai_insights(store_id, category, severity);

create table if not exists public.daily_business_summaries (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  business_date date not null,
  total_sales_amount numeric(14, 2) not null default 0,
  total_profit_amount numeric(14, 2) not null default 0,
  treasury_inflow_amount numeric(14, 2) not null default 0,
  expense_amount numeric(14, 2) not null default 0,
  low_stock_count integer not null default 0,
  discrepancy_count integer not null default 0,
  top_products jsonb not null default '[]'::jsonb,
  top_cashiers jsonb not null default '[]'::jsonb,
  warnings jsonb not null default '[]'::jsonb,
  generated_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint daily_business_summaries_unique_date unique (store_id, business_date)
);

create trigger set_daily_business_summaries_updated_at
before update on public.daily_business_summaries
for each row execute function public.set_updated_at();

alter table public.inventory_counts enable row level security;
alter table public.inventory_count_items enable row level security;
alter table public.inventory_adjustments enable row level security;
alter table public.cashier_sessions enable row level security;
alter table public.ai_insights enable row level security;
alter table public.daily_business_summaries enable row level security;

create policy "inventory_counts_store_members"
on public.inventory_counts for all to authenticated
using (public.current_user_is_store_member(store_id))
with check (public.current_user_is_store_member(store_id));

create policy "inventory_count_items_store_members"
on public.inventory_count_items for all to authenticated
using (public.current_user_is_store_member(store_id))
with check (public.current_user_is_store_member(store_id));

create policy "inventory_adjustments_select_store_members"
on public.inventory_adjustments for select to authenticated
using (public.current_user_is_store_member(store_id));

create policy "cashier_sessions_store_members"
on public.cashier_sessions for all to authenticated
using (public.current_user_is_store_member(store_id))
with check (public.current_user_is_store_member(store_id));

create policy "ai_insights_select_store_members"
on public.ai_insights for select to authenticated
using (public.current_user_is_store_member(store_id));

create policy "ai_insights_update_store_members"
on public.ai_insights for update to authenticated
using (public.current_user_is_store_member(store_id))
with check (public.current_user_is_store_member(store_id));

create policy "daily_summaries_select_store_members"
on public.daily_business_summaries for select to authenticated
using (public.current_user_is_store_member(store_id));

comment on table public.inventory_adjustments
  is 'Append-only adjustment requests. Posted adjustments are mirrored into stock_movements by RPC.';

comment on table public.ai_insights
  is 'Deterministic operational insights generated from ledgers and read models.';
