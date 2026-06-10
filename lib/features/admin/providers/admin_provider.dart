import 'package:ecommerce/models/order.dart';
import 'package:ecommerce/models/product.dart';
import 'package:ecommerce/repositories/admin_repository.dart';
import 'package:ecommerce/repositories/order_repository.dart';
import 'package:ecommerce/repositories/product_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final adminStatsProvider = FutureProvider<AdminStats>((ref) async {
  return ref.watch(adminRepositoryProvider).fetchStats();
});

/// All products for admin management.
final adminProductsProvider = FutureProvider<List<Product>>((ref) async {
  return ref.watch(productRepositoryProvider).fetchProducts(limit: 200);
});

/// All orders, optionally filtered by status (null = all statuses).
final adminOrdersProvider =
    FutureProvider.family<List<OrderModel>, String?>((ref, status) async {
  return ref.watch(orderRepositoryProvider).fetchAllOrders(status: status);
});
