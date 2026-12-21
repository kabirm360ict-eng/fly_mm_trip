// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flight_booking_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FlightBookingResponseModel _$FlightBookingResponseModelFromJson(
  Map<String, dynamic> json,
) => FlightBookingResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  invoiceId: json['invoice_id'],
  invoiceNumber: json['invoice_number'],
  totalAmount: json['total_amount'],
  data: json['data'] == null
      ? null
      : FlightBookingDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$FlightBookingResponseModelToJson(
  FlightBookingResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'invoice_id': ?instance.invoiceId,
  'invoice_number': ?instance.invoiceNumber,
  'total_amount': ?instance.totalAmount,
  'data': ?instance.data?.toJson(),
};

FlightBookingDataModel _$FlightBookingDataModelFromJson(
  Map<String, dynamic> json,
) => FlightBookingDataModel(
  bookingId: json['booking_id'],
  bookingRef: json['booking_ref'],
  gdsPnr: json['gds_pnr'],
  status: json['status'],
);

Map<String, dynamic> _$FlightBookingDataModelToJson(
  FlightBookingDataModel instance,
) => <String, dynamic>{
  'booking_id': ?instance.bookingId,
  'booking_ref': ?instance.bookingRef,
  'gds_pnr': ?instance.gdsPnr,
  'status': ?instance.status,
};
