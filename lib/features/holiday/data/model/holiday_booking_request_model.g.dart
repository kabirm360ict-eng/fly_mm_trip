// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_booking_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayBookingRequestModel _$HolidayBookingRequestModelFromJson(
  Map<String, dynamic> json,
) => HolidayBookingRequestModel(
  tourId: json['tour_id'],
  travelerAdult: json['traveler_adult'],
  travelerChild: json['traveler_child'],
  travelDate: json['travel_date'] == null
      ? null
      : DateTime.parse(json['travel_date'] as String),
  doubleRoom: json['double_room'],
  twinRoom: json['twin_room'],
  noteFromCustomer: json['note_from_customer'],
  bookingInfo: json['booking_info'] == null
      ? null
      : BookingInfoModel.fromJson(json['booking_info'] as Map<String, dynamic>),
);

Map<String, dynamic> _$HolidayBookingRequestModelToJson(
  HolidayBookingRequestModel instance,
) => <String, dynamic>{
  'tour_id': ?instance.tourId,
  'traveler_adult': ?instance.travelerAdult,
  'traveler_child': ?instance.travelerChild,
  'travel_date': ?instance.travelDate?.toIso8601String(),
  'double_room': ?instance.doubleRoom,
  'twin_room': ?instance.twinRoom,
  'note_from_customer': ?instance.noteFromCustomer,
  'booking_info': ?instance.bookingInfo?.toJson(),
};

BookingInfoModel _$BookingInfoModelFromJson(Map<String, dynamic> json) =>
    BookingInfoModel(
      firstName: json['first_name'],
      email: json['email'],
      phone: json['phone'],
      address: json['address'],
    );

Map<String, dynamic> _$BookingInfoModelToJson(BookingInfoModel instance) =>
    <String, dynamic>{
      'first_name': ?instance.firstName,
      'email': ?instance.email,
      'phone': ?instance.phone,
      'address': ?instance.address,
    };
