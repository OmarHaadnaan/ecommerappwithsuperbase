-- =============================================================
-- ShopVerse — Supabase schema, RLS policies, triggers & seed
-- Run this entire file in: Supabase Dashboard -> SQL Editor.
-- =============================================================

-- ---------- Extensions ----------
create extension if not exists "pgcrypto";

-- ---------- Enum: order status ----------
do $$
begin
  if not exists (select 1 from pg_type where typname = 'order_status') then
    create type order_status as enum ('pending', 'processing', 'delivered', 'cancelled');
  end if;
end$$;

-- =============================================================
-- TABLES
-- =============================================================

-- Users (profile linked to auth.users)
create table if not exists public.users (
  id            uuid primary key references auth.users (id) on delete cascade,
  full_name     text not null default '',
  email         text not null,
  phone         text,
  profile_image text,
  is_admin      boolean not null default false,
  created_at    timestamptz not null default now()
);

-- Categories
create table if not exists public.categories (
  id         uuid primary key default gen_random_uuid(),
  name       text not null,
  image      text,
  created_at timestamptz not null default now()
);

-- Products
create table if not exists public.products (
  id             uuid primary key default gen_random_uuid(),
  title          text not null,
  description    text not null default '',
  price          numeric(10,2) not null check (price >= 0),
  discount_price numeric(10,2) check (discount_price >= 0),
  stock          integer not null default 0 check (stock >= 0),
  category_id    uuid references public.categories (id) on delete set null,
  rating         numeric(2,1) not null default 0 check (rating >= 0 and rating <= 5),
  reviews_count  integer not null default 0,
  is_featured    boolean not null default false,
  sales_count    integer not null default 0,
  created_at     timestamptz not null default now()
);
create index if not exists products_category_idx on public.products (category_id);
create index if not exists products_created_idx on public.products (created_at desc);

-- Product images
create table if not exists public.product_images (
  id         uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products (id) on delete cascade,
  image_url  text not null
);
create index if not exists product_images_product_idx on public.product_images (product_id);

-- Cart items
create table if not exists public.cart_items (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references public.users (id) on delete cascade,
  product_id uuid not null references public.products (id) on delete cascade,
  quantity   integer not null default 1 check (quantity > 0),
  created_at timestamptz not null default now(),
  unique (user_id, product_id)
);

