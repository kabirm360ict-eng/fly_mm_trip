import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/hotel_search_response_entities.dart';

part 'hotel_search_response_model.g.dart';

@JsonSerializable(explicitToJson: true)
class HotelSearchResponseModel {
  final bool? success;
  final dynamic message;
  final HotelSearchResponseDataModel? data;

  const HotelSearchResponseModel({this.success, this.message, this.data});

  factory HotelSearchResponseModel.fromJson(Map<String, dynamic> json) => _$HotelSearchResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$HotelSearchResponseModelToJson(this);

  HotelSearchResponseEntities toEntities() {
    return HotelSearchResponseEntities(success: success, message: message, data: data?.toEntities());
  }
}

@JsonSerializable(explicitToJson: true)
class HotelSearchResponseDataModel {
  final List<HotelResponseModel>? hotels;
  @JsonKey(name: "no_of_nights")
  final dynamic noOfNights;
  final DateTime? checkin;
  final DateTime? checkout;
  @JsonKey(name: "no_of_adults")
  final dynamic noOfAdults;
  @JsonKey(name: "no_of_hotels")
  final dynamic noOfHotels;
  @JsonKey(name: "no_of_rooms")
  final dynamic noOfRooms;

  const HotelSearchResponseDataModel({
    this.hotels,
    this.noOfNights,
    this.checkin,
    this.checkout,
    this.noOfAdults,
    this.noOfHotels,
    this.noOfRooms,
  });

  factory HotelSearchResponseDataModel.fromJson(Map<String, dynamic> json) => _$HotelSearchResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$HotelSearchResponseDataModelToJson(this);

  HotelSearchResponseDataEntities toEntities() {
    return HotelSearchResponseDataEntities(
      hotels: hotels?.map((e) => e.toEntities()).toList(),
      noOfNights: noOfNights,
      checkin: checkin,
      checkout: checkout,
      noOfAdults: noOfAdults,
      noOfHotels: noOfHotels,
      noOfRooms: noOfRooms,
    );
  }
}

@JsonSerializable(explicitToJson: true)
class HotelResponseModel {
  @JsonKey(name: "search_id")
  final dynamic searchId;
  @JsonKey(name: "hotel_code")
  final dynamic hotelCode;
  @JsonKey(name: "acc_type")
  final dynamic accType;
  final dynamic name;
  final dynamic category;
  final dynamic description;
  final dynamic facilities;
  final GeolocationModel? geolocation;
  final HotelImagesModel? images;
  @JsonKey(name: "contact_details")
  final ContactDetailsModel? contactDetails;
  final dynamic currency;
  @JsonKey(name: "price_details")
  final PriceDetailsModel? priceDetails;
  final bool? refundable;
  @JsonKey(name: "cancellation_policy")
  final CancellationPolicyModel? cancellationPolicy;
  final DetailsModel? details;
  @JsonKey(name: "rooms")
  final List<RoomResponseModel>? roomDetails;
  @JsonKey(name: "supp_cards")
  final List<dynamic>? suppCards;

