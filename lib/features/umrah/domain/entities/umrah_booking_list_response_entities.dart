import 'package:equatable/equatable.dart';

class UmrahBookingListResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final dynamic total;
  final List<UmrahBookingListResponseDataEntities>? data;

  const UmrahBookingListResponseEntities({this.success, this.message, this.total, this.data});

  @override
  List<Object?> get props => [success, message, total, data];
}

class UmrahBookingListResponseDataEntities extends Equatable {
  final dynamic id;
  final dynamic bookingId;
  final dynamic umrahId;
  final dynamic travelerAdult;
  final dynamic travelerChild;
  final dynamic pricePerPerson;
  final dynamic discount;
  final dynamic status;
  final dynamic discountType;
  final dynamic contactName;
  final dynamic contactEmail;
  final dynamic packageName;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UmrahBookingListResponseDataEntities({
    this.id,
    this.bookingId,
    this.umrahId,
    this.travelerAdult,
    this.travelerChild,
    this.pricePerPerson,
    this.discount,
    this.status,
    this.discountType,
    this.contactName,
    this.contactEmail,
    this.packageName,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    bookingId,
    umrahId,
    travelerAdult,
    travelerChild,
    pricePerPerson,
    discount,
    status,
    discountType,
    contactName,
    contactEmail,
    packageName,
    createdAt,
    updatedAt,
  ];
}
