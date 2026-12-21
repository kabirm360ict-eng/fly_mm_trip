// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tour_package_booking_list_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TourPackageBookingListResponseModel
_$TourPackageBookingListResponseModelFromJson(Map<String, dynamic> json) =>
    TourPackageBookingListResponseModel(
      success: json['success'] as bool?,
      message: json['message'],
      total: json['total'],
      data: (json['data'] as List<dynamic>?)
          ?.map(
            (e) => TourPackageBookingListResponseDataModel.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    );

Map<String, dynamic> _$TourPackageBookingListResponseModelToJson(
  TourPackageBookingListResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'total': ?instance.total,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

TourPackageBookingListResponseDataModel
_$TourPackageBookingListResponseDataModelFromJson(Map<String, dynamic> json) =>
    TourPackageBookingListResponseDataModel(
      bookingId: json['booking_id'],
      tourId: json['tour_id'],
      travelDate: json['travel_date'] == null
          ? null
          : DateTime.parse(json['travel_date'] as String),
      contactName: json['contact_name'],
      contactEmail: json['contact_email'],
      tourType: json['tour_type'],
      status: json['status'],
      title: json['title'],
      adultPrice: json['adult_price'],
      childPrice: json['child_price'],
      travelerAdult: json['traveler_adult'],
      travelerChild: json['traveler_child'],
      discount: json['discount'],
      discountType: json['discount_type'],
      bookingRef: json['booking_ref'],
    );

Map<String, dynamic> _$TourPackageBookingListResponseDataModelToJson(
  TourPackageBookingListResponseDataModel instance,
) => <String, dynamic>{
  'booking_id': instance.bookingId,
  'tour_id': instance.tourId,
  'travel_date': instance.travelDate?.toIso8601String(),
  'contact_name': instance.contactName,
  'contact_email': instance.contactEmail,
  'tour_type': instance.tourType,
  'status': instance.status,
  'title': instance.title,
  'adult_price': instance.adultPrice,
  'child_price': instance.childPrice,
  'traveler_adult': instance.travelerAdult,
  'traveler_child': instance.travelerChild,
  'discount': instance.discount,
  'discount_type': instance.discountType,
  'booking_ref': instance.bookingRef,
};
