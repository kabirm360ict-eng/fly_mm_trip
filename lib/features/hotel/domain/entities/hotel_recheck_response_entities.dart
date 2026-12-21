import 'package:equatable/equatable.dart';

class HotelRecheckResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final HotelRecheckResponseDataEntities? data;

  const HotelRecheckResponseEntities({this.success, this.message, this.data});

  @override
  List<Object?> get props => [success, message, data];
}

class HotelRecheckResponseDataEntities extends Equatable {
  final dynamic accType;
  final dynamic category;
  final dynamic name;
  final dynamic hotelCode;
  final dynamic description;
  final dynamic facilities;
  final GeolocationEntities? geolocation;
  final ImagesEntities? images;
  final ContactDetailsEntities? contactDetails;
  final List<dynamic>? suppCards;
  final HotelExtraChargesEntities? hotelExtraCharges;
  final FeeEntities? fee;
  final List<RateEntities>? rates;

  const HotelRecheckResponseDataEntities({
    this.accType,
    this.category,
    this.name,
    this.hotelCode,
    this.description,
    this.facilities,
    this.geolocation,
    this.images,
    this.contactDetails,
    this.suppCards,
    this.hotelExtraCharges,
    this.fee,
    this.rates,
  });

  @override
  List<Object?> get props => [
    accType,
    category,
    name,
    hotelCode,
    description,
    facilities,
    geolocation,
    images,
    contactDetails,
    suppCards,
    hotelExtraCharges,
    fee,
    rates,
  ];
}

class ContactDetailsEntities extends Equatable {
  final dynamic email;
  final dynamic phone;
  final dynamic fax;
  final dynamic websiteUrl;
  final dynamic address;
  final dynamic cityCode;
  final dynamic country;

  const ContactDetailsEntities({this.email, this.phone, this.fax, this.websiteUrl, this.address, this.cityCode, this.country});

  @override
  List<Object?> get props => [email, phone, fax, websiteUrl, address, cityCode, country];
}

class FeeEntities extends Equatable {
  final dynamic price;
  final dynamic tax;
  final dynamic totalPrice;
  final dynamic markup;
  final dynamic discount;
  final dynamic agentMarkup;
  final dynamic agentDiscount;

  const FeeEntities({this.price, this.tax, this.totalPrice, this.markup, this.discount, this.agentMarkup, this.agentDiscount});

  @override
  List<Object?> get props => [price, tax, totalPrice, markup, discount, agentMarkup, agentDiscount];
}

class GeolocationEntities extends Equatable {
  final dynamic latitude;
  final dynamic longitude;

  const GeolocationEntities({this.latitude, this.longitude});

  @override
  List<Object?> get props => [latitude, longitude];
}

class HotelExtraChargesEntities extends Equatable {
  final dynamic totalPayableAmount;
  final dynamic payableCurrency;
  final List<dynamic>? chargesName;

  const HotelExtraChargesEntities({this.totalPayableAmount, this.payableCurrency, this.chargesName});

  @override
  List<Object?> get props => [totalPayableAmount, payableCurrency, chargesName];
}

class ImagesEntities extends Equatable {
  final dynamic mainImage;
  final List<AdditionalImageEntities>? additionalImages;

  const ImagesEntities({this.mainImage, this.additionalImages});

  @override
  List<Object?> get props => [mainImage, additionalImages];
}

class AdditionalImageEntities extends Equatable {
  final dynamic id;
  final dynamic imageUrl;
  final dynamic imageCaption;
  final dynamic hotelCode;

  const AdditionalImageEntities({this.id, this.imageUrl, this.imageCaption, this.hotelCode});

  @override
  List<Object?> get props => [id, imageUrl, imageCaption, hotelCode];
}

class RateEntities extends Equatable {
  final List<dynamic>? boardingDetails;
  final dynamic creditDeduction;
  final dynamic groupCode;
  final bool? hasPromotions;
  final bool? includesBoarding;
  final int? noOfRooms;
  final List<dynamic>? otherInclusions;
  final bool? panRequired;
  final List<dynamic>? paymentType;
  final dynamic currency;
  final FeeEntities? priceDetails;
  final PayableAtHotelEntities? payableAtHotel;
  final bool? refundable;
  final List<dynamic>? promotionsDetails;
  final RateCommentsEntities? rateComments;
  final dynamic rateKey;
  final dynamic rateType;
  final dynamic roomCode;
  final List<RoomEntities>? rooms;
  final bool? supportsAmendment;
  final bool? supportsCancellation;

  const RateEntities({
    this.boardingDetails,
    this.creditDeduction,
    this.groupCode,
    this.hasPromotions,
    this.includesBoarding,
    this.noOfRooms,
    this.otherInclusions,
    this.panRequired,
    this.paymentType,
    this.currency,
    this.priceDetails,
    this.payableAtHotel,
    this.refundable,
    this.promotionsDetails,
    this.rateComments,
    this.rateKey,
    this.rateType,
    this.roomCode,
    this.rooms,
    this.supportsAmendment,
    this.supportsCancellation,
  });

  @override
  List<Object?> get props => [
    boardingDetails,
    creditDeduction,
    groupCode,
    hasPromotions,
    includesBoarding,
    noOfRooms,
    otherInclusions,
    panRequired,
    paymentType,
    currency,
    priceDetails,
    payableAtHotel,
    refundable,
    promotionsDetails,
    rateComments,
    rateKey,
    rateType,
    roomCode,
    rooms,
    supportsAmendment,
    supportsCancellation,
  ];
}

class PayableAtHotelEntities extends Equatable {
  final dynamic currency;
  final List<dynamic>? name;
  final dynamic totalAmount;

  const PayableAtHotelEntities({this.currency, this.name, this.totalAmount});

  @override
  List<Object?> get props => [currency, name, totalAmount];
}

class RateCommentsEntities extends Equatable {
  final dynamic checkinBeginTime;
  final dynamic checkinEndTime;
  final dynamic checkinInstructions;
  final dynamic checkinSpecialInstructions;
  final dynamic checkinMinAge;
  final dynamic checkoutTime;
  final dynamic policies;
  final dynamic mealplan;
  final dynamic paxComments;
  final dynamic remarks;

  const RateCommentsEntities({
    this.checkinBeginTime,
    this.checkinEndTime,
    this.checkinInstructions,
    this.checkinSpecialInstructions,
    this.checkinMinAge,
    this.checkoutTime,
    this.policies,
    this.mealplan,
    this.paxComments,
    this.remarks,
  });

  @override
  List<Object?> get props => [
    checkinBeginTime,
    checkinEndTime,
    checkinInstructions,
    checkinSpecialInstructions,
    checkinMinAge,
    checkoutTime,
    policies,
    mealplan,
    paxComments,
    remarks,
  ];
}

class RoomEntities extends Equatable {
  final dynamic description;
  final dynamic noOfRooms;
  final dynamic roomType;
  final dynamic noOfAdults;
  final dynamic noOfChildren;
  final dynamic roomReference;

  const RoomEntities({this.description, this.noOfRooms, this.roomType, this.noOfAdults, this.noOfChildren, this.roomReference});

  @override
  List<Object?> get props => [description, noOfRooms, roomType, noOfAdults, noOfChildren, roomReference];
}