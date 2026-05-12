# Supabase Foundation

This folder contains the database foundation for Dukkan AI.

## Migration Order

The migrations create:

- PostgreSQL extensions and shared timestamp trigger.
- `profiles`
- `stores`
- `store_roles`
- `store_members`
- RLS helper functions and tenant policies.
- `app_settings`
- `domain_events`
- `audit_logs`

## Local Usage

Install the Supabase CLI, then run:

```bash
supabase start
supabase db reset
```

`db reset` applies all migrations and then runs `seed.sql`.

## Linked Project Usage

After linking your remote project:

```bash
supabase link --project-ref your-project-ref
supabase db push
```

## Onboarding Flow TODO

The first real product flow should create records in this order:

1. `profiles` row for the authenticated user.
2. `stores` row with `owner_profile_id = auth.uid()`.
3. Store-scoped `owner` and `admin` roles in `store_roles`.
4. Owner membership in `store_members`.

The RLS policies allow the store owner to create initial roles and members before membership exists.
