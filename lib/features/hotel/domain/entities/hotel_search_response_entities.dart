import 'package:equatable/equatable.dart';

class HotelSearchResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final HotelSearchResponseDataEntities? data;

  const HotelSearchResponseEntities({this.success, this.message, this.data});

  @override
  List<Object?> get props => [success, message, data];
}

class HotelSearchResponseDataEntities extends Equatable {
  final List<HotelResponseEntity>? hotels;
  final dynamic noOfNights;
  final DateTime? checkin;
  final DateTime? checkout;
  final dynamic noOfAdults;
  final dynamic noOfHotels;
  final dynamic noOfRooms;

  const HotelSearchResponseDataEntities({
    this.hotels,
    this.noOfNights,
    this.checkin,
    this.checkout,
    this.noOfAdults,
    this.noOfHotels,
    this.noOfRooms,
  });

  @override
  List<Object?> get props => [hotels, noOfNights, checkin, checkout, noOfAdults, noOfHotels, noOfRooms];
}

class HotelResponseEntity extends Equatable {
  final dynamic searchId;
  final dynamic hotelCode;
  final dynamic accType;
  final dynamic name;
  final dynamic category;
  final dynamic description;
  final dynamic facilities;
  final GeolocationEntity? geolocation;
  final HotelImagesEntity? images;
  final ContactDetailsEntity? contactDetails;
  final dynamic currency;
  final PriceDetailsEntity? priceDetails;
  final bool? refundable;
  final CancellationPolicyEntity? cancellationPolicy;
  final DetailsEntity? details;
  final List<RoomResponseEntity>? roomDetails;
  final List<dynamic>? suppCards;

  const HotelResponseEntity({
    this.searchId,
    this.hotelCode,
    this.accType,
    this.name,
    this.category,
    this.description,
    this.facilities,
    this.geolocation,
    this.images,
    this.contactDetails,
    this.currency,
    this.priceDetails,
    this.refundable,
    this.cancellationPolicy,
    this.details,
    this.roomDetails,
    this.suppCards,
  });

  @override
  List<Object?> get props => [
    searchId,
    hotelCode,
    accType,
    name,
    category,
    description,
    facilities,
    geolocation,
    images,
    contactDetails,
    currency,
    priceDetails,
    refundable,
    cancellationPolicy,
    details,
    roomDetails,
    suppCards,
  ];
}

class CancellationPolicyEntity extends Equatable {
  final dynamic noShowFee;
  final List<DetailEntity>? details;
  final bool? freeCancellation;

  const CancellationPolicyEntity({this.noShowFee, this.details, this.freeCancellation});

  @override
  List<Object?> get props => [noShowFee, details, freeCancellation];
}

class DetailEntity extends Equatable {
  final dynamic fee;
  final dynamic fromDate;

  const DetailEntity({this.fee, this.fromDate});

  @override
  List<Object?> get props => [fee, fromDate];
}

class ContactDetailsEntity extends Equatable {
  final dynamic email;
  final dynamic phone;
  final dynamic fax;
  final dynamic websiteUrl;
  final dynamic address;
  final dynamic cityCode;
  final dynamic country;

  const ContactDetailsEntity({this.email, this.phone, this.fax, this.websiteUrl, this.address, this.cityCode, this.country});

  @override
  List<Object?> get props => [email, phone, fax, websiteUrl, address, cityCode, country];
}

class DetailsEntity extends Equatable {
  final dynamic groupCode;
  final List<dynamic>? boardingDetails;
  final dynamic creditDeduction;
  final bool? hasPromotions;
  final bool? includesBoarding;
  final dynamic noOfRooms;
  final List<dynamic>? otherInclusions;
  final bool? panRequired;
  final List<dynamic>? paymentType;
  final List<dynamic>? promotionsDetails;
  final RateCommentsEntity? rateComments;
  final dynamic rateKey;
  final dynamic rateType;
  final dynamic roomCode;
  final bool? supportsAmendment;
  final bool? supportsCancellation;

  const DetailsEntity({
    this.groupCode,
    this.boardingDetails,
    this.creditDeduction,
    this.hasPromotions,
    this.includesBoarding,
    this.noOfRooms,
    this.otherInclusions,
    this.panRequired,
    this.paymentType,
    this.promotionsDetails,
    this.rateComments,
    this.rateKey,
    this.rateType,
    this.roomCode,
    this.supportsAmendment,
    this.supportsCancellation,
  });

  @override
  List<Object?> get props => [
    groupCode,
    boardingDetails,
    creditDeduction,
    hasPromotions,
    includesBoarding,
    noOfRooms,
    otherInclusions,
    panRequired,
    paymentType,
    promotionsDetails,
    rateComments,
    rateKey,
    rateType,
    roomCode,
    supportsAmendment,
    supportsCancellation,
  ];
}

class RateCommentsEntity extends Equatable {
  final dynamic mealplan;
  final dynamic paxComments;
  final dynamic remarks;
  final dynamic mandatoryFee;
  final dynamic mandatoryTax;

  const RateCommentsEntity({this.mealplan, this.paxComments, this.remarks, this.mandatoryFee, this.mandatoryTax});

  @override
  List<Object?> get props => [mealplan, paxComments, remarks, mandatoryFee, mandatoryTax];
}

class GeolocationEntity extends Equatable {
  final double? latitude;
  final double? longitude;

  const GeolocationEntity({this.latitude, this.longitude});

  @override
  List<Object?> get props => [latitude, longitude];
}

class PriceDetailsEntity extends Equatable {
  final dynamic price;
  final dynamic tax;
  final dynamic totalPrice;

  const PriceDetailsEntity({this.price, this.tax, this.totalPrice});

  @override
  List<Object?> get props => [price, tax, totalPrice];
}

class RoomResponseEntity extends Equatable {
  final PriceDetailsEntity? priceDetails;
  final List<dynamic>? boardingDetails;
  final dynamic cancellationPolicy;
  final dynamic description;
  final dynamic noOfRooms;
  final dynamic roomType;
  final dynamic noOfAdults;
  final dynamic noOfChildren;
  final List<dynamic>? childrenAges;
  final dynamic roomReference;

  const RoomResponseEntity({
    this.priceDetails,
    this.boardingDetails,
    this.cancellationPolicy,
    this.description,
    this.noOfRooms,
    this.roomType,
    this.noOfAdults,
    this.noOfChildren,
    this.childrenAges,
    this.roomReference,
  });

  @override
  List<Object?> get props => [
    priceDetails,
    boardingDetails,
    cancellationPolicy,
    description,
    noOfRooms,
    roomType,
    noOfAdults,
    noOfChildren,
    childrenAges,
    roomReference,
  ];
}

class HotelImagesEntity extends Equatable {
  final dynamic mainImage;
  final List<HotelAdditionalImageEntity>? additionalImages;

  const HotelImagesEntity({this.mainImage, this.additionalImages});

  @override
  List<Object?> get props => [mainImage, additionalImages];
}

class HotelAdditionalImageEntity extends Equatable {
  final dynamic id;
  final dynamic imageUrl;
  final dynamic imageCaption;

  const HotelAdditionalImageEntity({this.id, this.imageUrl, this.imageCaption});

  @override
  List<Object?> get props => [id, imageUrl, imageCaption];
}
