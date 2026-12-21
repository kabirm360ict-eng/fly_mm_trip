import 'package:equatable/equatable.dart';

class FlightBookingResponseEntity extends Equatable {
  final bool? success;
  final dynamic message;
  final dynamic invoiceId;
  final dynamic invoiceNumber;
  final dynamic totalAmount;
  final FlightBookingDataEntity? data;

  const FlightBookingResponseEntity({this.success, this.message, this.invoiceId, this.invoiceNumber, this.totalAmount, this.data});

  @override
  List<Object?> get props => [success, message, invoiceId, invoiceNumber, totalAmount, data];
}

class FlightBookingDataEntity extends Equatable {
  final dynamic bookingId;
  final dynamic bookingRef;
  final dynamic gdsPnr;
  final dynamic status;

  const FlightBookingDataEntity({this.bookingId, this.bookingRef, this.gdsPnr, this.status});

  @override
  List<Object?> get props => [bookingId, bookingRef, gdsPnr, status];
}
