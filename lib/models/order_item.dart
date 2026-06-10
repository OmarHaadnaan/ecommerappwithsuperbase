import 'package:ecommerce/models/product.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'order_item.freezed.dart';
part 'order_item.g.dart';

@freezed
class OrderItem with _$OrderItem {
  const OrderItem._();

  const factory OrderItem({
    required String id,
    @JsonKey(name: 'order_id') required String orderId,
    @JsonKey(name: 'product_id') String? productId,
    @Default(1) int quantity,
    required double price,
    @JsonKey(includeFromJson: false, includeToJson: false) Product? product,
  }) = _OrderItem;

  factory OrderItem.fromJson(Map<String, dynamic> json) =>
      _$OrderItemFromJson(json);

  factory OrderItem.fromRow(Map<String, dynamic> row) {
    final base = OrderItem.fromJson(row);
    final productRow = row['products'];
    if (productRow is Map) {
      return base.copyWith(
        product: Product.fromRow(Map<String, dynamic>.from(productRow)),
      );
    }
    return base;
  }

  double get lineTotal => price * quantity;
}
