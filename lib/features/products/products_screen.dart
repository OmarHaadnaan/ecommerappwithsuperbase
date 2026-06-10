import 'package:ecommerce/features/products/providers/product_provider.dart';
import 'package:ecommerce/widgets/product_card.dart';
import 'package:ecommerce/widgets/section_header.dart';
import 'package:ecommerce/widgets/shimmer_loaders.dart';
import 'package:ecommerce/widgets/state_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Catalog screen used for search results and category browsing.
class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({
    super.key,
    this.title = 'Products',
    this.categoryId,
    this.autofocus = false,
  });

  final String title;
  final String? categoryId;
  final bool autofocus;

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  String _search = '';

  @override
  void initState() {
    super.initState();
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _focusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ProductQuery(
      categoryId: widget.categoryId,
      search: _search.isEmpty ? null : _search,
    );
    final products = ref.watch(productListProvider(query));

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              textInputAction: TextInputAction.search,
              onChanged: (value) => setState(() => _search = value),
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _search = '');
                        },
                      ),
              ),
            ),
          ),
          Expanded(
            child: products.when(
              loading: () => const ProductGridShimmer(itemCount: 8),
              error: (e, _) => ErrorView(
                message: e.toString(),
                onRetry: () =>
                    ref.invalidate(productListProvider(query)),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const EmptyState(
                    icon: Icons.search_off,
                    title: 'No products found',
                    message: 'Try a different search or category.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async =>
                      ref.invalidate(productListProvider(query)),
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: responsiveColumns(context),
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.62,
                    ),
                    itemCount: items.length,
                    itemBuilder: (_, i) => ProductCard(product: items[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
