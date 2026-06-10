import 'package:ecommerce/core/config/app_config.dart';
import 'package:ecommerce/core/constants/app_constants.dart';
import 'package:ecommerce/core/error/failure.dart';
import 'package:ecommerce/core/providers/supabase_providers.dart';
import 'package:ecommerce/mock/mock_repositories.dart';
import 'package:ecommerce/models/cart_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  if (AppConfig.useMockBackend) return ref.watch(mockCartRepositoryProvider);
  return SupabaseCartRepository(ref.watch(supabaseClientProvider));
});

abstract class CartRepository {
  Future<List<CartItem>> fetchCart(String userId);
  Future<void> addToCart({
    required String userId,
    required String productId,
    int quantity,
  });
  Future<void> updateQuantity({
    required String cartItemId,
    required int quantity,
  });
  Future<void> removeItem(String cartItemId);
  Future<void> clearCart(String userId);
}

class SupabaseCartRepository implements CartRepository {
  SupabaseCartRepository(this._client);

  final SupabaseClient _client;

  static const String _select =
      '*, products(*, product_images(image_url), categories(name))';

  @override
  Future<List<CartItem>> fetchCart(String userId) async {
    try {
      final data = await _client
          .from(Tables.cartItems)
          .select(_select)
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      return (data as List)
          .map((e) => CartItem.fromRow(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<void> addToCart({
    required String userId,
    required String productId,
    int quantity = 1,
  }) async {
    try {
      final existing = await _client
          .from(Tables.cartItems)
          .select('id, quantity')
          .eq('user_id', userId)
          .eq('product_id', productId)
          .maybeSingle();
      if (existing == null) {
        await _client.from(Tables.cartItems).insert({
          'user_id': userId,
          'product_id': productId,
          'quantity': quantity,
        });
      } else {
        await _client
            .from(Tables.cartItems)
            .update({'quantity': (existing['quantity'] as int) + quantity})
            .eq('id', existing['id']);
      }
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<void> updateQuantity({
    required String cartItemId,
    required int quantity,
  }) async {
    try {
      if (quantity <= 0) {
        await removeItem(cartItemId);
        return;
      }
      await _client
          .from(Tables.cartItems)
          .update({'quantity': quantity}).eq('id', cartItemId);
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<void> removeItem(String cartItemId) async {
    try {
      await _client.from(Tables.cartItems).delete().eq('id', cartItemId);
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<void> clearCart(String userId) async {
    try {
      await _client.from(Tables.cartItems).delete().eq('user_id', userId);
    } catch (e) {
      throw AppFailure.from(e);
    }
  }
}
