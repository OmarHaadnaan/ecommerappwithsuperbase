import 'package:ecommerce/features/auth/providers/auth_provider.dart';
import 'package:ecommerce/models/wishlist_item.dart';
import 'package:ecommerce/repositories/wishlist_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final wishlistControllerProvider =
    AsyncNotifierProvider<WishlistController, List<WishlistItem>>(
        WishlistController.new);

class WishlistController extends AsyncNotifier<List<WishlistItem>> {
  WishlistRepository get _repo => ref.read(wishlistRepositoryProvider);

  String? get _userId => ref.read(currentUserProvider)?.id;

  @override
  Future<List<WishlistItem>> build() async {
    final userId = ref.watch(currentUserProvider)?.id;
    if (userId == null) return [];
    return _repo.fetchWishlist(userId);
  }

  Future<void> _reload() async {
    final userId = _userId;
    if (userId == null) return;
    state = await AsyncValue.guard(() => _repo.fetchWishlist(userId));
  }

  Future<void> toggle(String productId) async {
    final userId = _userId;
    if (userId == null) return;
    final isSaved = (state.valueOrNull ?? [])
        .any((item) => item.productId == productId);
    if (isSaved) {
      await _repo.remove(userId: userId, productId: productId);
    } else {
      await _repo.add(userId: userId, productId: productId);
    }
    await _reload();
  }

  Future<void> remove(String productId) async {
    final userId = _userId;
    if (userId == null) return;
    await _repo.remove(userId: userId, productId: productId);
    await _reload();
  }
}

/// Whether the given product id is in the wishlist.
final isWishlistedProvider = Provider.family<bool, String>((ref, productId) {
  final items = ref.watch(wishlistControllerProvider).valueOrNull ?? [];
  return items.any((item) => item.productId == productId);
});
