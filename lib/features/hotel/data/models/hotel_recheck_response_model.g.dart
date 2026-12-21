// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hotel_recheck_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HotelRecheckResponseModel _$HotelRecheckResponseModelFromJson(
  Map<String, dynamic> json,
) => HotelRecheckResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: json['data'] == null
      ? null
      : HotelRecheckResponseDataModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$HotelRecheckResponseModelToJson(
  HotelRecheckResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.toJson(),
};

HotelRecheckResponseDataModel _$HotelRecheckResponseDataModelFromJson(
  Map<String, dynamic> json,
) => HotelRecheckResponseDataModel(
  accType: json['acc_type'],
  category: (json['category'] as num?)?.toInt(),
  name: json['name'],
  hotelCode: json['hotel_code'],
  description: json['description'],
  facilities: json['facilities'],
  geolocation: json['geolocation'] == null
      ? null
      : GeolocationModel.fromJson(json['geolocation'] as Map<String, dynamic>),
  images: json['images'] == null
      ? null
      : ImagesModel.fromJson(json['images'] as Map<String, dynamic>),
  contactDetails: json['contact_details'] == null
      ? null
      : ContactDetailsModel.fromJson(
          json['contact_details'] as Map<String, dynamic>,
        ),
  suppCards: json['supp_cards'] as List<dynamic>?,
  hotelExtraCharges: json['hotel_extra_charges'] == null
      ? null
      : HotelExtraChargesModel.fromJson(
          json['hotel_extra_charges'] as Map<String, dynamic>,
        ),
  fee: json['fee'] == null
      ? null
      : FeeModel.fromJson(json['fee'] as Map<String, dynamic>),
  rates: (json['rates'] as List<dynamic>?)
      ?.map((e) => RateModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$HotelRecheckResponseDataModelToJson(
  HotelRecheckResponseDataModel instance,
) => <String, dynamic>{
  'acc_type': ?instance.accType,
  'category': ?instance.category,
  'name': ?instance.name,
  'hotel_code': ?instance.hotelCode,
  'description': ?instance.description,
  'facilities': ?instance.facilities,
  'geolocation': ?instance.geolocation?.toJson(),
  'images': ?instance.images?.toJson(),
  'contact_details': ?instance.contactDetails?.toJson(),
  'supp_cards': ?instance.suppCards,
  'hotel_extra_charges': ?instance.hotelExtraCharges?.toJson(),
  'fee': ?instance.fee?.toJson(),
  'rates': ?instance.rates?.map((e) => e.toJson()).toList(),
};

ContactDetailsModel _$ContactDetailsModelFromJson(Map<String, dynamic> json) =>
    ContactDetailsModel(
      email: json['email'],
      phone: json['phone'],
      fax: json['fax'],
      websiteUrl: json['website_url'],
      address: json['address'],
      cityCode: json['city_code'],
      country: json['country'],
    );

Map<String, dynamic> _$ContactDetailsModelToJson(
  ContactDetailsModel instance,
) => <String, dynamic>{
  'email': ?instance.email,
  'phone': ?instance.phone,
  'fax': ?instance.fax,
  'website_url': ?instance.websiteUrl,
  'address': ?instance.address,
  'city_code': ?instance.cityCode,
  'country': ?instance.country,
};

FeeModel _$FeeModelFromJson(Map<String, dynamic> json) => FeeModel(
  price: json['price'],
  tax: json['tax'],
  totalPrice: json['total_price'],
  markup: json['markup'],
  discount: json['discount'],
  agentMarkup: json['agent_markup'],
  agentDiscount: json['agent_discount'],
);

Map<String, dynamic> _$FeeModelToJson(FeeModel instance) => <String, dynamic>{
  'price': ?instance.price,
  'tax': ?instance.tax,
  'total_price': ?instance.totalPrice,
  'markup': ?instance.markup,
  'discount': ?instance.discount,
  'agent_markup': ?instance.agentMarkup,
  'agent_discount': ?instance.agentDiscount,
};

GeolocationModel _$GeolocationModelFromJson(Map<String, dynamic> json) =>
    GeolocationModel(latitude: json['latitude'], longitude: json['longitude']);

Map<String, dynamic> _$GeolocationModelToJson(GeolocationModel instance) =>
    <String, dynamic>{
      'latitude': ?instance.latitude,
      'longitude': ?instance.longitude,
    };

HotelExtraChargesModel _$HotelExtraChargesModelFromJson(
  Map<String, dynamic> json,
) => HotelExtraChargesModel(
  totalPayableAmount: json['total_payable_amount'],
  payableCurrency: json['payable_currency'],
  chargesName: json['charges_name'] as List<dynamic>?,
);

Map<String, dynamic> _$HotelExtraChargesModelToJson(
  HotelExtraChargesModel instance,
) => <String, dynamic>{
  'total_payable_amount': ?instance.totalPayableAmount,
  'payable_currency': ?instance.payableCurrency,
  'charges_name': ?instance.chargesName,
};

ImagesModel _$ImagesModelFromJson(Map<String, dynamic> json) => ImagesModel(
  mainImage: json['main_image'],
  additionalImages: (json['additional_images'] as List<dynamic>?)
      ?.map((e) => AdditionalImageModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ImagesModelToJson(ImagesModel instance) =>
    <String, dynamic>{
      'main_image': ?instance.mainImage,
      'additional_images': ?instance.additionalImages
          ?.map((e) => e.toJson())
          .toList(),
    };

AdditionalImageModel _$AdditionalImageModelFromJson(
  Map<String, dynamic> json,
) => AdditionalImageModel(
  id: json['id'],
  imageUrl: json['image_url'],
  imageCaption: json['image_caption'],
  hotelCode: json['hotel_code'],
);

Map<String, dynamic> _$AdditionalImageModelToJson(
  AdditionalImageModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'image_url': ?instance.imageUrl,
  'image_caption': ?instance.imageCaption,
  'hotel_code': ?instance.hotelCode,
};

RateModel _$RateModelFromJson(Map<String, dynamic> json) => RateModel(
  boardingDetails: json['boarding_details'] as List<dynamic>?,
  creditDeduction: json['credit_deduction'],
  groupCode: json['group_code'],
  hasPromotions: json['has_promotions'] as bool?,
  includesBoarding: json['includes_boarding'] as bool?,
  noOfRooms: (json['no_of_rooms'] as num?)?.toInt(),
  otherInclusions: json['other_inclusions'] as List<dynamic>?,
  panRequired: json['pan_required'] as bool?,
  paymentType: json['payment_type'] as List<dynamic>?,
  currency: json['currency'],
  priceDetails: json['price_details'] == null
      ? null
      : FeeModel.fromJson(json['price_details'] as Map<String, dynamic>),
  payableAtHotel: json['payable_at_hotel'] == null
      ? null
      : PayableAtHotelModel.fromJson(
          json['payable_at_hotel'] as Map<String, dynamic>,
        ),
  refundable: json['refundable'] as bool?,
  promotionsDetails: json['promotions_details'] as List<dynamic>?,
  rateComments: json['rate_comments'] == null
      ? null
      : RateCommentsModel.fromJson(
          json['rate_comments'] as Map<String, dynamic>,
        ),
  rateKey: json['rate_key'],
  rateType: json['rate_type'],
  roomCode: json['room_code'],
  rooms: (json['rooms'] as List<dynamic>?)
      ?.map((e) => RoomModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  supportsAmendment: json['supports_amendment'] as bool?,
  supportsCancellation: json['supports_cancellation'] as bool?,
);

Map<String, dynamic> _$RateModelToJson(RateModel instance) => <String, dynamic>{
  'boarding_details': ?instance.boardingDetails,
  'credit_deduction': ?instance.creditDeduction,
  'group_code': ?instance.groupCode,
  'has_promotions': ?instance.hasPromotions,
  'includes_boarding': ?instance.includesBoarding,
  'no_of_rooms': ?instance.noOfRooms,
  'other_inclusions': ?instance.otherInclusions,
  'pan_required': ?instance.panRequired,
  'payment_type': ?instance.paymentType,
  'currency': ?instance.currency,
  'price_details': ?instance.priceDetails?.toJson(),
  'payable_at_hotel': ?instance.payableAtHotel?.toJson(),
  'refundable': ?instance.refundable,
  'promotions_details': ?instance.promotionsDetails,
  'rate_comments': ?instance.rateComments?.toJson(),
  'rate_key': ?instance.rateKey,
  'rate_type': ?instance.rateType,
  'room_code': ?instance.roomCode,
  'rooms': ?instance.rooms?.map((e) => e.toJson()).toList(),
  'supports_amendment': ?instance.supportsAmendment,
  'supports_cancellation': ?instance.supportsCancellation,
};

PayableAtHotelModel _$PayableAtHotelModelFromJson(Map<String, dynamic> json) =>
    PayableAtHotelModel(
      currency: json['currency'],
      name: json['name'] as List<dynamic>?,
      totalAmount: json['total_amount'],
    );

Map<String, dynamic> _$PayableAtHotelModelToJson(
  PayableAtHotelModel instance,
) => <String, dynamic>{
  'currency': ?instance.currency,
  'name': ?instance.name,
  'total_amount': ?instance.totalAmount,
};

RateCommentsModel _$RateCommentsModelFromJson(Map<String, dynamic> json) =>
    RateCommentsModel(
      checkinBeginTime: json['checkin_begin_time'],
      checkinEndTime: json['checkin_end_time'],
      checkinInstructions: json['checkin_instructions'],
      checkinSpecialInstructions: json['checkin_special_instructions'],
      checkinMinAge: json['checkin_min_age'],
      checkoutTime: json['checkout_time'],
      policies: json['policies'],
      mealplan: json['mealplan'],
      paxComments: json['pax_comments'],
      remarks: json['remarks'],
    );

Map<String, dynamic> _$RateCommentsModelToJson(RateCommentsModel instance) =>
    <String, dynamic>{
      'checkin_begin_time': ?instance.checkinBeginTime,
      'checkin_end_time': ?instance.checkinEndTime,
      'checkin_instructions': ?instance.checkinInstructions,
      'checkin_special_instructions': ?instance.checkinSpecialInstructions,
      'checkin_min_age': ?instance.checkinMinAge,
      'checkout_time': ?instance.checkoutTime,
      'policies': ?instance.policies,
      'mealplan': ?instance.mealplan,
      'pax_comments': ?instance.paxComments,
      'remarks': ?instance.remarks,
    };

RoomModel _$RoomModelFromJson(Map<String, dynamic> json) => RoomModel(
  description: json['description'],
  noOfRooms: json['no_of_rooms'],
  roomType: json['room_type'],
  noOfAdults: json['no_of_adults'],
  noOfChildren: json['no_of_children'],
  roomReference: json['room_reference'],
);

Map<String, dynamic> _$RoomModelToJson(RoomModel instance) => <String, dynamic>{
  'description': ?instance.description,
  'no_of_rooms': ?instance.noOfRooms,
  'room_type': ?instance.roomType,
  'no_of_adults': ?instance.noOfAdults,
  'no_of_children': ?instance.noOfChildren,
  'room_reference': ?instance.roomReference,
};
