import 'package:ecommerce/features/admin/admin_categories_screen.dart';
import 'package:ecommerce/features/admin/admin_dashboard_screen.dart';
import 'package:ecommerce/features/admin/admin_orders_screen.dart';
import 'package:ecommerce/features/admin/admin_product_form_screen.dart';
import 'package:ecommerce/features/admin/admin_products_screen.dart';
import 'package:ecommerce/features/auth/login_screen.dart';
import 'package:ecommerce/features/auth/providers/auth_provider.dart';
import 'package:ecommerce/features/auth/register_screen.dart';
import 'package:ecommerce/features/auth/splash_screen.dart';
import 'package:ecommerce/features/cart/cart_screen.dart';
import 'package:ecommerce/features/categories/categories_screen.dart';
import 'package:ecommerce/features/checkout/checkout_screen.dart';
import 'package:ecommerce/features/home/home_screen.dart';
import 'package:ecommerce/features/main_scaffold.dart';
import 'package:ecommerce/features/orders/orders_screen.dart';
import 'package:ecommerce/features/products/product_details_screen.dart';
import 'package:ecommerce/features/products/products_screen.dart';
import 'package:ecommerce/features/profile/change_password_screen.dart';
import 'package:ecommerce/features/profile/edit_profile_screen.dart';
import 'package:ecommerce/features/profile/profile_screen.dart';
import 'package:ecommerce/features/wishlist/wishlist_screen.dart';
import 'package:ecommerce/models/product.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final _rootKey = GlobalKey<NavigatorState>();
final _shellKey = GlobalKey<NavigatorState>();

/// Builds the app router and reacts to authentication changes.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.onDispose(refresh.dispose);
  ref.listen(authControllerProvider, (_, __) => refresh.value++);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final location = state.matchedLocation;

      final resolving = auth.isLoading && !auth.hasValue;
      if (resolving) {
        return location == '/splash' ? null : '/splash';
      }

      final user = auth.valueOrNull;
      final loggedIn = user != null;
      final onAuthPages = location == '/login' || location == '/register';

      if (!loggedIn) {
        return onAuthPages ? null : '/login';
      }

      if (onAuthPages || location == '/splash') {
        return '/home';
      }

      if (location.startsWith('/admin') && !user.isAdmin) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (_, __) => const RegisterScreen(),
      ),

      // Main customer shell with bottom navigation.
      StatefulShellRoute.indexedStack(
        builder: (_, __, navigationShell) =>
            MainScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            navigatorKey: _shellKey,
            routes: [
              GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/categories',
                builder: (_, __) => const CategoriesScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/cart', builder: (_, __) => const CartScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/wishlist',
                builder: (_, __) => const WishlistScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/profile',
                builder: (_, __) => const ProfileScreen()),
          ]),
        ],
      ),

      GoRoute(
        path: '/product/:id',
        parentNavigatorKey: _rootKey,
        builder: (_, state) =>
            ProductDetailsScreen(productId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/products',
        parentNavigatorKey: _rootKey,
        builder: (_, state) {
          final extra = (state.extra as Map?) ?? const {};
          return ProductsScreen(
            title: extra['title'] as String? ?? 'Products',
            categoryId: extra['categoryId'] as String?,
            autofocus: extra['autofocus'] as bool? ?? false,
          );
        },
      ),
      GoRoute(
        path: '/checkout',
        parentNavigatorKey: _rootKey,
        builder: (_, __) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/orders',
        parentNavigatorKey: _rootKey,
        builder: (_, __) => const OrdersScreen(),
      ),
      GoRoute(
        path: '/profile/edit',
        parentNavigatorKey: _rootKey,
        builder: (_, __) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/profile/change-password',
        parentNavigatorKey: _rootKey,
        builder: (_, __) => const ChangePasswordScreen(),
      ),

      // Admin.
      GoRoute(
        path: '/admin',
        parentNavigatorKey: _rootKey,
        builder: (_, __) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: '/admin/products',
        parentNavigatorKey: _rootKey,
        builder: (_, __) => const AdminProductsScreen(),
      ),
      GoRoute(
        path: '/admin/products/new',
        parentNavigatorKey: _rootKey,
        builder: (_, __) => const AdminProductFormScreen(),
      ),
      GoRoute(
        path: '/admin/products/edit',
        parentNavigatorKey: _rootKey,
        builder: (_, state) =>
            AdminProductFormScreen(product: state.extra as Product?),
      ),
      GoRoute(
        path: '/admin/categories',
        parentNavigatorKey: _rootKey,
        builder: (_, __) => const AdminCategoriesScreen(),
      ),
      GoRoute(
        path: '/admin/orders',
        parentNavigatorKey: _rootKey,
        builder: (_, __) => const AdminOrdersScreen(),
      ),
    ],
    errorBuilder: (_, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.uri}')),
    ),
  );
});
