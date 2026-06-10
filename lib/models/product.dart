import 'package:freezed_annotation/freezed_annotation.dart';

part 'product.freezed.dart';
part 'product.g.dart';

@freezed
class Product with _$Product {
  const Product._();

  const factory Product({
    required String id,
    required String title,
    @Default('') String description,
    required double price,
    @JsonKey(name: 'discount_price') double? discountPrice,
    @Default(0) int stock,
    @JsonKey(name: 'category_id') String? categoryId,
    @Default(0) double rating,
    @JsonKey(name: 'reviews_count') @Default(0) int reviewsCount,
    @JsonKey(name: 'is_featured') @Default(false) bool isFeatured,
    @JsonKey(name: 'sales_count') @Default(0) int salesCount,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    // Resolved from joins, not stored directly on the products row.
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default(<String>[])
    List<String> images,
    @JsonKey(includeFromJson: false, includeToJson: false) String? categoryName,
  }) = _Product;

  factory Product.fromJson(Map<String, dynamic> json) =>
      _$ProductFromJson(json);

  /// Builds a [Product] from a Supabase row that may embed
  /// `product_images` and `categories` relations.
  factory Product.fromRow(Map<String, dynamic> row) {
    final base = Product.fromJson(row);
    final imagesRaw = row['product_images'];
    final images = <String>[];
    if (imagesRaw is List) {
      for (final item in imagesRaw) {
        final url = (item as Map)['image_url'];
        if (url is String) images.add(url);
      }
    }
    String? categoryName;
    final cat = row['categories'];
    if (cat is Map && cat['name'] is String) {
      categoryName = cat['name'] as String;
    }
    return base.copyWith(images: images, categoryName: categoryName);
  }

  bool get hasDiscount => discountPrice != null && discountPrice! < price;

  double get effectivePrice => hasDiscount ? discountPrice! : price;

  int get discountPercent =>
      hasDiscount ? (((price - discountPrice!) / price) * 100).round() : 0;

  bool get inStock => stock > 0;

  String? get primaryImage => images.isNotEmpty ? images.first : null;
}
