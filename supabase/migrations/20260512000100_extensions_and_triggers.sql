-- Dukkan AI database primitives.
-- Safe to run in Supabase projects where pgcrypto is already available.

create extension if not exists pgcrypto;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

comment on function public.set_updated_at()
  is 'Maintains updated_at timestamps for mutable application tables.';
