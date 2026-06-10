import 'package:ecommerce/models/product.dart';
import 'package:ecommerce/repositories/product_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final featuredProductsProvider = FutureProvider<List<Product>>((ref) async {
  return ref.watch(productRepositoryProvider).fetchFeatured();
});

final newArrivalsProvider = FutureProvider<List<Product>>((ref) async {
  return ref.watch(productRepositoryProvider).fetchNewArrivals();
});

final bestSellersProvider = FutureProvider<List<Product>>((ref) async {
  return ref.watch(productRepositoryProvider).fetchBestSellers();
});

/// Single product detail by id.
final productDetailProvider =
    FutureProvider.family<Product, String>((ref, id) async {
  return ref.watch(productRepositoryProvider).fetchProductById(id);
});

/// Arguments for filtering the product catalog.
class ProductQuery {
  const ProductQuery({this.categoryId, this.search});

  final String? categoryId;
  final String? search;

  @override
  bool operator ==(Object other) =>
      other is ProductQuery &&
      other.categoryId == categoryId &&
      other.search == search;

  @override
  int get hashCode => Object.hash(categoryId, search);
}

final productListProvider =
    FutureProvider.family<List<Product>, ProductQuery>((ref, query) async {
  return ref.watch(productRepositoryProvider).fetchProducts(
        categoryId: query.categoryId,
        search: query.search,
      );
});
