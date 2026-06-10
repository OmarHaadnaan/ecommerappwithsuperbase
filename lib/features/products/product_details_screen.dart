import 'package:carousel_slider/carousel_slider.dart';
import 'package:ecommerce/core/error/failure.dart';
import 'package:ecommerce/core/utils/formatters.dart';
import 'package:ecommerce/features/cart/providers/cart_provider.dart';
import 'package:ecommerce/features/wishlist/providers/wishlist_provider.dart';
import 'package:ecommerce/models/product.dart';
import 'package:ecommerce/features/products/providers/product_provider.dart';
import 'package:ecommerce/widgets/app_network_image.dart';
import 'package:ecommerce/widgets/app_snackbar.dart';
import 'package:ecommerce/widgets/rating_stars.dart';
import 'package:ecommerce/widgets/state_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState
    extends ConsumerState<ProductDetailsScreen> {
  int _carouselIndex = 0;
  bool _adding = false;

  Future<void> _addToCart(Product product) async {
    setState(() => _adding = true);
    try {
      await ref.read(cartControllerProvider.notifier).add(product.id);
      if (mounted) showAppSnackBar(context, 'Added to cart');
    } on AppFailure catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productDetailProvider(widget.productId));

    return Scaffold(
      body: productAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Scaffold(
          appBar: AppBar(),
          body: ErrorView(
            message: e.toString(),
            onRetry: () =>
                ref.invalidate(productDetailProvider(widget.productId)),
          ),
        ),
        data: (product) => _buildContent(context, product),
      ),
      bottomNavigationBar: productAsync.maybeWhen(
        data: (product) => _buildBottomBar(context, product),
        orElse: () => null,
      ),
    );
  }

  Widget _buildContent(BuildContext context, Product product) {
    final theme = Theme.of(context);
    final images = product.images.isEmpty ? <String?>[null] : product.images;
    final isWishlisted = ref.watch(isWishlistedProvider(product.id));

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 360,
          leading: const _CircleBackButton(),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: CircleAvatar(
                backgroundColor:
                    theme.colorScheme.surface.withValues(alpha: 0.9),
                child: IconButton(
                  icon: Icon(
                    isWishlisted ? Icons.favorite : Icons.favorite_border,
                    color: isWishlisted ? theme.colorScheme.error : null,
                  ),
                  onPressed: () => ref
                      .read(wishlistControllerProvider.notifier)
                      .toggle(product.id),
                ),
              ),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                CarouselSlider(
                  options: CarouselOptions(
                    viewportFraction: 1,
                    height: double.infinity,
                    onPageChanged: (i, _) =>
                        setState(() => _carouselIndex = i),
                  ),
                  items: [
                    for (final url in images)
                      AppNetworkImage(url: url, fit: BoxFit.cover),
                  ],
                ),
                if (images.length > 1)
                  Positioned(
                    bottom: 16,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: AnimatedSmoothIndicator(
                        activeIndex: _carouselIndex,
                        count: images.length,
                        effect: WormEffect(
                          dotHeight: 8,
                          dotWidth: 8,
                          activeDotColor: theme.colorScheme.primary,
                          dotColor:
                              theme.colorScheme.surface.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (product.categoryName != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer
                          .withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(product.categoryName!,
                        style: theme.textTheme.labelMedium),
                  ),
                const SizedBox(height: 12),
                Text(product.title,
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    RatingStars(rating: product.rating, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      '${product.rating.toStringAsFixed(1)} '
                      '(${product.reviewsCount} reviews)',
                      style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Formatters.price(product.effectivePrice),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    if (product.hasDiscount) ...[
                      const SizedBox(width: 10),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          Formatters.price(product.price),
                          style: theme.textTheme.titleMedium?.copyWith(
                            decoration: TextDecoration.lineThrough,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('-${product.discountPercent}%',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onErrorContainer,
                                fontWeight: FontWeight.w700,
                              )),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
                _StockChip(product: product),
                const SizedBox(height: 22),
                Text('Description',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(
                  product.description.isEmpty
                      ? 'No description provided.'
                      : product.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.6,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(BuildContext context, Product product) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Row(
          children: [
            OutlinedButton(
              onPressed: () => ref
                  .read(wishlistControllerProvider.notifier)
                  .toggle(product.id),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(56, 54),
                padding: EdgeInsets.zero,
              ),
              child: Icon(
                ref.watch(isWishlistedProvider(product.id))
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: theme.colorScheme.error,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: (!product.inStock || _adding)
                    ? null
                    : () => _addToCart(product),
                icon: _adding
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      )
                    : const Icon(Icons.shopping_cart_outlined),
                label: Text(product.inStock ? 'Add to cart' : 'Out of stock'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StockChip extends StatelessWidget {
  const _StockChip({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inStock = product.inStock;
    return Row(
      children: [
        Icon(
          inStock ? Icons.check_circle : Icons.cancel,
          size: 18,
          color: inStock ? Colors.green : theme.colorScheme.error,
        ),
        const SizedBox(width: 6),
        Text(
          inStock ? 'In stock (${product.stock} available)' : 'Out of stock',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: inStock ? Colors.green : theme.colorScheme.error,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _CircleBackButton extends StatelessWidget {
  const _CircleBackButton();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(8),
      child: CircleAvatar(
        backgroundColor: theme.colorScheme.surface.withValues(alpha: 0.9),
        child: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/home'),
        ),
      ),
    );
  }
}
