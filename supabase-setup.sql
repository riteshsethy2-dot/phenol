-- PHENOL order database setup
create extension if not exists pgcrypto;

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  customer_name text not null,
  phone text not null,
  flavour text not null check (flavour in ('Lemon','Rose','Jasmine','Lavender','Pine')),
  size text not null check (size in ('1 Litre','2 Litres','5 Litres')),
  price integer not null check (price in (149,269,599)),
  address text not null,
  status text not null default 'New' check (status in ('New','Confirmed','Delivered','Cancelled')),
  created_at timestamptz not null default now()
);

alter table public.orders enable row level security;

-- Customers can submit an order without an account.
drop policy if exists "Anyone can place orders" on public.orders;
create policy "Anyone can place orders" on public.orders
for insert to anon, authenticated
with check (
  customer_name <> '' and phone <> '' and address <> ''
  and (flavour, size, price) in (
    ('Lemon','1 Litre',149),('Rose','1 Litre',149),('Jasmine','1 Litre',149),('Lavender','1 Litre',149),('Pine','1 Litre',149),
    ('Lemon','2 Litres',269),('Rose','2 Litres',269),('Jasmine','2 Litres',269),('Lavender','2 Litres',269),('Pine','2 Litres',269),
    ('Lemon','5 Litres',599),('Rose','5 Litres',599),('Jasmine','5 Litres',599),('Lavender','5 Litres',599),('Pine','5 Litres',599)
  )
);

-- Only signed-in users can view and manage orders. Disable public sign-ups
-- in Supabase Auth and create only your private admin user.
drop policy if exists "Admin can view orders" on public.orders;
create policy "Admin can view orders" on public.orders
for select to authenticated using (true);

drop policy if exists "Admin can update orders" on public.orders;
create policy "Admin can update orders" on public.orders
for update to authenticated using (true) with check (true);

-- Enable Realtime events for the admin dashboard.
do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'orders'
  ) then
    alter publication supabase_realtime add table public.orders;
  end if;
end $$;
