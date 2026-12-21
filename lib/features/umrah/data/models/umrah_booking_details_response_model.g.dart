// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'umrah_booking_details_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UmrahBookingDetailsResponseModel _$UmrahBookingDetailsResponseModelFromJson(
  Map<String, dynamic> json,
) => UmrahBookingDetailsResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: json['data'] == null
      ? null
      : UmrahBookingDetailsResponseDataModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$UmrahBookingDetailsResponseModelToJson(
  UmrahBookingDetailsResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.toJson(),
};

UmrahBookingDetailsResponseDataModel
_$UmrahBookingDetailsResponseDataModelFromJson(Map<String, dynamic> json) =>
    UmrahBookingDetailsResponseDataModel(
      umrahId: json['umrah_id'],
      travelerAdult: json['traveler_adult'],
      travelerChild: json['traveler_child'],
      pricePerPerson: json['price_per_person'],
      discount: json['discount'],
      status: json['status'],
      discountType: json['discount_type'],
      bookingRef: json['booking_ref'],
      id: json['id'],
      bookingId: json['booking_id'],
      firstName: json['first_name'],
      email: json['email'],
      phone: json['phone'],
      address: json['address'],
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      packageName: json['package_name'],
      duration: json['duration'],
      validTillDate: json['valid_till_date'] == null
          ? null
          : DateTime.parse(json['valid_till_date'] as String),
      groupSize: json['group_size'],
      b2BPricePerPerson: json['b2b_price_per_person'],
      b2CPricePerPerson: json['b2c_price_per_person'],
      b2BDiscount: json['b2b_discount'],
      b2CDiscount: json['b2c_discount'],
      b2BDiscountType: json['b2b_discount_type'],
      b2CDiscountType: json['b2c_discount_type'],
      journeyStartDate: json['journey_start_date'] == null
          ? null
          : DateTime.parse(json['journey_start_date'] as String),
      journeyEndDate: json['journey_end_date'] == null
          ? null
          : DateTime.parse(json['journey_end_date'] as String),
      totalAccommodation: json['total_accommodation'],
      totalDestination: json['total_destination'],
      meetingPoint: json['meeting_point'],
    );

Map<String, dynamic> _$UmrahBookingDetailsResponseDataModelToJson(
  UmrahBookingDetailsResponseDataModel instance,
) => <String, dynamic>{
  'umrah_id': instance.umrahId,
  'traveler_adult': instance.travelerAdult,
  'traveler_child': instance.travelerChild,
  'price_per_person': instance.pricePerPerson,
  'discount': instance.discount,
  'status': instance.status,
  'discount_type': instance.discountType,
  'booking_ref': instance.bookingRef,
  'id': instance.id,
  'booking_id': instance.bookingId,
  'first_name': instance.firstName,
  'email': instance.email,
  'phone': instance.phone,
  'address': instance.address,
  'created_at': instance.createdAt?.toIso8601String(),
  'package_name': instance.packageName,
  'duration': instance.duration,
  'valid_till_date': instance.validTillDate?.toIso8601String(),
  'group_size': instance.groupSize,
  'b2b_price_per_person': instance.b2BPricePerPerson,
  'b2c_price_per_person': instance.b2CPricePerPerson,
  'b2b_discount': instance.b2BDiscount,
  'b2c_discount': instance.b2CDiscount,
  'b2b_discount_type': instance.b2BDiscountType,
  'b2c_discount_type': instance.b2CDiscountType,
  'journey_start_date': instance.journeyStartDate?.toIso8601String(),
  'journey_end_date': instance.journeyEndDate?.toIso8601String(),
  'total_accommodation': instance.totalAccommodation,
  'total_destination': instance.totalDestination,
  'meeting_point': instance.meetingPoint,
};
