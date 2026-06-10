import 'package:ecommerce/core/error/failure.dart';
import 'package:ecommerce/core/utils/formatters.dart';
import 'package:ecommerce/features/cart/providers/cart_provider.dart';
import 'package:ecommerce/features/wishlist/providers/wishlist_provider.dart';
import 'package:ecommerce/models/wishlist_item.dart';
import 'package:ecommerce/widgets/app_network_image.dart';
import 'package:ecommerce/widgets/app_snackbar.dart';
import 'package:ecommerce/widgets/state_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlist = ref.watch(wishlistControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: wishlist.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(wishlistControllerProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.favorite_border,
              title: 'No saved items',
              message: 'Tap the heart on any product to save it here.',
              action: FilledButton(
                onPressed: () => context.go('/home'),
                child: const Text('Explore products'),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async =>
                ref.invalidate(wishlistControllerProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _WishlistTile(item: items[i]),
            ),
          );
        },
      ),
    );
  }
}

class _WishlistTile extends ConsumerWidget {
  const _WishlistTile({required this.item});
  final WishlistItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final product = item.product;

    return InkWell(
      onTap: () => context.push('/product/${item.productId}'),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AppNetworkImage(
                url: product?.primaryImage,
                width: 80,
                height: 80,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product?.title ?? 'Product',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Formatters.price(product?.effectivePrice ?? 0),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  icon: Icon(Icons.delete_outline,
                      color: theme.colorScheme.error),
                  onPressed: () => ref
                      .read(wishlistControllerProvider.notifier)
                      .remove(item.productId),
                ),
                IconButton.filledTonal(
                  icon: const Icon(Icons.add_shopping_cart, size: 20),
                  onPressed: (product?.inStock ?? false)
                      ? () async {
                          try {
                            await ref
                                .read(cartControllerProvider.notifier)
                                .add(item.productId);
                            if (context.mounted) {
                              showAppSnackBar(context, 'Added to cart');
                            }
                          } on AppFailure catch (e) {
                            if (context.mounted) {
                              showAppSnackBar(context, e.message,
                                  isError: true);
                            }
                          }
                        }
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
