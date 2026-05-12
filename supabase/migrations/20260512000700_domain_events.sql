create table if not exists public.domain_events (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  aggregate_type text not null,
  aggregate_id uuid,
  event_type text not null,
  event_version integer not null default 1 check (event_version > 0),
  payload jsonb not null default '{}'::jsonb,
  metadata jsonb not null default '{}'::jsonb,
  occurred_at timestamptz not null default now(),
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  constraint domain_events_aggregate_type_not_blank check (length(trim(aggregate_type)) > 0),
  constraint domain_events_event_type_not_blank check (length(trim(event_type)) > 0)
);

create index if not exists domain_events_store_id_occurred_at_idx
  on public.domain_events(store_id, occurred_at desc);

create index if not exists domain_events_aggregate_idx
  on public.domain_events(store_id, aggregate_type, aggregate_id);

create index if not exists domain_events_event_type_idx
  on public.domain_events(event_type);

create index if not exists domain_events_payload_gin_idx
  on public.domain_events using gin (payload);

alter table public.domain_events enable row level security;

create policy "domain_events_select_store_members"
on public.domain_events
for select
to authenticated
using (public.current_user_is_store_member(store_id));

create policy "domain_events_insert_store_members"
on public.domain_events
for insert
to authenticated
with check (
  public.current_user_is_store_member(store_id)
  and (created_by is null or created_by = auth.uid())
);

comment on table public.domain_events
  is 'Append-only event stream foundation for offline sync and integrations.';
