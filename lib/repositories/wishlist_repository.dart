import 'package:ecommerce/core/config/app_config.dart';
import 'package:ecommerce/core/constants/app_constants.dart';
import 'package:ecommerce/core/error/failure.dart';
import 'package:ecommerce/core/providers/supabase_providers.dart';
import 'package:ecommerce/mock/mock_repositories.dart';
import 'package:ecommerce/models/wishlist_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final wishlistRepositoryProvider = Provider<WishlistRepository>((ref) {
  if (AppConfig.useMockBackend) {
    return ref.watch(mockWishlistRepositoryProvider);
  }
  return SupabaseWishlistRepository(ref.watch(supabaseClientProvider));
});

abstract class WishlistRepository {
  Future<List<WishlistItem>> fetchWishlist(String userId);
  Future<void> add({required String userId, required String productId});
  Future<void> remove({required String userId, required String productId});
}

class SupabaseWishlistRepository implements WishlistRepository {
  SupabaseWishlistRepository(this._client);

  final SupabaseClient _client;

  static const String _select =
      '*, products(*, product_images(image_url), categories(name))';

  @override
  Future<List<WishlistItem>> fetchWishlist(String userId) async {
    try {
      final data = await _client
          .from(Tables.wishlists)
          .select(_select)
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      return (data as List)
          .map((e) => WishlistItem.fromRow(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<void> add({
    required String userId,
    required String productId,
  }) async {
    try {
      await _client.from(Tables.wishlists).upsert(
        {'user_id': userId, 'product_id': productId},
        onConflict: 'user_id,product_id',
      );
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<void> remove({
    required String userId,
    required String productId,
  }) async {
    try {
      await _client
          .from(Tables.wishlists)
          .delete()
          .eq('user_id', userId)
          .eq('product_id', productId);
    } catch (e) {
      throw AppFailure.from(e);
    }
  }
}
