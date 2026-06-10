import 'package:ecommerce/core/constants/app_constants.dart';
import 'package:ecommerce/features/auth/providers/auth_provider.dart';
import 'package:ecommerce/models/cart_item.dart';
import 'package:ecommerce/repositories/cart_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final cartControllerProvider =
    AsyncNotifierProvider<CartController, List<CartItem>>(CartController.new);

class CartController extends AsyncNotifier<List<CartItem>> {
  CartRepository get _repo => ref.read(cartRepositoryProvider);

  String? get _userId => ref.read(currentUserProvider)?.id;

  @override
  Future<List<CartItem>> build() async {
    final userId = ref.watch(currentUserProvider)?.id;
    if (userId == null) return [];
    return _repo.fetchCart(userId);
  }

  Future<void> _reload() async {
    final userId = _userId;
    if (userId == null) return;
    state = await AsyncValue.guard(() => _repo.fetchCart(userId));
  }

  Future<void> add(String productId, {int quantity = 1}) async {
    final userId = _userId;
    if (userId == null) return;
    await _repo.addToCart(
      userId: userId,
      productId: productId,
      quantity: quantity,
    );
    await _reload();
  }

  Future<void> updateQuantity(String cartItemId, int quantity) async {
    await _repo.updateQuantity(cartItemId: cartItemId, quantity: quantity);
    await _reload();
  }

  Future<void> remove(String cartItemId) async {
    await _repo.removeItem(cartItemId);
    await _reload();
  }

  Future<void> clear() async {
    final userId = _userId;
    if (userId == null) return;
    await _repo.clearCart(userId);
    await _reload();
  }
}

/// Number of distinct line items (used for the cart badge).
final cartCountProvider = Provider<int>((ref) {
  final items = ref.watch(cartControllerProvider).valueOrNull ?? [];
  return items.fold<int>(0, (sum, item) => sum + item.quantity);
});

final cartSubtotalProvider = Provider<double>((ref) {
  final items = ref.watch(cartControllerProvider).valueOrNull ?? [];
  return items.fold<double>(0, (sum, item) => sum + item.lineTotal);
});

/// Shipping is free above the threshold, otherwise a flat fee.
final cartShippingProvider = Provider<double>((ref) {
  final subtotal = ref.watch(cartSubtotalProvider);
  if (subtotal <= 0 || subtotal >= AppConstants.freeShippingThreshold) {
    return 0;
  }
  return AppConstants.shippingFee;
});

final cartTotalProvider = Provider<double>((ref) {
  return ref.watch(cartSubtotalProvider) + ref.watch(cartShippingProvider);
});
