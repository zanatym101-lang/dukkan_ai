create table if not exists public.store_roles (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  role_key text not null,
  name_ar text not null,
  name_en text,
  permissions jsonb not null default '{}'::jsonb,
  is_system boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint store_roles_role_key_not_blank check (length(trim(role_key)) > 0),
  constraint store_roles_name_ar_not_blank check (length(trim(name_ar)) > 0),
  constraint store_roles_unique_key_per_store unique (store_id, role_key)
);

create index if not exists store_roles_store_id_idx
  on public.store_roles(store_id);

create index if not exists store_roles_permissions_gin_idx
  on public.store_roles using gin (permissions);

create trigger set_store_roles_updated_at
before update on public.store_roles
for each row execute function public.set_updated_at();

alter table public.store_roles enable row level security;

comment on table public.store_roles
  is 'Store-scoped role and permission definitions. Seed owner/admin roles per store during onboarding.';
