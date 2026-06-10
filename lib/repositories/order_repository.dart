import 'package:ecommerce/core/config/app_config.dart';
import 'package:ecommerce/core/constants/app_constants.dart';
import 'package:ecommerce/core/error/failure.dart';
import 'package:ecommerce/core/providers/supabase_providers.dart';
import 'package:ecommerce/mock/mock_repositories.dart';
import 'package:ecommerce/models/cart_item.dart';
import 'package:ecommerce/models/order.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  if (AppConfig.useMockBackend) return ref.watch(mockOrderRepositoryProvider);
  return SupabaseOrderRepository(ref.watch(supabaseClientProvider));
});

abstract class OrderRepository {
  Future<OrderModel> placeOrder({
    required String userId,
    required List<CartItem> items,
    required String fullName,
    required String phone,
    required String address,
    required String city,
    String? notes,
    required double shippingFee,
  });
  Future<OrderModel> fetchOrderById(String id);
  Future<List<OrderModel>> fetchUserOrders(String userId);
  Future<List<OrderModel>> fetchAllOrders({String? status});
  Future<void> updateStatus({required String orderId, required String status});
}

class SupabaseOrderRepository implements OrderRepository {
  SupabaseOrderRepository(this._client);

  final SupabaseClient _client;

  static const String _select =
      '*, order_items(*, products(*, product_images(image_url)))';

  @override
  Future<OrderModel> placeOrder({
    required String userId,
    required List<CartItem> items,
    required String fullName,
    required String phone,
    required String address,
    required String city,
    String? notes,
    required double shippingFee,
  }) async {
    try {
      final subtotal =
          items.fold<double>(0, (sum, item) => sum + item.lineTotal);
      final total = subtotal + shippingFee;

      final orderRow = await _client
          .from(Tables.orders)
          .insert({
            'user_id': userId,
            'full_name': fullName,
            'phone': phone,
            'shipping_address': address,
            'city': city,
            'notes': notes,
            'shipping_fee': shippingFee,
            'total_amount': total,
            'status': OrderStatus.pending,
          })
          .select()
          .single();

      final orderId = orderRow['id'] as String;

      final orderItems = items
          .map((item) => {
                'order_id': orderId,
                'product_id': item.productId,
                'quantity': item.quantity,
                'price': item.product?.effectivePrice ?? 0,
              })
          .toList();
      await _client.from(Tables.orderItems).insert(orderItems);

      await _client.from(Tables.cartItems).delete().eq('user_id', userId);

      return fetchOrderById(orderId);
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<OrderModel> fetchOrderById(String id) async {
    try {
      final data = await _client
          .from(Tables.orders)
          .select(_select)
          .eq('id', id)
          .single();
      return OrderModel.fromRow(data);
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<List<OrderModel>> fetchUserOrders(String userId) async {
    try {
      final data = await _client
          .from(Tables.orders)
          .select(_select)
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      return (data as List)
          .map((e) => OrderModel.fromRow(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<List<OrderModel>> fetchAllOrders({String? status}) async {
    try {
      var query = _client.from(Tables.orders).select(_select);
      if (status != null) {
        query = query.eq('status', status);
      }
      final data = await query.order('created_at', ascending: false);
      return (data as List)
          .map((e) => OrderModel.fromRow(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<void> updateStatus({
    required String orderId,
    required String status,
  }) async {
    try {
      await _client
          .from(Tables.orders)
          .update({'status': status}).eq('id', orderId);
    } catch (e) {
      throw AppFailure.from(e);
    }
  }
}
