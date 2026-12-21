import 'package:equatable/equatable.dart';

class UmrahBookingDetailsResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final UmrahBookingDetailsResponseDataEntities? data;

  const UmrahBookingDetailsResponseEntities({this.success, this.message, this.data});

  @override
  List<Object?> get props => [success, message, data];
}

class UmrahBookingDetailsResponseDataEntities extends Equatable {
  final dynamic umrahId;
  final dynamic travelerAdult;
  final dynamic travelerChild;
  final dynamic pricePerPerson;
  final dynamic discount;
  final dynamic status;
  final dynamic discountType;
  final dynamic bookingRef;
  final dynamic id;
  final dynamic bookingId;
  final dynamic firstName;
  final dynamic email;
  final dynamic phone;
  final dynamic address;
  final DateTime? createdAt;
  final dynamic packageName;
  final dynamic duration;
  final DateTime? validTillDate;
  final dynamic groupSize;
  final dynamic b2BPricePerPerson;
  final dynamic b2CPricePerPerson;
  final dynamic b2BDiscount;
  final dynamic b2CDiscount;
  final dynamic b2BDiscountType;
  final dynamic b2CDiscountType;
  final DateTime? journeyStartDate;
  final DateTime? journeyEndDate;
  final dynamic totalAccommodation;
  final dynamic totalDestination;
  final dynamic meetingPoint;

  const UmrahBookingDetailsResponseDataEntities({
    this.umrahId,
    this.travelerAdult,
    this.travelerChild,
    this.pricePerPerson,
    this.discount,
    this.status,
    this.discountType,
    this.bookingRef,
    this.id,
    this.bookingId,
    this.firstName,
    this.email,
    this.phone,
    this.address,
    this.createdAt,
    this.packageName,
    this.duration,
    this.validTillDate,
    this.groupSize,
    this.b2BPricePerPerson,
    this.b2CPricePerPerson,
    this.b2BDiscount,
    this.b2CDiscount,
    this.b2BDiscountType,
    this.b2CDiscountType,
    this.journeyStartDate,
    this.journeyEndDate,
    this.totalAccommodation,
    this.totalDestination,
    this.meetingPoint,
  });

  @override
  List<Object?> get props => [
    umrahId,
    travelerAdult,
    travelerChild,
    pricePerPerson,
    discount,
    status,
    discountType,
    bookingRef,
    id,
    bookingId,
    firstName,
    email,
    phone,
    address,
    createdAt,
    packageName,
    duration,
    validTillDate,
    groupSize,
    b2BPricePerPerson,
    b2CPricePerPerson,
    b2BDiscount,
    b2CDiscount,
    b2BDiscountType,
    b2CDiscountType,
    journeyStartDate,
    journeyEndDate,
    totalAccommodation,
    totalDestination,
    meetingPoint,
  ];
}