-- Wishlists
create table if not exists public.wishlists (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references public.users (id) on delete cascade,
  product_id uuid not null references public.products (id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (user_id, product_id)
);

-- Orders
create table if not exists public.orders (
  id               uuid primary key default gen_random_uuid(),
  user_id          uuid not null references public.users (id) on delete cascade,
  full_name        text,
  phone            text,
  shipping_address text,
  city             text,
  notes            text,
  shipping_fee     numeric(10,2) not null default 0,
  total_amount     numeric(10,2) not null default 0,
  status           order_status not null default 'pending',
  created_at       timestamptz not null default now()
);
create index if not exists orders_user_idx on public.orders (user_id);
create index if not exists orders_status_idx on public.orders (status);

-- Order items
create table if not exists public.order_items (
  id         uuid primary key default gen_random_uuid(),
  order_id   uuid not null references public.orders (id) on delete cascade,
  product_id uuid references public.products (id) on delete set null,
  quantity   integer not null default 1 check (quantity > 0),
  price      numeric(10,2) not null
);
create index if not exists order_items_order_idx on public.order_items (order_id);

-- =============================================================
-- TRIGGER: auto-create profile row on sign up
-- =============================================================
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.users (id, full_name, email, phone)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    new.email,
    new.raw_user_meta_data ->> 'phone'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Helper: is the current user an admin?
create or replace function public.is_admin()
returns boolean
language sql
security definer set search_path = public
stable
as $$
  select coalesce(
    (select is_admin from public.users where id = auth.uid()),
    false
  );
$$;

-- =============================================================
-- ROW LEVEL SECURITY
-- =============================================================
alter table public.users           enable row level security;
alter table public.categories      enable row level security;
alter table public.products        enable row level security;
alter table public.product_images  enable row level security;
alter table public.cart_items      enable row level security;
alter table public.wishlists       enable row level security;
alter table public.orders          enable row level security;
alter table public.order_items     enable row level security;

-- ---- users ----
drop policy if exists "users self read"   on public.users;
drop policy if exists "users self update" on public.users;
drop policy if exists "users self insert" on public.users;
drop policy if exists "users admin read"  on public.users;

create policy "users self read"
  on public.users for select using (auth.uid() = id or public.is_admin());
create policy "users self update"
  on public.users for update using (auth.uid() = id);
create policy "users self insert"
  on public.users for insert with check (auth.uid() = id);

-- ---- categories (public read, admin write) ----
drop policy if exists "categories read"  on public.categories;
drop policy if exists "categories write" on public.categories;

create policy "categories read"
  on public.categories for select using (true);
create policy "categories write"
  on public.categories for all using (public.is_admin()) with check (public.is_admin());

-- ---- products (public read, admin write) ----
drop policy if exists "products read"  on public.products;
drop policy if exists "products write" on public.products;

create policy "products read"
  on public.products for select using (true);
create policy "products write"
  on public.products for all using (public.is_admin()) with check (public.is_admin());

-- ---- product_images (public read, admin write) ----
drop policy if exists "product_images read"  on public.product_images;
drop policy if exists "product_images write" on public.product_images;

create policy "product_images read"
  on public.product_images for select using (true);
create policy "product_images write"
  on public.product_images for all using (public.is_admin()) with check (public.is_admin());

-- ---- cart_items (owner only) ----
drop policy if exists "cart owner" on public.cart_items;
create policy "cart owner"
  on public.cart_items for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---- wishlists (owner only) ----
drop policy if exists "wishlist owner" on public.wishlists;
create policy "wishlist owner"
  on public.wishlists for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---- orders (owner read/insert, admin read/update) ----
drop policy if exists "orders owner read"   on public.orders;
drop policy if exists "orders owner insert" on public.orders;
drop policy if exists "orders admin all"    on public.orders;

create policy "orders owner read"
  on public.orders for select using (auth.uid() = user_id or public.is_admin());
create policy "orders owner insert"
  on public.orders for insert with check (auth.uid() = user_id);
create policy "orders admin all"
  on public.orders for update using (public.is_admin()) with check (public.is_admin());

-- ---- order_items (read if you own the order or admin; insert if you own the order) ----
drop policy if exists "order_items read"   on public.order_items;
drop policy if exists "order_items insert" on public.order_items;

create policy "order_items read"
  on public.order_items for select using (
    exists (
      select 1 from public.orders o
      where o.id = order_id and (o.user_id = auth.uid() or public.is_admin())
    )
  );
create policy "order_items insert"
  on public.order_items for insert with check (
    exists (
      select 1 from public.orders o
      where o.id = order_id and o.user_id = auth.uid()
    )
  );

-- =============================================================
-- STORAGE BUCKETS (public read)
-- =============================================================
insert into storage.buckets (id, name, public)
values
  ('product-images', 'product-images', true),
  ('category-images', 'category-images', true),
  ('avatars', 'avatars', true)
on conflict (id) do nothing;

-- Anyone can read; authenticated users can upload/update/delete in these buckets.
drop policy if exists "storage public read"   on storage.objects;
drop policy if exists "storage auth insert"   on storage.objects;
drop policy if exists "storage auth update"   on storage.objects;
drop policy if exists "storage auth delete"   on storage.objects;

create policy "storage public read"
  on storage.objects for select
  using (bucket_id in ('product-images', 'category-images', 'avatars'));

create policy "storage auth insert"
  on storage.objects for insert to authenticated
  with check (bucket_id in ('product-images', 'category-images', 'avatars'));

create policy "storage auth update"
  on storage.objects for update to authenticated
  using (bucket_id in ('product-images', 'category-images', 'avatars'));

create policy "storage auth delete"
  on storage.objects for delete to authenticated
  using (bucket_id in ('product-images', 'category-images', 'avatars'));
