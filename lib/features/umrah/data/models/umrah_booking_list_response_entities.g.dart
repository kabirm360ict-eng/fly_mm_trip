// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'umrah_booking_list_response_entities.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UmrahBookingListResponseModel _$UmrahBookingListResponseModelFromJson(
  Map<String, dynamic> json,
) => UmrahBookingListResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  total: json['total'],
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) => UmrahBookingListResponseDataModel.fromJson(
          e as Map<String, dynamic>,
        ),
      )
      .toList(),
);

Map<String, dynamic> _$UmrahBookingListResponseModelToJson(
  UmrahBookingListResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'total': ?instance.total,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

UmrahBookingListResponseDataModel _$UmrahBookingListResponseDataModelFromJson(
  Map<String, dynamic> json,
) => UmrahBookingListResponseDataModel(
  id: json['id'],
  bookingId: json['booking_id'],
  umrahId: json['umrah_id'],
  travelerAdult: json['traveler_adult'],
  travelerChild: json['traveler_child'],
  pricePerPerson: json['price_per_person'],
  discount: json['discount'],
  status: json['status'],
  discountType: json['discount_type'],
  contactName: json['contact_name'],
  contactEmail: json['contact_email'],
  packageName: json['package_name'],
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$UmrahBookingListResponseDataModelToJson(
  UmrahBookingListResponseDataModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'booking_id': instance.bookingId,
  'umrah_id': instance.umrahId,
  'traveler_adult': instance.travelerAdult,
  'traveler_child': instance.travelerChild,
  'price_per_person': instance.pricePerPerson,
  'discount': instance.discount,
  'status': instance.status,
  'discount_type': instance.discountType,
  'contact_name': instance.contactName,
  'contact_email': instance.contactEmail,
  'package_name': instance.packageName,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};