  const HotelResponseModel({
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

  factory HotelResponseModel.fromJson(Map<String, dynamic> json) => _$HotelResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$HotelResponseModelToJson(this);

  HotelResponseEntity toEntities() {
    return HotelResponseEntity(
      searchId: searchId,
      hotelCode: hotelCode,
      accType: accType,
      name: name,
      category: category,
      description: description,
      facilities: facilities,
      geolocation: geolocation?.toEntities(),
      images: images?.toEntities(),
      contactDetails: contactDetails?.toEntities(),
      currency: currency,
      priceDetails: priceDetails?.toEntities(),
      refundable: refundable,
      cancellationPolicy: cancellationPolicy?.toEntities(),
      details: details?.toEntities(),
      roomDetails: roomDetails?.map((e) => e.toEntities()).toList(),
      suppCards: suppCards,
    );
  }
}

@JsonSerializable(explicitToJson: true)
class CancellationPolicyModel {
  @JsonKey(name: "no_show_fee")
  final dynamic noShowFee;
  final List<DetailModel>? details;
  @JsonKey(name: "free_cancellation")
  final bool? freeCancellation;

  const CancellationPolicyModel({this.noShowFee, this.details, this.freeCancellation});

  factory CancellationPolicyModel.fromJson(Map<String, dynamic> json) => _$CancellationPolicyModelFromJson(json);
  Map<String, dynamic> toJson() => _$CancellationPolicyModelToJson(this);

  CancellationPolicyEntity toEntities() {
    return CancellationPolicyEntity(
      noShowFee: noShowFee,
      details: details?.map((e) => e.toEntities()).toList(),
      freeCancellation: freeCancellation,
    );
  }
}

@JsonSerializable(explicitToJson: true)
class DetailModel {
  final dynamic fee;
  @JsonKey(name: "from_date")
  final dynamic fromDate;

  const DetailModel({this.fee, this.fromDate});

  factory DetailModel.fromJson(Map<String, dynamic> json) => _$DetailModelFromJson(json);
  Map<String, dynamic> toJson() => _$DetailModelToJson(this);

  DetailEntity toEntities() {
    return DetailEntity(fee: fee, fromDate: fromDate);
  }
}

@JsonSerializable(explicitToJson: true)
class ContactDetailsModel {
  final dynamic email;
  final dynamic phone;
  final dynamic fax;
  @JsonKey(name: "website_url")
  final dynamic websiteUrl;
  final dynamic address;
  @JsonKey(name: "city_code")
  final dynamic cityCode;
  final dynamic country;

  const ContactDetailsModel({this.email, this.phone, this.fax, this.websiteUrl, this.address, this.cityCode, this.country});

  factory ContactDetailsModel.fromJson(Map<String, dynamic> json) => _$ContactDetailsModelFromJson(json);
  Map<String, dynamic> toJson() => _$ContactDetailsModelToJson(this);

  ContactDetailsEntity toEntities() {
    return ContactDetailsEntity(
      email: email,
      phone: phone,
      fax: fax,
      websiteUrl: websiteUrl,
      address: address,
      cityCode: cityCode,
      country: country,
    );
  }
}

@JsonSerializable(explicitToJson: true)
class DetailsModel {
  @JsonKey(name: "group_code")
  final dynamic groupCode;
  @JsonKey(name: "boarding_details")
  final List<dynamic>? boardingDetails;
  @JsonKey(name: "credit_deduction")
  final dynamic creditDeduction;
  @JsonKey(name: "has_promotions")
  final bool? hasPromotions;
  @JsonKey(name: "includes_boarding")
  final bool? includesBoarding;
  @JsonKey(name: "no_of_rooms")
  final dynamic noOfRooms;
  @JsonKey(name: "other_inclusions")
  final List<dynamic>? otherInclusions;
  @JsonKey(name: "pan_required")
  final bool? panRequired;
  @JsonKey(name: "payment_type")
  final List<dynamic>? paymentType;
  @JsonKey(name: "promotions_details")
  final List<dynamic>? promotionsDetails;
  @JsonKey(name: "rate_comments")
  final RateCommentsModel? rateComments;
  @JsonKey(name: "rate_key")
  final dynamic rateKey;
  @JsonKey(name: "rate_type")
  final dynamic rateType;
  @JsonKey(name: "room_code")
  final dynamic roomCode;
  @JsonKey(name: "supports_amendment")
  final bool? supportsAmendment;
  @JsonKey(name: "supports_cancellation")
  final bool? supportsCancellation;

  const DetailsModel({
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

  factory DetailsModel.fromJson(Map<String, dynamic> json) => _$DetailsModelFromJson(json);
  Map<String, dynamic> toJson() => _$DetailsModelToJson(this);

  DetailsEntity toEntities() {
    return DetailsEntity(
      groupCode: groupCode,
      boardingDetails: boardingDetails,
      creditDeduction: creditDeduction,
      hasPromotions: hasPromotions,
      includesBoarding: includesBoarding,
      noOfRooms: noOfRooms,
      otherInclusions: otherInclusions,
      panRequired: panRequired,
      paymentType: paymentType,
      promotionsDetails: promotionsDetails,
      rateComments: rateComments?.toEntities(),
      rateKey: rateKey,
      rateType: rateType,
      roomCode: roomCode,
      supportsAmendment: supportsAmendment,
      supportsCancellation: supportsCancellation,
    );
  }
}

@JsonSerializable(explicitToJson: true)
class RateCommentsModel {
  final dynamic mealplan;
  @JsonKey(name: "pax_comments")
  final dynamic paxComments;
  final dynamic remarks;
  @JsonKey(name: "MandatoryFee")
  final dynamic mandatoryFee;
  @JsonKey(name: "MandatoryTax")
  final dynamic mandatoryTax;

  const RateCommentsModel({this.mealplan, this.paxComments, this.remarks, this.mandatoryFee, this.mandatoryTax});

  factory RateCommentsModel.fromJson(Map<String, dynamic> json) => _$RateCommentsModelFromJson(json);
  Map<String, dynamic> toJson() => _$RateCommentsModelToJson(this);

  RateCommentsEntity toEntities() {
    return RateCommentsEntity(
      mealplan: mealplan,
      paxComments: paxComments,
      remarks: remarks,
      mandatoryFee: mandatoryFee,
      mandatoryTax: mandatoryTax,
    );
  }
}

@JsonSerializable(explicitToJson: true)
class GeolocationModel {
  final double? latitude;
  final double? longitude;

  const GeolocationModel({this.latitude, this.longitude});

  factory GeolocationModel.fromJson(Map<String, dynamic> json) => _$GeolocationModelFromJson(json);
  Map<String, dynamic> toJson() => _$GeolocationModelToJson(this);

  GeolocationEntity toEntities() {
    return GeolocationEntity(latitude: latitude, longitude: longitude);
  }
}

@JsonSerializable(explicitToJson: true)
class PriceDetailsModel {
  final dynamic price;
  final dynamic tax;
  @JsonKey(name: "total_price")
  final dynamic totalPrice;

  const PriceDetailsModel({this.price, this.tax, this.totalPrice});

  factory PriceDetailsModel.fromJson(Map<String, dynamic> json) => _$PriceDetailsModelFromJson(json);
  Map<String, dynamic> toJson() => _$PriceDetailsModelToJson(this);

  PriceDetailsEntity toEntities() {
    return PriceDetailsEntity(price: price, tax: tax, totalPrice: totalPrice);
  }
}

@JsonSerializable(explicitToJson: true)
class RoomResponseModel {
  @JsonKey(name: "price_details")
  final PriceDetailsModel? priceDetails;
  @JsonKey(name: "boarding_details")
  final List<dynamic>? boardingDetails;
  @JsonKey(name: "cancellation_policy")
  final dynamic cancellationPolicy;
  final dynamic description;
  @JsonKey(name: "no_of_rooms")
  final dynamic noOfRooms;
  @JsonKey(name: "room_type")
  final dynamic roomType;
  @JsonKey(name: "no_of_adults")
  final dynamic noOfAdults;
  @JsonKey(name: "no_of_children")
  final dynamic noOfChildren;
  @JsonKey(name: "children_ages")
  final List<dynamic>? childrenAges;
  @JsonKey(name: "room_reference")
  final dynamic roomReference;

  const RoomResponseModel({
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

  factory RoomResponseModel.fromJson(Map<String, dynamic> json) => _$RoomResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$RoomResponseModelToJson(this);

  RoomResponseEntity toEntities() {
    return RoomResponseEntity(
      priceDetails: priceDetails?.toEntities(),
      boardingDetails: boardingDetails,
      cancellationPolicy: cancellationPolicy,
      description: description,
      noOfRooms: noOfRooms,
      roomType: roomType,
      noOfAdults: noOfAdults,
      noOfChildren: noOfChildren,
      childrenAges: childrenAges,
      roomReference: roomReference,
    );
  }
}

@JsonSerializable(explicitToJson: true)
class HotelImagesModel {
  @JsonKey(name: "main_image")
  final dynamic mainImage;
  @JsonKey(name: "additional_images")
  final List<HotelAdditionalImageModel>? additionalImages;

  const HotelImagesModel({this.mainImage, this.additionalImages});

  factory HotelImagesModel.fromJson(Map<String, dynamic> json) => _$HotelImagesModelFromJson(json);
  Map<String, dynamic> toJson() => _$HotelImagesModelToJson(this);

  HotelImagesEntity toEntities() {
    return HotelImagesEntity(
      mainImage: mainImage,
      additionalImages: additionalImages?.map((e) => e.toEntities()).toList(),
    );
  }
}

@JsonSerializable(explicitToJson: true)
class HotelAdditionalImageModel {
  final dynamic id;
  @JsonKey(name: "image_url")
  final dynamic imageUrl;
  @JsonKey(name: "image_caption")
  final dynamic imageCaption;

  const HotelAdditionalImageModel({this.id, this.imageUrl, this.imageCaption});

  factory HotelAdditionalImageModel.fromJson(Map<String, dynamic> json) => _$HotelAdditionalImageModelFromJson(json);
  Map<String, dynamic> toJson() => _$HotelAdditionalImageModelToJson(this);

  HotelAdditionalImageEntity toEntities() {
    return HotelAdditionalImageEntity(
      id: id,
      imageUrl: imageUrl,
      imageCaption: imageCaption,
    );
  }
}
