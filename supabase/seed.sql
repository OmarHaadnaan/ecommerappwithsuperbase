-- =============================================================
-- ShopVerse — Optional seed data (sample categories & products)
-- Run AFTER schema.sql, in: Supabase Dashboard -> SQL Editor.
-- Safe to re-run: it only inserts categories/products if empty.
-- =============================================================

insert into public.categories (name, image)
select * from (values
  ('Electronics', 'https://images.unsplash.com/photo-1498049794561-7780e7231661?w=400'),
  ('Fashion',     'https://images.unsplash.com/photo-1445205170230-053b83016050?w=400'),
  ('Shoes',       'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400'),
  ('Books',       'https://images.unsplash.com/photo-1512820790803-83ca734da794?w=400'),
  ('Home',        'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=400'),
  ('Sports',      'https://images.unsplash.com/photo-1517649763962-0c623066013b?w=400')
) as v(name, image)
where not exists (select 1 from public.categories);

-- Sample products (one per category) with a product image each.
do $$
declare
  electronics uuid;
  fashion     uuid;
  shoes       uuid;
  rec record;
  new_id uuid;
begin
  if exists (select 1 from public.products) then
    return;
  end if;

  select id into electronics from public.categories where name = 'Electronics' limit 1;
  select id into fashion     from public.categories where name = 'Fashion' limit 1;
  select id into shoes       from public.categories where name = 'Shoes' limit 1;

  for rec in
    select * from (values
      ('Wireless Headphones', 'Noise-cancelling over-ear headphones with 30h battery.', 129.99, 99.99, 40, electronics, 4.6, 132, true, 320, 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=600'),
      ('Smart Watch Pro', 'Fitness tracking, heart-rate & AMOLED display.', 199.00, 169.00, 25, electronics, 4.4, 88, true, 210, 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=600'),
      ('Classic Denim Jacket', 'Timeless unisex denim jacket, regular fit.', 79.50, null, 60, fashion, 4.2, 54, false, 140, 'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=600'),
      ('Running Sneakers', 'Lightweight breathable sneakers for daily runs.', 89.99, 69.99, 35, shoes, 4.7, 201, true, 410, 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600')
    ) as v(title, description, price, discount_price, stock, category_id, rating, reviews_count, is_featured, sales_count, image)
  loop
    insert into public.products
      (title, description, price, discount_price, stock, category_id, rating, reviews_count, is_featured, sales_count)
    values
      (rec.title, rec.description, rec.price, rec.discount_price, rec.stock, rec.category_id,
       rec.rating, rec.reviews_count, rec.is_featured, rec.sales_count)
    returning id into new_id;

    insert into public.product_images (product_id, image_url) values (new_id, rec.image);
  end loop;
end$$;
