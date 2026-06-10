import 'package:ecommerce/core/config/app_config.dart';
import 'package:ecommerce/core/constants/app_constants.dart';
import 'package:ecommerce/core/error/failure.dart';
import 'package:ecommerce/core/providers/supabase_providers.dart';
import 'package:ecommerce/mock/mock_repositories.dart';
import 'package:ecommerce/models/product.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  if (AppConfig.useMockBackend) {
    return ref.watch(mockProductRepositoryProvider);
  }
  return SupabaseProductRepository(ref.watch(supabaseClientProvider));
});

abstract class ProductRepository {
  Future<List<Product>> fetchProducts({
    String? categoryId,
    String? search,
    int limit,
  });
  Future<List<Product>> fetchFeatured({int limit});
  Future<List<Product>> fetchNewArrivals({int limit});
  Future<List<Product>> fetchBestSellers({int limit});
  Future<Product> fetchProductById(String id);
  Future<Product> createProduct({
    required String title,
    required String description,
    required double price,
    double? discountPrice,
    required int stock,
    String? categoryId,
    bool isFeatured,
    List<String> imageUrls,
  });
  Future<Product> updateProduct({
    required String id,
    required String title,
    required String description,
    required double price,
    double? discountPrice,
    required int stock,
    String? categoryId,
    bool isFeatured,
    List<String>? imageUrls,
  });
  Future<void> deleteProduct(String id);
}

class SupabaseProductRepository implements ProductRepository {
  SupabaseProductRepository(this._client);

  final SupabaseClient _client;

  static const String _select =
      '*, product_images(image_url), categories(name)';

  List<Product> _mapRows(dynamic data) => (data as List)
      .map((e) => Product.fromRow(e as Map<String, dynamic>))
      .toList();

  @override
  Future<List<Product>> fetchProducts({
    String? categoryId,
    String? search,
    int limit = 50,
  }) async {
    try {
      var query = _client.from(Tables.products).select(_select);
      if (categoryId != null) {
        query = query.eq('category_id', categoryId);
      }
      if (search != null && search.trim().isNotEmpty) {
        query = query.ilike('title', '%${search.trim()}%');
      }
      final data =
          await query.order('created_at', ascending: false).limit(limit);
      return _mapRows(data);
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<List<Product>> fetchFeatured({int limit = 10}) async {
    try {
      final data = await _client
          .from(Tables.products)
          .select(_select)
          .eq('is_featured', true)
          .order('created_at', ascending: false)
          .limit(limit);
      return _mapRows(data);
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<List<Product>> fetchNewArrivals({int limit = 10}) async {
    try {
      final data = await _client
          .from(Tables.products)
          .select(_select)
          .order('created_at', ascending: false)
          .limit(limit);
      return _mapRows(data);
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<List<Product>> fetchBestSellers({int limit = 10}) async {
    try {
      final data = await _client
          .from(Tables.products)
          .select(_select)
          .order('sales_count', ascending: false)
          .limit(limit);
      return _mapRows(data);
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<Product> fetchProductById(String id) async {
    try {
      final data = await _client
          .from(Tables.products)
          .select(_select)
          .eq('id', id)
          .single();
      return Product.fromRow(data);
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<Product> createProduct({
    required String title,
    required String description,
    required double price,
    double? discountPrice,
    required int stock,
    String? categoryId,
    bool isFeatured = false,
    List<String> imageUrls = const [],
  }) async {
    try {
      final inserted = await _client
          .from(Tables.products)
          .insert({
            'title': title,
            'description': description,
            'price': price,
            'discount_price': discountPrice,
            'stock': stock,
            'category_id': categoryId,
            'is_featured': isFeatured,
          })
          .select()
          .single();
      final productId = inserted['id'] as String;
      await _replaceImages(productId, imageUrls);
      return fetchProductById(productId);
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<Product> updateProduct({
    required String id,
    required String title,
    required String description,
    required double price,
    double? discountPrice,
    required int stock,
    String? categoryId,
    bool isFeatured = false,
    List<String>? imageUrls,
  }) async {
    try {
      await _client.from(Tables.products).update({
        'title': title,
        'description': description,
        'price': price,
        'discount_price': discountPrice,
        'stock': stock,
        'category_id': categoryId,
        'is_featured': isFeatured,
      }).eq('id', id);
      if (imageUrls != null) {
        await _replaceImages(id, imageUrls);
      }
      return fetchProductById(id);
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<void> deleteProduct(String id) async {
    try {
      await _client.from(Tables.products).delete().eq('id', id);
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  Future<void> _replaceImages(String productId, List<String> urls) async {
    await _client
        .from(Tables.productImages)
        .delete()
        .eq('product_id', productId);
    if (urls.isEmpty) return;
    final rows = urls
        .map((url) => {'product_id': productId, 'image_url': url})
        .toList();
    await _client.from(Tables.productImages).insert(rows);
  }
}
