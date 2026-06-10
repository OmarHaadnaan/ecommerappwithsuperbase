import 'package:ecommerce/features/auth/providers/auth_provider.dart';
import 'package:ecommerce/features/categories/providers/category_provider.dart';
import 'package:ecommerce/features/products/providers/product_provider.dart';
import 'package:ecommerce/models/product.dart';
import 'package:ecommerce/widgets/category_card.dart';
import 'package:ecommerce/widgets/product_card.dart';
import 'package:ecommerce/widgets/section_header.dart';
import 'package:ecommerce/widgets/shimmer_loaders.dart';
import 'package:ecommerce/widgets/state_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(featuredProductsProvider);
    ref.invalidate(newArrivalsProvider);
    ref.invalidate(bestSellersProvider);
    ref.invalidate(categoriesProvider);
    await Future.wait([
      ref.read(featuredProductsProvider.future),
      ref.read(newArrivalsProvider.future),
      ref.read(bestSellersProvider.future),
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Hello, ${_firstName(user?.fullName)} 👋',
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700)),
                            Text(
                              'What are you looking for today?',
                              style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: () => context.push('/orders'),
                        icon: const Icon(Icons.receipt_long_outlined),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _SearchBar(
                    onTap: () => context.push('/products', extra: const {
                      'title': 'Search products',
                      'autofocus': true,
                    }),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: categories.when(
                  data: (items) => items.isEmpty
                      ? const SizedBox.shrink()
                      : SizedBox(
                          height: 104,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                            itemCount: items.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (_, i) => CategoryCircle(
                              category: items[i],
                              onTap: () => context.push('/products', extra: {
                                'title': items[i].name,
                                'categoryId': items[i].id,
                              }),
                            ),
                          ),
                        ),
                  loading: () => const SizedBox(
                    height: 104,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ),
              _HorizontalSection(
                title: 'Featured',
                provider: featuredProductsProvider,
              ),
              _HorizontalSection(
                title: 'New Arrivals',
                provider: newArrivalsProvider,
              ),
              _HorizontalSection(
                title: 'Best Sellers',
                provider: bestSellersProvider,
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }

  String _firstName(String? name) {
    if (name == null || name.trim().isEmpty) return 'there';
    return name.trim().split(' ').first;
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(Icons.search, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 12),
            Text(
              'Search products...',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _HorizontalSection extends ConsumerWidget {
  const _HorizontalSection({required this.title, required this.provider});

  final String title;
  final ProviderListenable<AsyncValue<List<Product>>> provider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(provider);
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: title,
            onSeeAll: () => context.push('/products',
                extra: {'title': title, 'sort': title}),
          ),
          state.when(
            loading: () => const HorizontalListShimmer(),
            error: (e, _) => SizedBox(
              height: 120,
              child: ErrorView(message: e.toString()),
            ),
            data: (products) {
              if (products.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text('No products yet.'),
                );
              }
              return SizedBox(
                height: 248,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: products.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (_, i) => SizedBox(
                    width: 160,
                    child: ProductCard(product: products[i]),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
