create table if not exists public.stores (
  id uuid primary key default gen_random_uuid(),
  owner_profile_id uuid not null references public.profiles(id) on delete restrict,
  name text not null,
  legal_name text,
  country_code text not null default 'EG',
  currency_code text not null default 'EGP',
  status text not null default 'active' check (status in ('active', 'suspended', 'archived')),
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint stores_name_not_blank check (length(trim(name)) > 0)
);

create index if not exists stores_owner_profile_id_idx
  on public.stores(owner_profile_id);

create index if not exists stores_status_idx
  on public.stores(status);

create trigger set_stores_updated_at
before update on public.stores
for each row execute function public.set_updated_at();

alter table public.stores enable row level security;

create policy "stores_insert_own"
on public.stores
for insert
to authenticated
with check (owner_profile_id = auth.uid());

comment on table public.stores
  is 'Tenant root for each supermarket or mini market.';
