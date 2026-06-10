# ShopVerse — Flutter + Supabase E-Commerce MVP

A production-ready, medium-level MVP e-commerce app built with **Flutter** and **Supabase**, featuring a full customer storefront and an admin panel.

Built with Clean Architecture, **Riverpod** state management, **GoRouter**, **Freezed** models, Material 3, responsive UI, shimmer loading, pull-to-refresh, and proper loading / empty / error states.

---

## Features

### Customer
- **Auth** — register, login, logout, change password (Supabase Auth)
- **Home** — greeting, search, category strip, Featured / New Arrivals / Best Sellers carousels
- **Categories** — Electronics, Fashion, Shoes, Books, Home, Sports (data-driven)
- **Product details** — image carousel, price/discount, rating & reviews, stock status, add to cart / wishlist
- **Cart** — add, remove, update quantity, live subtotal / shipping / total, checkout
- **Wishlist** — save / remove products, quick add-to-cart
- **Checkout** — shipping form (name, phone, address, city, notes) + order summary
- **Orders** — tabs for Pending / Processing / Delivered / Cancelled
- **Profile** — info, edit profile (with avatar upload), change password, order history, logout

### Admin (visible to users with `is_admin = true`)
- **Dashboard** — total products, orders, users, revenue
- **Product management** — create / edit / delete, multi-image upload, featured flag
- **Category management** — create / update / delete with image
- **Order management** — view all orders, update status

---

## Tech Stack
| Concern | Choice |
| --- | --- |
| Framework | Flutter (Material 3) |
| Backend | Supabase (Auth, Postgres, Storage, Realtime-ready) |
| State | Riverpod (`AsyncNotifier`, `FutureProvider`) |
| Routing | GoRouter (`StatefulShellRoute` for tabs) |
| Models | Freezed + json_serializable |
| Images | cached_network_image, image_picker |
| UX | shimmer, smooth_page_indicator, carousel_slider, google_fonts |

---

## Project Structure

```
lib/
├── core/
│   ├── config/        # Supabase config (url / key / buckets)
│   ├── constants/     # app + table + order-status constants
│   ├── error/         # AppFailure normalization
│   ├── providers/     # supabaseClientProvider
│   ├── router/        # GoRouter + auth-aware redirects
│   ├── theme/         # Material 3 theme
│   └── utils/         # formatters & validators
├── models/            # Freezed models (user, category, product, cart, ...)
├── repositories/      # Data access (auth, product, category, cart, ...)
├── features/
│   ├── auth/  home/  products/  categories/  cart/  wishlist/
│   ├── checkout/  orders/  profile/  admin/
│   └── main_scaffold.dart   # bottom-nav shell
├── widgets/           # Reusable UI (cards, shimmer, states, fields)
└── main.dart
supabase/
├── schema.sql         # tables, RLS, triggers, storage buckets
└── seed.sql           # optional sample data
```

---

## Step-by-Step Setup

### 1. Prerequisites
- Flutter SDK 3.35+ (Dart 3.9+) — `flutter --version`
- A free [Supabase](https://supabase.com) account

### 2. Create the Supabase project
1. Go to [app.supabase.com](https://app.supabase.com) → **New project**.
2. Wait for it to provision, then open **Project Settings → API** and copy:
   - **Project URL**
   - **anon public** key

### 3. Create the database schema
1. In the dashboard open **SQL Editor → New query**.
2. Paste the contents of [`supabase/schema.sql`](supabase/schema.sql) and **Run**.
   - This creates all tables, the `order_status` enum, Row Level Security policies, a trigger that auto-creates a profile row on sign-up, and the three public storage buckets.
3. (Optional) Run [`supabase/seed.sql`](supabase/seed.sql) to insert sample categories & products.

### 4. Storage
`schema.sql` already creates the buckets `product-images`, `category-images`, and `avatars` (public read, authenticated write). No manual steps needed. If you prefer the UI: **Storage → New bucket → public**.

### 5. Auth configuration
- **Authentication → Providers → Email** is enabled by default.
- For the smoothest local testing, **disable "Confirm email"** under
  **Authentication → Sign In / Providers → Email** so new sign-ups get a session immediately. (If left on, users must confirm via email before signing in.)

### 6. Configure the app credentials
Open `lib/core/config/supabase_config.dart` and replace the defaults, **or** (recommended) pass them at run time with `--dart-define` so secrets stay out of source control:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_PUBLIC_KEY
```

### 7. Install & generate code
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```
> Re-run the `build_runner` command whenever you change a Freezed model.

### 8. Run
```bash
flutter run
```

---

## Becoming an Admin
The admin panel appears in **Profile** only for users with `is_admin = true`.

1. Register a normal account in the app.
2. In Supabase **SQL Editor**, promote it:
   ```sql
   update public.users set is_admin = true where email = 'you@example.com';
   ```
3. Restart / re-login. The **Admin Dashboard** entry now appears in Profile.

---

## How It Fits Together
- **Repositories** wrap all Supabase calls and convert errors into a friendly `AppFailure`.
- **Riverpod providers** expose repositories and hold UI state (`cartControllerProvider`, `wishlistControllerProvider`, `authControllerProvider`, etc.).
- **GoRouter** (`routerProvider`) redirects based on auth state: unauthenticated → `/login`, authenticated → tabbed shell, and guards `/admin/*` routes to admins only.
- **Freezed models** parse Supabase rows, including embedded relations (`product_images`, `categories`, `order_items`).

---

## Security Notes
- Row Level Security is enabled on every table.
- Customers can only read/write their own cart, wishlist, and orders.
- Categories, products & images are public-read but admin-write (enforced by the `is_admin()` SQL function).
- Never ship the **service_role** key in the app — only the anon/publishable key belongs on the client.

---

## Useful Commands
```bash
flutter pub get                                   # install deps
dart run build_runner watch -d                    # regenerate models on save
flutter analyze                                    # static analysis
flutter test                                       # run tests
flutter build apk --release                        # Android release build
```
