create table if not exists public.store_members (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  profile_id uuid not null references public.profiles(id) on delete cascade,
  role_id uuid not null references public.store_roles(id) on delete restrict,
  status text not null default 'active' check (status in ('invited', 'active', 'suspended', 'removed')),
  invited_by uuid references public.profiles(id) on delete set null,
  joined_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint store_members_unique_profile_per_store unique (store_id, profile_id)
);

create index if not exists store_members_store_id_idx
  on public.store_members(store_id);

create index if not exists store_members_profile_id_idx
  on public.store_members(profile_id);

create index if not exists store_members_role_id_idx
  on public.store_members(role_id);

create index if not exists store_members_active_lookup_idx
  on public.store_members(store_id, profile_id)
  where status = 'active';

create trigger set_store_members_updated_at
before update on public.store_members
for each row execute function public.set_updated_at();

alter table public.store_members enable row level security;

create or replace function public.current_user_owns_store(target_store_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.stores s
    where s.id = target_store_id
      and s.owner_profile_id = auth.uid()
      and s.status = 'active'
  );
$$;

create or replace function public.current_user_is_store_member(target_store_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.store_members sm
    where sm.store_id = target_store_id
      and sm.profile_id = auth.uid()
      and sm.status = 'active'
  );
$$;

create or replace function public.current_user_can_manage_store(target_store_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.current_user_owns_store(target_store_id)
    or exists (
      select 1
      from public.store_members sm
      join public.store_roles sr on sr.id = sm.role_id
      where sm.store_id = target_store_id
        and sm.profile_id = auth.uid()
        and sm.status = 'active'
        and (
          sr.role_key in ('owner', 'admin')
          or coalesce((sr.permissions ->> 'store.manage')::boolean, false)
          or coalesce((sr.permissions ->> 'members.manage')::boolean, false)
        )
    );
$$;

revoke all on function public.current_user_owns_store(uuid) from public;
revoke all on function public.current_user_is_store_member(uuid) from public;
revoke all on function public.current_user_can_manage_store(uuid) from public;

grant execute on function public.current_user_owns_store(uuid) to authenticated;
grant execute on function public.current_user_is_store_member(uuid) to authenticated;
grant execute on function public.current_user_can_manage_store(uuid) to authenticated;

create policy "stores_select_active_members"
on public.stores
for select
to authenticated
using (public.current_user_is_store_member(id));

create policy "stores_update_owner_or_admin"
on public.stores
for update
to authenticated
using (
  public.current_user_owns_store(id)
  or public.current_user_can_manage_store(id)
)
with check (
  public.current_user_owns_store(id)
  or public.current_user_can_manage_store(id)
);

create policy "store_roles_select_members"
on public.store_roles
for select
to authenticated
using (
  public.current_user_owns_store(store_id)
  or public.current_user_is_store_member(store_id)
);

create policy "store_roles_insert_owner_or_admin"
on public.store_roles
for insert
to authenticated
with check (
  public.current_user_owns_store(store_id)
  or public.current_user_can_manage_store(store_id)
);

create policy "store_roles_update_owner_or_admin"
on public.store_roles
for update
to authenticated
using (
  public.current_user_owns_store(store_id)
  or public.current_user_can_manage_store(store_id)
)
with check (
  public.current_user_owns_store(store_id)
  or public.current_user_can_manage_store(store_id)
);

create policy "store_roles_delete_owner_or_admin"
on public.store_roles
for delete
to authenticated
using (
  public.current_user_owns_store(store_id)
  or public.current_user_can_manage_store(store_id)
);

create policy "store_members_select_self_or_store_admin"
on public.store_members
for select
to authenticated
using (
  profile_id = auth.uid()
  or public.current_user_can_manage_store(store_id)
);

create policy "store_members_insert_owner_or_admin"
on public.store_members
for insert
to authenticated
with check (
  public.current_user_owns_store(store_id)
  or public.current_user_can_manage_store(store_id)
);

create policy "store_members_update_owner_or_admin"
on public.store_members
for update
to authenticated
using (
  public.current_user_owns_store(store_id)
  or public.current_user_can_manage_store(store_id)
)
with check (
  public.current_user_owns_store(store_id)
  or public.current_user_can_manage_store(store_id)
);

create policy "store_members_delete_owner_or_admin"
on public.store_members
for delete
to authenticated
using (
  public.current_user_owns_store(store_id)
  or public.current_user_can_manage_store(store_id)
);

comment on function public.current_user_is_store_member(uuid)
  is 'RLS helper: true when auth.uid() has an active membership in the target store.';

comment on function public.current_user_can_manage_store(uuid)
  is 'RLS helper: true when auth.uid() owns or administers the target store.';
