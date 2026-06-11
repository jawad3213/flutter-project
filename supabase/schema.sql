create extension if not exists "pgcrypto";

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  preferred_currency_code text,
  onboarding_completed boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.accounts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  balance numeric(14,2) not null default 0,
  currency_code text not null,
  is_primary boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  entry_type text not null check (entry_type in ('expense', 'income')),
  icon_name text,
  color_hex text,
  planned_amount numeric(14,2),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create unique index if not exists accounts_one_active_primary_per_user
on public.accounts (user_id)
where is_primary = true and deleted_at is null;

create unique index if not exists categories_unique_active_default
on public.categories (user_id, lower(name), entry_type)
where deleted_at is null;

create unique index if not exists accounts_id_user_id_unique
on public.accounts (id, user_id);

create unique index if not exists categories_id_user_id_unique
on public.categories (id, user_id);

create table if not exists public.financial_entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  account_id uuid not null references public.accounts(id) on delete restrict,
  category_id uuid references public.categories(id) on delete set null,
  entry_type text not null check (entry_type in ('expense', 'income')),
  amount numeric(14,2) not null check (amount >= 0),
  note text,
  entry_date timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table if not exists public.reminders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  account_id uuid references public.accounts(id) on delete set null,
  category_id uuid references public.categories(id) on delete set null,
  title text not null,
  entry_type text not null check (entry_type in ('expense', 'income')),
  amount numeric(14,2),
  frequency text not null,
  start_date date not null,
  end_date date,
  reminder_time time,
  auto_add boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table if not exists public.transfers (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  from_account_id uuid not null references public.accounts(id) on delete restrict,
  to_account_id uuid not null references public.accounts(id) on delete restrict,
  amount numeric(14,2) not null check (amount > 0),
  note text,
  transfer_date timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'financial_entries_account_owner_fk'
  ) then
    alter table public.financial_entries
    add constraint financial_entries_account_owner_fk
    foreign key (account_id, user_id)
    references public.accounts (id, user_id)
    not valid;
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'financial_entries_category_owner_fk'
  ) then
    alter table public.financial_entries
    add constraint financial_entries_category_owner_fk
    foreign key (category_id, user_id)
    references public.categories (id, user_id)
    not valid;
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'reminders_account_owner_fk'
  ) then
    alter table public.reminders
    add constraint reminders_account_owner_fk
    foreign key (account_id, user_id)
    references public.accounts (id, user_id)
    not valid;
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'reminders_category_owner_fk'
  ) then
    alter table public.reminders
    add constraint reminders_category_owner_fk
    foreign key (category_id, user_id)
    references public.categories (id, user_id)
    not valid;
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'transfers_from_account_owner_fk'
  ) then
    alter table public.transfers
    add constraint transfers_from_account_owner_fk
    foreign key (from_account_id, user_id)
    references public.accounts (id, user_id)
    not valid;
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'transfers_to_account_owner_fk'
  ) then
    alter table public.transfers
    add constraint transfers_to_account_owner_fk
    foreign key (to_account_id, user_id)
    references public.accounts (id, user_id)
    not valid;
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'transfers_distinct_accounts_check'
  ) then
    alter table public.transfers
    add constraint transfers_distinct_accounts_check
    check (from_account_id <> to_account_id)
    not valid;
  end if;
end
$$;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists set_profiles_updated_at on public.profiles;
create trigger set_profiles_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, new.raw_user_meta_data ->> 'full_name')
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

drop trigger if exists set_accounts_updated_at on public.accounts;
create trigger set_accounts_updated_at
before update on public.accounts
for each row execute function public.set_updated_at();

drop trigger if exists set_categories_updated_at on public.categories;
create trigger set_categories_updated_at
before update on public.categories
for each row execute function public.set_updated_at();

drop trigger if exists set_financial_entries_updated_at on public.financial_entries;
create trigger set_financial_entries_updated_at
before update on public.financial_entries
for each row execute function public.set_updated_at();

drop trigger if exists set_reminders_updated_at on public.reminders;
create trigger set_reminders_updated_at
before update on public.reminders
for each row execute function public.set_updated_at();

drop trigger if exists set_transfers_updated_at on public.transfers;
create trigger set_transfers_updated_at
before update on public.transfers
for each row execute function public.set_updated_at();

alter table public.profiles enable row level security;
alter table public.accounts enable row level security;
alter table public.categories enable row level security;
alter table public.financial_entries enable row level security;
alter table public.reminders enable row level security;
alter table public.transfers enable row level security;

drop policy if exists "profiles_select_own" on public.profiles;
create policy "profiles_select_own"
on public.profiles
for select
using (id = auth.uid());

drop policy if exists "profiles_insert_own" on public.profiles;
create policy "profiles_insert_own"
on public.profiles
for insert
with check (id = auth.uid());

drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_update_own"
on public.profiles
for update
using (id = auth.uid())
with check (id = auth.uid());

drop policy if exists "accounts_all_own" on public.accounts;
create policy "accounts_all_own"
on public.accounts
for all
using (user_id = auth.uid())
with check (user_id = auth.uid());

drop policy if exists "categories_all_own" on public.categories;
create policy "categories_all_own"
on public.categories
for all
using (user_id = auth.uid())
with check (user_id = auth.uid());

drop policy if exists "entries_all_own" on public.financial_entries;
create policy "entries_all_own"
on public.financial_entries
for all
using (user_id = auth.uid())
with check (
  user_id = auth.uid()
  and exists (
    select 1
    from public.accounts account
    where account.id = financial_entries.account_id
      and account.user_id = auth.uid()
      and account.deleted_at is null
  )
  and (
    financial_entries.category_id is null
    or exists (
      select 1
      from public.categories category
      where category.id = financial_entries.category_id
        and category.user_id = auth.uid()
        and category.deleted_at is null
    )
  )
);

drop policy if exists "reminders_all_own" on public.reminders;
create policy "reminders_all_own"
on public.reminders
for all
using (user_id = auth.uid())
with check (
  user_id = auth.uid()
  and (
    reminders.account_id is null
    or exists (
      select 1
      from public.accounts account
      where account.id = reminders.account_id
        and account.user_id = auth.uid()
        and account.deleted_at is null
    )
  )
  and (
    reminders.category_id is null
    or exists (
      select 1
      from public.categories category
      where category.id = reminders.category_id
        and category.user_id = auth.uid()
        and category.deleted_at is null
    )
  )
);

drop policy if exists "transfers_all_own" on public.transfers;
create policy "transfers_all_own"
on public.transfers
for all
using (user_id = auth.uid())
with check (
  user_id = auth.uid()
  and transfers.from_account_id <> transfers.to_account_id
  and exists (
    select 1
    from public.accounts source
    where source.id = transfers.from_account_id
      and source.user_id = auth.uid()
      and source.deleted_at is null
  )
  and exists (
    select 1
    from public.accounts destination
    where destination.id = transfers.to_account_id
      and destination.user_id = auth.uid()
      and destination.deleted_at is null
  )
);
