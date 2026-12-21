import 'package:equatable/equatable.dart';

class TourPackageBookingListResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final dynamic total;
  final List<TourPackageBookingListResponseDataEntities>? data;

  const TourPackageBookingListResponseEntities({this.success, this.message, this.total, this.data});

  @override
  List<Object?> get props => [success, message, total, data];
}

class TourPackageBookingListResponseDataEntities extends Equatable {
  final dynamic bookingId;
  final dynamic tourId;
  final DateTime? travelDate;
  final dynamic contactName;
  final dynamic contactEmail;
  final dynamic tourType;
  final dynamic status;
  final dynamic title;
  final dynamic adultPrice;
  final dynamic childPrice;
  final dynamic travelerAdult;
  final dynamic travelerChild;
  final dynamic discount;
  final dynamic discountType;
  final dynamic bookingRef;

  const TourPackageBookingListResponseDataEntities({
    this.bookingId,
    this.tourId,
    this.travelDate,
    this.contactName,
    this.contactEmail,
    this.tourType,
    this.status,
    this.title,
    this.adultPrice,
    this.childPrice,
    this.travelerAdult,
    this.travelerChild,
    this.discount,
    this.discountType,
    this.bookingRef,
  });

  @override
  List<Object?> get props => [
    bookingId,
    tourId,
    travelDate,
    contactName,
    contactEmail,
    tourType,
    status,
    title,
    adultPrice,
    childPrice,
    travelerAdult,
    travelerChild,
    discount,
    discountType,
    bookingRef,
  ];
}
