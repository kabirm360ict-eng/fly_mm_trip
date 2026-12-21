// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hotel_rooms_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HotelRoomsResponseModel _$HotelRoomsResponseModelFromJson(
  Map<String, dynamic> json,
) => HotelRoomsResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) => HotelRoomsResponseDataModel.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$HotelRoomsResponseModelToJson(
  HotelRoomsResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

HotelRoomsResponseDataModel _$HotelRoomsResponseDataModelFromJson(
  Map<String, dynamic> json,
) => HotelRoomsResponseDataModel(
  currency: json['currency'],
  rateKey: json['rate_key'],
  rooms: (json['rooms'] as List<dynamic>?)
      ?.map((e) => RoomModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  paymentType: json['payment_type'] as List<dynamic>?,
  noOfRooms: json['no_of_rooms'],
  promotionsDetails: json['promotions_details'] as List<dynamic>?,
  rateComments: json['rate_comments'] == null
      ? null
      : RateCommentsModel.fromJson(
          json['rate_comments'] as Map<String, dynamic>,
        ),
  rateType: json['rate_type'],
  roomCode: json['room_code'],
  groupCode: json['group_code'],
  otherInclusions: json['other_inclusions'] as List<dynamic>?,
  supportsAmendment: json['supports_amendment'] as bool?,
  boardingDetails: json['boarding_details'] as List<dynamic>?,
  supportsCancellation: json['supports_cancellation'] as bool?,
  includesBoarding: json['includes_boarding'] as bool?,
  panRequired: json['pan_required'] as bool?,
  hasPromotions: json['has_promotions'] as bool?,
  creditDeduction: json['credit_deduction'],
  refundable: json['refundable'] as bool?,
  priceDetails: json['price_details'] == null
      ? null
      : PriceDetailsModel.fromJson(
          json['price_details'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$HotelRoomsResponseDataModelToJson(
  HotelRoomsResponseDataModel instance,
) => <String, dynamic>{
  'currency': ?instance.currency,
  'rate_key': ?instance.rateKey,
  'rooms': ?instance.rooms?.map((e) => e.toJson()).toList(),
  'payment_type': ?instance.paymentType,
  'no_of_rooms': ?instance.noOfRooms,
  'promotions_details': ?instance.promotionsDetails,
  'rate_comments': ?instance.rateComments?.toJson(),
  'rate_type': ?instance.rateType,
  'room_code': ?instance.roomCode,
  'group_code': ?instance.groupCode,
  'other_inclusions': ?instance.otherInclusions,
  'supports_amendment': ?instance.supportsAmendment,
  'boarding_details': ?instance.boardingDetails,
  'supports_cancellation': ?instance.supportsCancellation,
  'includes_boarding': ?instance.includesBoarding,
  'pan_required': ?instance.panRequired,
  'has_promotions': ?instance.hasPromotions,
  'credit_deduction': ?instance.creditDeduction,
  'refundable': ?instance.refundable,
  'price_details': ?instance.priceDetails?.toJson(),
};

PriceDetailsModel _$PriceDetailsModelFromJson(Map<String, dynamic> json) =>
    PriceDetailsModel(
      price: json['price'],
      tax: json['tax'],
      totalPrice: json['total_price'],
      markup: json['markup'],
      discount: json['discount'],
      agentMarkup: json['agent_markup'],
      agentDiscount: json['agent_discount'],
    );

Map<String, dynamic> _$PriceDetailsModelToJson(PriceDetailsModel instance) =>
    <String, dynamic>{
      'price': ?instance.price,
      'tax': ?instance.tax,
      'total_price': ?instance.totalPrice,
      'markup': ?instance.markup,
      'discount': ?instance.discount,
      'agent_markup': ?instance.agentMarkup,
      'agent_discount': ?instance.agentDiscount,
    };

RateCommentsModel _$RateCommentsModelFromJson(Map<String, dynamic> json) =>
    RateCommentsModel(
      paxComments: json['pax_comments'],
      remarks: json['remarks'],
      comments: json['comments'],
      mealplan: json['mealplan'],
    );

Map<String, dynamic> _$RateCommentsModelToJson(RateCommentsModel instance) =>
    <String, dynamic>{
      'pax_comments': ?instance.paxComments,
      'remarks': ?instance.remarks,
      'comments': ?instance.comments,
      'mealplan': ?instance.mealplan,
    };

RoomModel _$RoomModelFromJson(Map<String, dynamic> json) => RoomModel(
  description: json['description'],
  noOfRooms: json['no_of_rooms'],
  roomType: json['room_type'],
  noOfAdults: json['no_of_adults'],
  noOfChildren: json['no_of_children'],
  roomReference: json['room_reference'],
  childrenAges: json['children_ages'] as List<dynamic>?,
);

Map<String, dynamic> _$RoomModelToJson(RoomModel instance) => <String, dynamic>{
  'description': ?instance.description,
  'no_of_rooms': ?instance.noOfRooms,
  'room_type': ?instance.roomType,
  'no_of_adults': ?instance.noOfAdults,
  'no_of_children': ?instance.noOfChildren,
  'room_reference': ?instance.roomReference,
  'children_ages': ?instance.childrenAges,
};
