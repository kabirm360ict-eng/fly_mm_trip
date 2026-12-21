import 'package:equatable/equatable.dart';

class TourPackageBookingDetailsResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final TourPackageBookingDetailsResponseDataEntities? data;

  const TourPackageBookingDetailsResponseEntities({this.success, this.message, this.data});

  @override
  List<Object?> get props => [success, message, data];
}

class TourPackageBookingDetailsResponseDataEntities extends Equatable {
  final dynamic id;
  final dynamic tourId;
  final dynamic userId;
  final dynamic travelerAdult;
  final dynamic travelerChild;
  final dynamic adultPrice;
  final dynamic childPrice;
  final dynamic discount;
  final dynamic discountType;
  final dynamic noteFromCustomer;
  final DateTime? travelDate;
  final dynamic doubleRoom;
  final dynamic twinRoom;
  final dynamic status;
  final DateTime? createdAt;
  final dynamic firstName;
  final dynamic email;
  final dynamic phone;
  final dynamic address;
  final DateTime? contactCreatedAt;
  final dynamic title;
  final dynamic details;
  final dynamic tourType;
  final dynamic duration;
  final bool? isFeatured;
  final DateTime? validTillDate;
  final dynamic groupSize;
  final bool? tourStatus;
  final dynamic cityName;
  final double? lat;
  final double? lng;
  final dynamic countryName;
  final dynamic bookingRef;
  final List<PhotoEntities>? photos;
  final List<CludeServiceEntities>? includeServices;
  final List<CludeServiceEntities>? excludeServices;
  final List<dynamic>? highlightServices;

  const TourPackageBookingDetailsResponseDataEntities({
    this.id,
    this.tourId,
    this.userId,
    this.travelerAdult,
    this.travelerChild,
    this.adultPrice,
    this.childPrice,
    this.discount,
    this.discountType,
    this.noteFromCustomer,
    this.travelDate,
    this.doubleRoom,
    this.twinRoom,
    this.status,
    this.createdAt,
    this.firstName,
    this.email,
    this.phone,
    this.address,
    this.contactCreatedAt,
    this.title,
    this.details,
    this.tourType,
    this.duration,
    this.isFeatured,
    this.validTillDate,
    this.groupSize,
    this.tourStatus,
    this.cityName,
    this.lat,
    this.lng,
    this.countryName,
    this.bookingRef,
    this.photos,
    this.includeServices,
    this.excludeServices,
    this.highlightServices,
  });

  @override
  List<Object?> get props => [
    id,
    tourId,
    userId,
    travelerAdult,
    travelerChild,
    adultPrice,
    childPrice,
    discount,
    discountType,
    noteFromCustomer,
    travelDate,
    doubleRoom,
    twinRoom,
    status,
    createdAt,
    firstName,
    email,
    phone,
    address,
    contactCreatedAt,
    title,
    details,
    tourType,
    duration,
    isFeatured,
    validTillDate,
    groupSize,
    tourStatus,
    cityName,
    lat,
    lng,
    countryName,
    bookingRef,
    photos,
    includeServices,
    excludeServices,
    highlightServices,
  ];
}

class CludeServiceEntities extends Equatable {
  final dynamic id;
  final dynamic title;

  const CludeServiceEntities({this.id, this.title});

  @override
  List<Object?> get props => [id, title];
}

class PhotoEntities extends Equatable {
  final dynamic id;
  final dynamic photo;

  const PhotoEntities({this.id, this.photo});

  @override
  List<Object?> get props => [id, photo];
}
