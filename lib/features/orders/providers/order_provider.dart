import 'package:ecommerce/features/auth/providers/auth_provider.dart';
import 'package:ecommerce/models/order.dart';
import 'package:ecommerce/repositories/order_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Orders belonging to the signed-in customer.
final userOrdersProvider = FutureProvider<List<OrderModel>>((ref) async {
  final userId = ref.watch(currentUserProvider)?.id;
  if (userId == null) return [];
  return ref.watch(orderRepositoryProvider).fetchUserOrders(userId);
});
