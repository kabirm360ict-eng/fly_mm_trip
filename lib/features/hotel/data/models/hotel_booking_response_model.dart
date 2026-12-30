import '../../domain/entities/hotel_booking_response_entities.dart';

class HotelBookingResponseModel {
  final bool? success;
  final String? message;
  final HotelBookingResponseDataModel? data;

  const HotelBookingResponseModel({
    this.success,
    this.message,
    this.data,
  });

  factory HotelBookingResponseModel.fromJson(Map<String, dynamic> json) {
    return HotelBookingResponseModel(
      success: json['success'] is bool ? json['success'] as bool : null,
      message: json['message']?.toString(),
      data: json['data'] is Map<String, dynamic>
          ? HotelBookingResponseDataModel.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  HotelBookingResponseEntities toEntities() {
    return HotelBookingResponseEntities(
      success: success,
      message: message,
      data: data?.toEntities(),
    );
  }
}

class HotelBookingResponseDataModel {
  final String? bookingRef;
  final int? bookingId;
  final String? invoiceNo;
  final int? invoiceId;

  const HotelBookingResponseDataModel({
    this.bookingRef,
    this.bookingId,
    this.invoiceNo,
    this.invoiceId,
  });

  factory HotelBookingResponseDataModel.fromJson(Map<String, dynamic> json) {
    return HotelBookingResponseDataModel(
      bookingRef: json['booking_ref']?.toString(),
      bookingId: json['booking_id'] is int
          ? json['booking_id'] as int
          : int.tryParse(json['booking_id']?.toString() ?? ''),
      invoiceNo: json['invoice_no']?.toString(),
      invoiceId: json['invoice_id'] is int
          ? json['invoice_id'] as int
          : int.tryParse(json['invoice_id']?.toString() ?? ''),
    );
  }

  HotelBookingResponseDataEntities toEntities() {
    return HotelBookingResponseDataEntities(
      bookingRef: bookingRef,
      bookingId: bookingId,
      invoiceNo: invoiceNo,
      invoiceId: invoiceId,
    );
  }
}
