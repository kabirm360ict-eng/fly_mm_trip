// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_booking_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayBookingResponseModel _$HolidayBookingResponseModelFromJson(
  Map<String, dynamic> json,
) => HolidayBookingResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  invoiceId: json['invoice_id'],
  invoiceNumber: json['invoice_number'],
);

Map<String, dynamic> _$HolidayBookingResponseModelToJson(
  HolidayBookingResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'invoice_id': ?instance.invoiceId,
  'invoice_number': ?instance.invoiceNumber,
};
