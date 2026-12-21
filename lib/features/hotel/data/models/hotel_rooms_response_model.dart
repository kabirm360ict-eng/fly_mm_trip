import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/hotel_rooms_response_entitites.dart';
part 'hotel_rooms_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class HotelRoomsResponseModel {
  final bool? success;
  final dynamic message;
  final List<HotelRoomsResponseDataModel>? data;

  const HotelRoomsResponseModel({this.success, this.message, this.data});

  factory HotelRoomsResponseModel.fromJson(Map<String, dynamic> json) => _$HotelRoomsResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$HotelRoomsResponseModelToJson(this);

  HotelRoomsResponseEntities toEntities() {
    return HotelRoomsResponseEntities(success: success, message: message, data: data?.map((e) => e.toEntities()).toList());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class HotelRoomsResponseDataModel {
  final dynamic currency;
  @JsonKey(name: 'rate_key')
  final dynamic rateKey;
  final List<RoomModel>? rooms;
  @JsonKey(name: 'payment_type')
  final List<dynamic>? paymentType;
  @JsonKey(name: 'no_of_rooms')
  final dynamic noOfRooms;
  @JsonKey(name: 'promotions_details')
  final List<dynamic>? promotionsDetails;
  @JsonKey(name: 'rate_comments')
  final RateCommentsModel? rateComments;
  @JsonKey(name: 'rate_type')
  final dynamic rateType;
  @JsonKey(name: 'room_code')
  final dynamic roomCode;
  @JsonKey(name: 'group_code')
  final dynamic groupCode;
  @JsonKey(name: 'other_inclusions')
  final List<dynamic>? otherInclusions;
  @JsonKey(name: 'supports_amendment')
  final bool? supportsAmendment;
  @JsonKey(name: 'boarding_details')
  final List<dynamic>? boardingDetails;
  @JsonKey(name: 'supports_cancellation')
  final bool? supportsCancellation;
  @JsonKey(name: 'includes_boarding')
  final bool? includesBoarding;
  @JsonKey(name: 'pan_required')
  final bool? panRequired;
  @JsonKey(name: 'has_promotions')
  final bool? hasPromotions;
  @JsonKey(name: 'credit_deduction')
  final dynamic creditDeduction;
  final bool? refundable;
  @JsonKey(name: 'price_details')
  final PriceDetailsModel? priceDetails;

  const HotelRoomsResponseDataModel({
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

  factory HotelRoomsResponseDataModel.fromJson(Map<String, dynamic> json) => _$HotelRoomsResponseDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$HotelRoomsResponseDataModelToJson(this);

  HotelRoomsResponseDataEntities toEntities() {
    return HotelRoomsResponseDataEntities(
      currency: currency,
      rateKey: rateKey,
      rooms: rooms?.map((e) => e.toEntities()).toList(),
      paymentType: paymentType,
      noOfRooms: noOfRooms,
      promotionsDetails: promotionsDetails,
      rateComments: rateComments?.toEntities(),
      rateType: rateType,
      roomCode: roomCode,
      groupCode: groupCode,
      otherInclusions: otherInclusions,
      supportsAmendment: supportsAmendment,
      boardingDetails: boardingDetails,
      supportsCancellation: supportsCancellation,
      includesBoarding: includesBoarding,
      panRequired: panRequired,
      hasPromotions: hasPromotions,
      creditDeduction: creditDeduction,
      refundable: refundable,
      priceDetails: priceDetails?.toEntities(),
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class PriceDetailsModel {
  final dynamic price;
  final dynamic tax;
  @JsonKey(name: 'total_price')
  final dynamic totalPrice;
  final dynamic markup;
  final dynamic discount;
  @JsonKey(name: 'agent_markup')
  final dynamic agentMarkup;
  @JsonKey(name: 'agent_discount')
  final dynamic agentDiscount;

  const PriceDetailsModel({this.price, this.tax, this.totalPrice, this.markup, this.discount, this.agentMarkup, this.agentDiscount});

  factory PriceDetailsModel.fromJson(Map<String, dynamic> json) => _$PriceDetailsModelFromJson(json);

  Map<String, dynamic> toJson() => _$PriceDetailsModelToJson(this);

  PriceDetailsEntites toEntities() {
    return PriceDetailsEntites(
      price: price,
      tax: tax,
      totalPrice: totalPrice,
      markup: markup,
      discount: discount,
      agentMarkup: agentMarkup,
      agentDiscount: agentDiscount,
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class RateCommentsModel {
  @JsonKey(name: 'pax_comments')
  final dynamic paxComments;
  final dynamic remarks;
  final dynamic comments;
  final dynamic mealplan;

  const RateCommentsModel({this.paxComments, this.remarks, this.comments, this.mealplan});

  factory RateCommentsModel.fromJson(Map<String, dynamic> json) => _$RateCommentsModelFromJson(json);

  Map<String, dynamic> toJson() => _$RateCommentsModelToJson(this);

  RateCommentsEntites toEntities() {
    return RateCommentsEntites(paxComments: paxComments, remarks: remarks, comments: comments, mealplan: mealplan);
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class RoomModel {
  final dynamic description;
  @JsonKey(name: 'no_of_rooms')
  final dynamic noOfRooms;
  @JsonKey(name: 'room_type')
  final dynamic roomType;
  @JsonKey(name: 'no_of_adults')
  final dynamic noOfAdults;
  @JsonKey(name: 'no_of_children')
  final dynamic noOfChildren;
  @JsonKey(name: 'room_reference')
  final dynamic roomReference;
  @JsonKey(name: 'children_ages')
  final List<dynamic>? childrenAges;

  const RoomModel({
    this.description,
    this.noOfRooms,
    this.roomType,
    this.noOfAdults,
    this.noOfChildren,
    this.roomReference,
    this.childrenAges,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) => _$RoomModelFromJson(json);

  Map<String, dynamic> toJson() => _$RoomModelToJson(this);

  RoomEntites toEntities() {
    return RoomEntites(
      description: description,
      noOfRooms: noOfRooms,
      roomType: roomType,
      noOfAdults: noOfAdults,
      noOfChildren: noOfChildren,
      roomReference: roomReference,
      childrenAges: childrenAges,
    );
  }
}
