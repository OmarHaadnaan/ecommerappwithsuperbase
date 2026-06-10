import 'package:ecommerce/models/order_item.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'order.freezed.dart';
part 'order.g.dart';

@freezed
class OrderModel with _$OrderModel {
  const OrderModel._();

  const factory OrderModel({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'full_name') String? fullName,
    String? phone,
    @JsonKey(name: 'shipping_address') String? shippingAddress,
    String? city,
    String? notes,
    @JsonKey(name: 'shipping_fee') @Default(0) double shippingFee,
    @JsonKey(name: 'total_amount') required double totalAmount,
    @Default('pending') String status,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default(<OrderItem>[])
    List<OrderItem> items,
  }) = _OrderModel;

  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      _$OrderModelFromJson(json);

  factory OrderModel.fromRow(Map<String, dynamic> row) {
    final base = OrderModel.fromJson(row);
    final itemsRaw = row['order_items'];
    final items = <OrderItem>[];
    if (itemsRaw is List) {
      for (final item in itemsRaw) {
        items.add(OrderItem.fromRow(Map<String, dynamic>.from(item as Map)));
      }
    }
    return base.copyWith(items: items);
  }

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => totalAmount - shippingFee;
}
