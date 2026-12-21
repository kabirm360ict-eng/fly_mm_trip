import 'package:equatable/equatable.dart';

class HotelRoomsResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final List<HotelRoomsResponseDataEntities>? data;

  const HotelRoomsResponseEntities({this.success, this.message, this.data});

  @override
  List<Object?> get props => [success, message, data];
}

class HotelRoomsResponseDataEntities extends Equatable {
  final dynamic currency;
  final dynamic rateKey;
  final List<RoomEntites>? rooms;
  final List<dynamic>? paymentType;
  final dynamic noOfRooms;
  final List<dynamic>? promotionsDetails;
  final RateCommentsEntites? rateComments;
  final dynamic rateType;
  final dynamic roomCode;
  final dynamic groupCode;
  final List<dynamic>? otherInclusions;
  final bool? supportsAmendment;
  final List<dynamic>? boardingDetails;
  final bool? supportsCancellation;
  final bool? includesBoarding;
  final bool? panRequired;
  final bool? hasPromotions;
  final dynamic creditDeduction;
  final bool? refundable;
  final PriceDetailsEntites? priceDetails;

  const HotelRoomsResponseDataEntities({
    this.currency,
    this.rateKey,
    this.rooms,
    this.paymentType,
    this.noOfRooms,
    this.promotionsDetails,
    this.rateComments,
    this.rateType,
    this.roomCode,
    this.groupCode,
    this.otherInclusions,
    this.supportsAmendment,
    this.boardingDetails,
    this.supportsCancellation,
    this.includesBoarding,
    this.panRequired,
    this.hasPromotions,
    this.creditDeduction,
    this.refundable,
    this.priceDetails,
  });

  @override
  List<Object?> get props => [
    currency,
    rateKey,
    rooms,
    paymentType,
    noOfRooms,
    promotionsDetails,
    rateComments,
    rateType,
    roomCode,
    groupCode,
    otherInclusions,
    supportsAmendment,
    boardingDetails,
    supportsCancellation,
    includesBoarding,
    panRequired,
    hasPromotions,
    creditDeduction,
    refundable,
    priceDetails,
  ];
}

class PriceDetailsEntites extends Equatable {
  final dynamic price;
  final dynamic tax;
  final dynamic totalPrice;
  final dynamic markup;
  final dynamic discount;
  final dynamic agentMarkup;
  final dynamic agentDiscount;

  const PriceDetailsEntites({this.price, this.tax, this.totalPrice, this.markup, this.discount, this.agentMarkup, this.agentDiscount});

  @override
  List<Object?> get props => [price, tax, totalPrice, markup, discount, agentMarkup, agentDiscount];
}

class RateCommentsEntites extends Equatable {
  final dynamic paxComments;
  final dynamic remarks;
  final dynamic comments;
  final dynamic mealplan;

  const RateCommentsEntites({this.paxComments, this.remarks, this.comments, this.mealplan});

  @override
  List<Object?> get props => [paxComments, remarks, comments, mealplan];
}

class RoomEntites extends Equatable {
  final dynamic description;
  final dynamic noOfRooms;
  final dynamic roomType;
  final dynamic noOfAdults;
  final dynamic noOfChildren;
  final dynamic roomReference;
  final List<dynamic>? childrenAges;

  const RoomEntites({
    this.description,
    this.noOfRooms,
    this.roomType,
    this.noOfAdults,
    this.noOfChildren,
    this.roomReference,
    this.childrenAges,
  });

  @override
  List<Object?> get props => [description, noOfRooms, roomType, noOfAdults, noOfChildren, roomReference, childrenAges];
}
