import 'package:ecommerce/models/product.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'wishlist_item.freezed.dart';
part 'wishlist_item.g.dart';

@freezed
class WishlistItem with _$WishlistItem {
  const WishlistItem._();

  const factory WishlistItem({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'product_id') required String productId,
    @JsonKey(includeFromJson: false, includeToJson: false) Product? product,
  }) = _WishlistItem;

  factory WishlistItem.fromJson(Map<String, dynamic> json) =>
      _$WishlistItemFromJson(json);

  factory WishlistItem.fromRow(Map<String, dynamic> row) {
    final base = WishlistItem.fromJson(row);
    final productRow = row['products'];
    if (productRow is Map) {
      return base.copyWith(
        product: Product.fromRow(Map<String, dynamic>.from(productRow)),
      );
    }
    return base;
  }
}
