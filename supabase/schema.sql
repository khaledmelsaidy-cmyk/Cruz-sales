-- CRUZ Sales database setup for Supabase
-- Run this entire file once in Supabase Dashboard > SQL Editor.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default 'مندوب',
  role text not null default 'rep' check (role in ('manager', 'rep')),
  created_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, role)
  values (
    new.id,
    coalesce(nullif(new.raw_user_meta_data->>'full_name', ''), split_part(coalesce(new.email, 'user'), '@', 1)),
    'rep'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

create or replace function public.is_cruz_manager()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'manager'
  );
$$;

create table if not exists public.sales (
  id uuid primary key default gen_random_uuid(),
  rep_id uuid not null references public.profiles(id),
  rep_name text not null default '',
  customer_name text not null,
  quantity numeric(12,2) not null check (quantity > 0),
  unit_price numeric(12,2) not null check (unit_price >= 0),
  total numeric(14,2) not null check (total >= 0),
  sale_date date not null default current_date,
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.collections (
  id uuid primary key default gen_random_uuid(),
  rep_id uuid not null references public.profiles(id),
  rep_name text not null default '',
  customer_name text not null,
  amount numeric(14,2) not null check (amount > 0),
  method text not null default 'نقدي',
  collection_date date not null default current_date,
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.expenses (
  id uuid primary key default gen_random_uuid(),
  rep_id uuid not null references public.profiles(id),
  rep_name text not null default '',
  category text not null,
  description text,
  amount numeric(14,2) not null check (amount > 0),
  expense_date date not null default current_date,
  notes text,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.sales enable row level security;
alter table public.collections enable row level security;
alter table public.expenses enable row level security;

drop policy if exists "profiles_read_self_or_manager" on public.profiles;
create policy "profiles_read_self_or_manager"
on public.profiles for select to authenticated
using (id = auth.uid() or public.is_cruz_manager());

drop policy if exists "sales_read_own_or_manager" on public.sales;
create policy "sales_read_own_or_manager"
on public.sales for select to authenticated
using (rep_id = auth.uid() or public.is_cruz_manager());

drop policy if exists "sales_insert_own_or_manager" on public.sales;
create policy "sales_insert_own_or_manager"
on public.sales for insert to authenticated
with check (rep_id = auth.uid() or public.is_cruz_manager());

drop policy if exists "sales_update_own_or_manager" on public.sales;
create policy "sales_update_own_or_manager"
on public.sales for update to authenticated
using (rep_id = auth.uid() or public.is_cruz_manager())
with check (rep_id = auth.uid() or public.is_cruz_manager());

drop policy if exists "sales_delete_own_or_manager" on public.sales;
create policy "sales_delete_own_or_manager"
on public.sales for delete to authenticated
using (rep_id = auth.uid() or public.is_cruz_manager());

drop policy if exists "collections_read_own_or_manager" on public.collections;
create policy "collections_read_own_or_manager"
on public.collections for select to authenticated
using (rep_id = auth.uid() or public.is_cruz_manager());

drop policy if exists "collections_insert_own_or_manager" on public.collections;
create policy "collections_insert_own_or_manager"
on public.collections for insert to authenticated
with check (rep_id = auth.uid() or public.is_cruz_manager());

drop policy if exists "collections_update_own_or_manager" on public.collections;
create policy "collections_update_own_or_manager"
on public.collections for update to authenticated
using (rep_id = auth.uid() or public.is_cruz_manager())
with check (rep_id = auth.uid() or public.is_cruz_manager());

drop policy if exists "collections_delete_own_or_manager" on public.collections;
create policy "collections_delete_own_or_manager"
on public.collections for delete to authenticated
using (rep_id = auth.uid() or public.is_cruz_manager());

drop policy if exists "expenses_read_own_or_manager" on public.expenses;
create policy "expenses_read_own_or_manager"
on public.expenses for select to authenticated
using (rep_id = auth.uid() or public.is_cruz_manager());

drop policy if exists "expenses_insert_own_or_manager" on public.expenses;
create policy "expenses_insert_own_or_manager"
on public.expenses for insert to authenticated
with check (rep_id = auth.uid() or public.is_cruz_manager());

drop policy if exists "expenses_update_own_or_manager" on public.expenses;
create policy "expenses_update_own_or_manager"
on public.expenses for update to authenticated
using (rep_id = auth.uid() or public.is_cruz_manager())
with check (rep_id = auth.uid() or public.is_cruz_manager());

drop policy if exists "expenses_delete_own_or_manager" on public.expenses;
create policy "expenses_delete_own_or_manager"
on public.expenses for delete to authenticated
using (rep_id = auth.uid() or public.is_cruz_manager());

-- Add tables to Supabase Realtime publication without failing if already added.
do $$
begin
  if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'sales') then
    alter publication supabase_realtime add table public.sales;
  end if;
  if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'collections') then
    alter publication supabase_realtime add table public.collections;
  end if;
  if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'expenses') then
    alter publication supabase_realtime add table public.expenses;
  end if;
end $$;

-- Promote the first manager manually after creating their Auth account:
-- update public.profiles set role = 'manager', full_name = 'اسم المدير'
-- where id = (select id from auth.users where email = 'YOUR_EMAIL');
