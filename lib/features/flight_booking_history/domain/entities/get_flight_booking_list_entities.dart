// ignore_for_file: constant_identifier_names

import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

class GetFlightBookingListEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final List<GetFlightBookingListDataEntities>? data;
  final dynamic total;

  const GetFlightBookingListEntities({this.success, this.message, this.data, this.total});

  @override
  List<Object?> get props => [success, message, data, total];
}

class GetFlightBookingListDataEntities extends Equatable {
  final dynamic bookingId;
  final dynamic bookingRef;
  final dynamic totalPassenger;
  final Status? status;
  final dynamic payableAmount;
  final dynamic discount;
  final dynamic convenienceFee;
  final JourneyType? journeyType;
  final DateTime? createdAt;
  final dynamic route;
  final dynamic pnrCode;
  final dynamic due;
  final dynamic invoiceId;
  final DateTime? departureDate;

  const GetFlightBookingListDataEntities({
    this.bookingId,
    this.bookingRef,
    this.totalPassenger,
    this.status,
    this.payableAmount,
    this.discount,
    this.convenienceFee,
    this.journeyType,
    this.createdAt,
    this.route,
    this.pnrCode,
    this.due,
    this.invoiceId,
    this.departureDate,
  });

  @override
  List<Object?> get props => [
    bookingId,
    bookingRef,
    totalPassenger,
    status,
    payableAmount,
    discount,
    convenienceFee,
    journeyType,
    createdAt,
    route,
    pnrCode,
    due,
    invoiceId,
    departureDate,
  ];
}

enum JourneyType {
  @JsonValue('MULTI CITY')
  MULTI_CITY,
  @JsonValue('ONE WAY')
  ONE_WAY,
  @JsonValue('ROUND TRIP')
  ROUND_TRIP,
}

enum Status {
  @JsonValue('BOOKED')
  BOOKED,
  @JsonValue('BOOKING IN PROCESS')
  BOOKING_IN_PROCESS,
  @JsonValue('BOOKING CANCELLED')
  BOOKING_CANCELLED,
  @JsonValue('CANCELLED')
  CANCELLED,
  @JsonValue('PAID')
  PAID,
  @JsonValue('ISSUED')
  ISSUED,
  @JsonValue('VOIDED')
  VOIDED,
  @JsonValue('ON HOLD')
  ON_HOLD,
  @JsonValue('TICKET HOLD')
  TICKET_HOLD,
  @JsonValue('PENDING')
  PENDING,
  @JsonValue('REFUNDED')
  REFUNDED,
  @JsonValue('REISSUED')
  REISSUED,
  @JsonValue('TICKET IN PROCESS')
  TICKET_IN_PROCESS,
}

extension StatusExtension on Status {
  String get value {
    switch (this) {
      case Status.BOOKED:
        return 'BOOKED';
      case Status.BOOKING_IN_PROCESS:
        return 'BOOKING IN PROCESS';
      case Status.BOOKING_CANCELLED:
        return 'BOOKING CANCELLED';
      case Status.CANCELLED:
        return 'CANCELLED';
      case Status.PAID:
        return 'PAID';
      case Status.ISSUED:
        return 'ISSUED';
      case Status.VOIDED:
        return 'VOIDED';
      case Status.ON_HOLD:
        return 'ON HOLD';
      case Status.TICKET_HOLD:
        return 'TICKET HOLD';
      case Status.PENDING:
        return 'PENDING';
      case Status.REFUNDED:
        return 'REFUNDED';
      case Status.REISSUED:
        return 'REISSUED';
      case Status.TICKET_IN_PROCESS:
        return 'TICKET IN PROCESS';
    }
  }
}
