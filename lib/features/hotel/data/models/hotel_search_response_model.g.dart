// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hotel_search_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HotelSearchResponseModel _$HotelSearchResponseModelFromJson(
  Map<String, dynamic> json,
) => HotelSearchResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: json['data'] == null
      ? null
      : HotelSearchResponseDataModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$HotelSearchResponseModelToJson(
  HotelSearchResponseModel instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data?.toJson(),
};

HotelSearchResponseDataModel _$HotelSearchResponseDataModelFromJson(
  Map<String, dynamic> json,
) => HotelSearchResponseDataModel(
  hotels: (json['hotels'] as List<dynamic>?)
      ?.map((e) => HotelResponseModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  noOfNights: json['no_of_nights'],
  checkin: json['checkin'] == null
      ? null
      : DateTime.parse(json['checkin'] as String),
  checkout: json['checkout'] == null
      ? null
      : DateTime.parse(json['checkout'] as String),
  noOfAdults: json['no_of_adults'],
  noOfHotels: json['no_of_hotels'],
  noOfRooms: json['no_of_rooms'],
);

Map<String, dynamic> _$HotelSearchResponseDataModelToJson(
  HotelSearchResponseDataModel instance,
) => <String, dynamic>{
  'hotels': instance.hotels?.map((e) => e.toJson()).toList(),
  'no_of_nights': instance.noOfNights,
  'checkin': instance.checkin?.toIso8601String(),
  'checkout': instance.checkout?.toIso8601String(),
  'no_of_adults': instance.noOfAdults,
  'no_of_hotels': instance.noOfHotels,
  'no_of_rooms': instance.noOfRooms,
};

HotelResponseModel _$HotelResponseModelFromJson(Map<String, dynamic> json) =>
    HotelResponseModel(
      searchId: json['search_id'],
      hotelCode: json['hotel_code'],
      accType: json['acc_type'],
      name: json['name'],
      category: json['category'],
      description: json['description'],
      facilities: json['facilities'],
      geolocation: json['geolocation'] == null
          ? null
          : GeolocationModel.fromJson(
              json['geolocation'] as Map<String, dynamic>,
            ),
      images: json['images'] == null
          ? null
          : HotelImagesModel.fromJson(json['images'] as Map<String, dynamic>),
      contactDetails: json['contact_details'] == null
          ? null
          : ContactDetailsModel.fromJson(
              json['contact_details'] as Map<String, dynamic>,
            ),
      currency: json['currency'],
      priceDetails: json['price_details'] == null
          ? null
          : PriceDetailsModel.fromJson(
              json['price_details'] as Map<String, dynamic>,
            ),
      refundable: json['refundable'] as bool?,
      cancellationPolicy: json['cancellation_policy'] == null
          ? null
          : CancellationPolicyModel.fromJson(
              json['cancellation_policy'] as Map<String, dynamic>,
            ),
      details: json['details'] == null
          ? null
          : DetailsModel.fromJson(json['details'] as Map<String, dynamic>),
      roomDetails: (json['rooms'] as List<dynamic>?)
          ?.map((e) => RoomResponseModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      suppCards: json['supp_cards'] as List<dynamic>?,
    );

Map<String, dynamic> _$HotelResponseModelToJson(HotelResponseModel instance) =>
    <String, dynamic>{
      'search_id': instance.searchId,
      'hotel_code': instance.hotelCode,
      'acc_type': instance.accType,
      'name': instance.name,
      'category': instance.category,
      'description': instance.description,
      'facilities': instance.facilities,
      'geolocation': instance.geolocation?.toJson(),
      'images': instance.images?.toJson(),
      'contact_details': instance.contactDetails?.toJson(),
      'currency': instance.currency,
      'price_details': instance.priceDetails?.toJson(),
      'refundable': instance.refundable,
      'cancellation_policy': instance.cancellationPolicy?.toJson(),
      'details': instance.details?.toJson(),
      'rooms': instance.roomDetails?.map((e) => e.toJson()).toList(),
      'supp_cards': instance.suppCards,
    };

CancellationPolicyModel _$CancellationPolicyModelFromJson(
  Map<String, dynamic> json,
) => CancellationPolicyModel(
  noShowFee: json['no_show_fee'],
  details: (json['details'] as List<dynamic>?)
      ?.map((e) => DetailModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  freeCancellation: json['free_cancellation'] as bool?,
);

Map<String, dynamic> _$CancellationPolicyModelToJson(
  CancellationPolicyModel instance,
) => <String, dynamic>{
  'no_show_fee': instance.noShowFee,
  'details': instance.details?.map((e) => e.toJson()).toList(),
  'free_cancellation': instance.freeCancellation,
};

DetailModel _$DetailModelFromJson(Map<String, dynamic> json) =>
    DetailModel(fee: json['fee'], fromDate: json['from_date']);

Map<String, dynamic> _$DetailModelToJson(DetailModel instance) =>
    <String, dynamic>{'fee': instance.fee, 'from_date': instance.fromDate};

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
  'email': instance.email,
  'phone': instance.phone,
  'fax': instance.fax,
  'website_url': instance.websiteUrl,
  'address': instance.address,
  'city_code': instance.cityCode,
  'country': instance.country,
};

DetailsModel _$DetailsModelFromJson(Map<String, dynamic> json) => DetailsModel(
  groupCode: json['group_code'],
  boardingDetails: json['boarding_details'] as List<dynamic>?,
  creditDeduction: json['credit_deduction'],
  hasPromotions: json['has_promotions'] as bool?,
  includesBoarding: json['includes_boarding'] as bool?,
  noOfRooms: json['no_of_rooms'],
  otherInclusions: json['other_inclusions'] as List<dynamic>?,
  panRequired: json['pan_required'] as bool?,
  paymentType: json['payment_type'] as List<dynamic>?,
  promotionsDetails: json['promotions_details'] as List<dynamic>?,
  rateComments: json['rate_comments'] == null
      ? null
      : RateCommentsModel.fromJson(
          json['rate_comments'] as Map<String, dynamic>,
        ),
  rateKey: json['rate_key'],
  rateType: json['rate_type'],
  roomCode: json['room_code'],
  supportsAmendment: json['supports_amendment'] as bool?,
  supportsCancellation: json['supports_cancellation'] as bool?,
);

Map<String, dynamic> _$DetailsModelToJson(DetailsModel instance) =>
    <String, dynamic>{
      'group_code': instance.groupCode,
      'boarding_details': instance.boardingDetails,
      'credit_deduction': instance.creditDeduction,
      'has_promotions': instance.hasPromotions,
      'includes_boarding': instance.includesBoarding,
      'no_of_rooms': instance.noOfRooms,
      'other_inclusions': instance.otherInclusions,
      'pan_required': instance.panRequired,
      'payment_type': instance.paymentType,
      'promotions_details': instance.promotionsDetails,
      'rate_comments': instance.rateComments?.toJson(),
      'rate_key': instance.rateKey,
      'rate_type': instance.rateType,
      'room_code': instance.roomCode,
      'supports_amendment': instance.supportsAmendment,
      'supports_cancellation': instance.supportsCancellation,
    };

RateCommentsModel _$RateCommentsModelFromJson(Map<String, dynamic> json) =>
    RateCommentsModel(
      mealplan: json['mealplan'],
      paxComments: json['pax_comments'],
      remarks: json['remarks'],
      mandatoryFee: json['MandatoryFee'],
      mandatoryTax: json['MandatoryTax'],
    );

Map<String, dynamic> _$RateCommentsModelToJson(RateCommentsModel instance) =>
    <String, dynamic>{
      'mealplan': instance.mealplan,
      'pax_comments': instance.paxComments,
      'remarks': instance.remarks,
      'MandatoryFee': instance.mandatoryFee,
      'MandatoryTax': instance.mandatoryTax,
    };

GeolocationModel _$GeolocationModelFromJson(Map<String, dynamic> json) =>
    GeolocationModel(
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$GeolocationModelToJson(GeolocationModel instance) =>
    <String, dynamic>{
      'latitude': instance.latitude,
      'longitude': instance.longitude,
    };

PriceDetailsModel _$PriceDetailsModelFromJson(Map<String, dynamic> json) =>
    PriceDetailsModel(
      price: json['price'],
      tax: json['tax'],
      totalPrice: json['total_price'],
    );

Map<String, dynamic> _$PriceDetailsModelToJson(PriceDetailsModel instance) =>
    <String, dynamic>{
      'price': instance.price,
      'tax': instance.tax,
      'total_price': instance.totalPrice,
    };

RoomResponseModel _$RoomResponseModelFromJson(Map<String, dynamic> json) =>
    RoomResponseModel(
      priceDetails: json['price_details'] == null
          ? null
          : PriceDetailsModel.fromJson(
              json['price_details'] as Map<String, dynamic>,
            ),
      boardingDetails: json['boarding_details'] as List<dynamic>?,
      cancellationPolicy: json['cancellation_policy'],
      description: json['description'],
      noOfRooms: json['no_of_rooms'],
      roomType: json['room_type'],
      noOfAdults: json['no_of_adults'],
      noOfChildren: json['no_of_children'],
      childrenAges: json['children_ages'] as List<dynamic>?,
      roomReference: json['room_reference'],
    );

Map<String, dynamic> _$RoomResponseModelToJson(RoomResponseModel instance) =>
    <String, dynamic>{
      'price_details': instance.priceDetails?.toJson(),
      'boarding_details': instance.boardingDetails,
      'cancellation_policy': instance.cancellationPolicy,
      'description': instance.description,
      'no_of_rooms': instance.noOfRooms,
      'room_type': instance.roomType,
      'no_of_adults': instance.noOfAdults,
      'no_of_children': instance.noOfChildren,
      'children_ages': instance.childrenAges,
      'room_reference': instance.roomReference,
    };

HotelImagesModel _$HotelImagesModelFromJson(Map<String, dynamic> json) =>
    HotelImagesModel(
      mainImage: json['main_image'],
      additionalImages: (json['additional_images'] as List<dynamic>?)
          ?.map(
            (e) =>
                HotelAdditionalImageModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );

Map<String, dynamic> _$HotelImagesModelToJson(HotelImagesModel instance) =>
    <String, dynamic>{
      'main_image': instance.mainImage,
      'additional_images': instance.additionalImages
          ?.map((e) => e.toJson())
          .toList(),
    };

HotelAdditionalImageModel _$HotelAdditionalImageModelFromJson(
  Map<String, dynamic> json,
) => HotelAdditionalImageModel(
  id: json['id'],
  imageUrl: json['image_url'],
  imageCaption: json['image_caption'],
);

Map<String, dynamic> _$HotelAdditionalImageModelToJson(
  HotelAdditionalImageModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'image_url': instance.imageUrl,
  'image_caption': instance.imageCaption,
};
