create table if not exists public.app_settings (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  key text not null,
  value jsonb not null default '{}'::jsonb,
  is_sensitive boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint app_settings_key_not_blank check (length(trim(key)) > 0),
  constraint app_settings_unique_key_per_store unique (store_id, key)
);

create index if not exists app_settings_store_id_idx
  on public.app_settings(store_id);

create index if not exists app_settings_key_idx
  on public.app_settings(key);

create trigger set_app_settings_updated_at
before update on public.app_settings
for each row execute function public.set_updated_at();

alter table public.app_settings enable row level security;

create policy "app_settings_select_members"
on public.app_settings
for select
to authenticated
using (
  public.current_user_is_store_member(store_id)
  and (
    is_sensitive = false
    or public.current_user_can_manage_store(store_id)
  )
);

create policy "app_settings_insert_owner_or_admin"
on public.app_settings
for insert
to authenticated
with check (public.current_user_can_manage_store(store_id));

create policy "app_settings_update_owner_or_admin"
on public.app_settings
for update
to authenticated
using (public.current_user_can_manage_store(store_id))
with check (public.current_user_can_manage_store(store_id));

create policy "app_settings_delete_owner_or_admin"
on public.app_settings
for delete
to authenticated
using (public.current_user_can_manage_store(store_id));

comment on table public.app_settings
  is 'Store-scoped application settings. Sensitive values are admin-readable only.';
