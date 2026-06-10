// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$OrderModelImpl _$$OrderModelImplFromJson(Map<String, dynamic> json) =>
    _$OrderModelImpl(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      fullName: json['full_name'] as String?,
      phone: json['phone'] as String?,
      shippingAddress: json['shipping_address'] as String?,
      city: json['city'] as String?,
      notes: json['notes'] as String?,
      shippingFee: (json['shipping_fee'] as num?)?.toDouble() ?? 0,
      totalAmount: (json['total_amount'] as num).toDouble(),
      status: json['status'] as String? ?? 'pending',
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$OrderModelImplToJson(_$OrderModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'full_name': instance.fullName,
      'phone': instance.phone,
      'shipping_address': instance.shippingAddress,
      'city': instance.city,
      'notes': instance.notes,
      'shipping_fee': instance.shippingFee,
      'total_amount': instance.totalAmount,
      'status': instance.status,
      'created_at': instance.createdAt?.toIso8601String(),
    };
