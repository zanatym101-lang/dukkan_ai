create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  actor_profile_id uuid references public.profiles(id) on delete set null,
  action text not null,
  table_name text,
  record_id uuid,
  old_values jsonb,
  new_values jsonb,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  constraint audit_logs_action_not_blank check (length(trim(action)) > 0)
);

create index if not exists audit_logs_store_id_created_at_idx
  on public.audit_logs(store_id, created_at desc);

create index if not exists audit_logs_actor_profile_id_idx
  on public.audit_logs(actor_profile_id);

create index if not exists audit_logs_record_idx
  on public.audit_logs(table_name, record_id);

alter table public.audit_logs enable row level security;

create policy "audit_logs_select_store_members"
on public.audit_logs
for select
to authenticated
using (public.current_user_is_store_member(store_id));

create policy "audit_logs_insert_store_members"
on public.audit_logs
for insert
to authenticated
with check (
  public.current_user_is_store_member(store_id)
  and (actor_profile_id is null or actor_profile_id = auth.uid())
);

comment on table public.audit_logs
  is 'Append-only audit log foundation for tenant-scoped operational traceability.';
