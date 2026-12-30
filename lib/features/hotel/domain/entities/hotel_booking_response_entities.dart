import 'package:equatable/equatable.dart';

class HotelBookingResponseEntities extends Equatable {
  final bool? success;
  final String? message;
  final HotelBookingResponseDataEntities? data;

  const HotelBookingResponseEntities({
    this.success,
    this.message,
    this.data,
  });

  @override
  List<Object?> get props => [success, message, data];
}

class HotelBookingResponseDataEntities extends Equatable {
  final String? bookingRef;
  final int? bookingId;
  final String? invoiceNo;
  final int? invoiceId;

  const HotelBookingResponseDataEntities({
    this.bookingRef,
    this.bookingId,
    this.invoiceNo,
    this.invoiceId,
  });

  @override
  List<Object?> get props => [bookingRef, bookingId, invoiceNo, invoiceId];
}
