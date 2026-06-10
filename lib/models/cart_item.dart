import 'package:ecommerce/models/product.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'cart_item.freezed.dart';
part 'cart_item.g.dart';

@freezed
class CartItem with _$CartItem {
  const CartItem._();

  const factory CartItem({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'product_id') required String productId,
    @Default(1) int quantity,
    @JsonKey(includeFromJson: false, includeToJson: false) Product? product,
  }) = _CartItem;

  factory CartItem.fromJson(Map<String, dynamic> json) =>
      _$CartItemFromJson(json);

  factory CartItem.fromRow(Map<String, dynamic> row) {
    final base = CartItem.fromJson(row);
    final productRow = row['products'];
    if (productRow is Map) {
      return base.copyWith(
        product: Product.fromRow(Map<String, dynamic>.from(productRow)),
      );
    }
    return base;
  }

  double get lineTotal => (product?.effectivePrice ?? 0) * quantity;
}
