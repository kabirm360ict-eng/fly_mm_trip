import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/hotel_recheck_response_entities.dart';
part 'hotel_recheck_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class HotelRecheckResponseModel {
  final bool? success;
  final dynamic message;
  final HotelRecheckResponseDataModel? data;

  const HotelRecheckResponseModel({this.success, this.message, this.data});

  factory HotelRecheckResponseModel.fromJson(Map<String, dynamic> json) => _$HotelRecheckResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$HotelRecheckResponseModelToJson(this);

  HotelRecheckResponseEntities toEntities() {
    return HotelRecheckResponseEntities(success: success, message: message, data: data?.toEntities());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class HotelRecheckResponseDataModel {
  @JsonKey(name: 'acc_type')
  final dynamic accType;
  final int? category;
  final dynamic name;
  @JsonKey(name: 'hotel_code')
  final dynamic hotelCode;
  final dynamic description;
  final dynamic facilities;
  final GeolocationModel? geolocation;
  final ImagesModel? images;
  @JsonKey(name: 'contact_details')
  final ContactDetailsModel? contactDetails;
  @JsonKey(name: 'supp_cards')
  final List<dynamic>? suppCards;
  @JsonKey(name: 'hotel_extra_charges')
  final HotelExtraChargesModel? hotelExtraCharges;
  final FeeModel? fee;
  final List<RateModel>? rates;

  const HotelRecheckResponseDataModel({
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

  factory HotelRecheckResponseDataModel.fromJson(Map<String, dynamic> json) => _$HotelRecheckResponseDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$HotelRecheckResponseDataModelToJson(this);

  HotelRecheckResponseDataEntities toEntities() {
    return HotelRecheckResponseDataEntities(
      accType: accType,
      category: category,
      name: name,
      hotelCode: hotelCode,
      description: description,
      facilities: facilities,
      geolocation: geolocation?.toEntities(),
      images: images?.toEntities(),
      contactDetails: contactDetails?.toEntities(),
      suppCards: suppCards,
      hotelExtraCharges: hotelExtraCharges?.toEntities(),
      fee: fee?.toEntities(),
      rates: rates?.map((e) => e.toEntities()).toList(),
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class ContactDetailsModel {
  final dynamic email;
  final dynamic phone;
  final dynamic fax;
  @JsonKey(name: 'website_url')
  final dynamic websiteUrl;
  final dynamic address;
  @JsonKey(name: 'city_code')
  final dynamic cityCode;
  final dynamic country;

  const ContactDetailsModel({this.email, this.phone, this.fax, this.websiteUrl, this.address, this.cityCode, this.country});

  factory ContactDetailsModel.fromJson(Map<String, dynamic> json) => _$ContactDetailsModelFromJson(json);

  Map<String, dynamic> toJson() => _$ContactDetailsModelToJson(this);

  ContactDetailsEntities toEntities() {
    return ContactDetailsEntities(email: email, phone: phone, fax: fax, websiteUrl: websiteUrl, address: address, cityCode: cityCode, country: country);
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class FeeModel {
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

  const FeeModel({this.price, this.tax, this.totalPrice, this.markup, this.discount, this.agentMarkup, this.agentDiscount});

  factory FeeModel.fromJson(Map<String, dynamic> json) => _$FeeModelFromJson(json);

  Map<String, dynamic> toJson() => _$FeeModelToJson(this);

  FeeEntities toEntities() {
    return FeeEntities(price: price, tax: tax, totalPrice: totalPrice, markup: markup, discount: discount, agentMarkup: agentMarkup, agentDiscount: agentDiscount);
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GeolocationModel {
  final dynamic latitude;
  final dynamic longitude;

  const GeolocationModel({this.latitude, this.longitude});

  factory GeolocationModel.fromJson(Map<String, dynamic> json) => _$GeolocationModelFromJson(json);

  Map<String, dynamic> toJson() => _$GeolocationModelToJson(this);

  GeolocationEntities toEntities() {
    return GeolocationEntities(latitude: latitude, longitude: longitude);
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class HotelExtraChargesModel {
  @JsonKey(name: 'total_payable_amount')
  final dynamic totalPayableAmount;
  @JsonKey(name: 'payable_currency')
  final dynamic payableCurrency;
  @JsonKey(name: 'charges_name')
  final List<dynamic>? chargesName;

  const HotelExtraChargesModel({this.totalPayableAmount, this.payableCurrency, this.chargesName});

  factory HotelExtraChargesModel.fromJson(Map<String, dynamic> json) => _$HotelExtraChargesModelFromJson(json);

  Map<String, dynamic> toJson() => _$HotelExtraChargesModelToJson(this);

  HotelExtraChargesEntities toEntities() {
    return HotelExtraChargesEntities(totalPayableAmount: totalPayableAmount, payableCurrency: payableCurrency, chargesName: chargesName);
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class ImagesModel {
  @JsonKey(name: 'main_image')
  final dynamic mainImage;
  @JsonKey(name: 'additional_images')
  final List<AdditionalImageModel>? additionalImages;

  const ImagesModel({this.mainImage, this.additionalImages});

  factory ImagesModel.fromJson(Map<String, dynamic> json) => _$ImagesModelFromJson(json);

  Map<String, dynamic> toJson() => _$ImagesModelToJson(this);

  ImagesEntities toEntities() {
    return ImagesEntities(mainImage: mainImage, additionalImages: additionalImages?.map((e) => e.toEntities()).toList());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class AdditionalImageModel {
  final dynamic id;
  @JsonKey(name: 'image_url')
  final dynamic imageUrl;
  @JsonKey(name: 'image_caption')
  final dynamic imageCaption;
  @JsonKey(name: 'hotel_code')
  final dynamic hotelCode;

  const AdditionalImageModel({this.id, this.imageUrl, this.imageCaption, this.hotelCode});

  factory AdditionalImageModel.fromJson(Map<String, dynamic> json) => _$AdditionalImageModelFromJson(json);

  Map<String, dynamic> toJson() => _$AdditionalImageModelToJson(this);

  AdditionalImageEntities toEntities() {
    return AdditionalImageEntities(id: id, imageUrl: imageUrl, imageCaption: imageCaption, hotelCode: hotelCode);
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class RateModel {
  @JsonKey(name: 'boarding_details')
  final List<dynamic>? boardingDetails;
  @JsonKey(name: 'credit_deduction')
  final dynamic creditDeduction;
  @JsonKey(name: 'group_code')
  final dynamic groupCode;
  @JsonKey(name: 'has_promotions')
  final bool? hasPromotions;
  @JsonKey(name: 'includes_boarding')
  final bool? includesBoarding;
  @JsonKey(name: 'no_of_rooms')
  final int? noOfRooms;
  @JsonKey(name: 'other_inclusions')
  final List<dynamic>? otherInclusions;
  @JsonKey(name: 'pan_required')
  final bool? panRequired;
  @JsonKey(name: 'payment_type')
  final List<dynamic>? paymentType;
  final dynamic currency;
  @JsonKey(name: 'price_details')
  final FeeModel? priceDetails;
  @JsonKey(name: 'payable_at_hotel')
  final PayableAtHotelModel? payableAtHotel;
  final bool? refundable;
  @JsonKey(name: 'promotions_details')
  final List<dynamic>? promotionsDetails;
  @JsonKey(name: 'rate_comments')
  final RateCommentsModel? rateComments;
  @JsonKey(name: 'rate_key')
  final dynamic rateKey;
  @JsonKey(name: 'rate_type')
  final dynamic rateType;
  @JsonKey(name: 'room_code')
  final dynamic roomCode;
  final List<RoomModel>? rooms;
  @JsonKey(name: 'supports_amendment')
  final bool? supportsAmendment;
  @JsonKey(name: 'supports_cancellation')
  final bool? supportsCancellation;

  const RateModel({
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

  factory RateModel.fromJson(Map<String, dynamic> json) => _$RateModelFromJson(json);

  Map<String, dynamic> toJson() => _$RateModelToJson(this);

  RateEntities toEntities() {
    return RateEntities(
      boardingDetails: boardingDetails,
      creditDeduction: creditDeduction,
      groupCode: groupCode,
      hasPromotions: hasPromotions,
      includesBoarding: includesBoarding,
      noOfRooms: noOfRooms,
      otherInclusions: otherInclusions,
      panRequired: panRequired,
      paymentType: paymentType,
      currency: currency,
      priceDetails: priceDetails?.toEntities(),
      payableAtHotel: payableAtHotel?.toEntities(),
      refundable: refundable,
      promotionsDetails: promotionsDetails,
      rateComments: rateComments?.toEntities(),
      rateKey: rateKey,
      rateType: rateType,
      roomCode: roomCode,
      rooms: rooms?.map((e) => e.toEntities()).toList(),
      supportsAmendment: supportsAmendment,
      supportsCancellation: supportsCancellation,
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class PayableAtHotelModel {
  final dynamic currency;
  final List<dynamic>? name;
  @JsonKey(name: 'total_amount')
  final dynamic totalAmount;

  const PayableAtHotelModel({this.currency, this.name, this.totalAmount});

  factory PayableAtHotelModel.fromJson(Map<String, dynamic> json) => _$PayableAtHotelModelFromJson(json);

  Map<String, dynamic> toJson() => _$PayableAtHotelModelToJson(this);

  PayableAtHotelEntities toEntities() {
    return PayableAtHotelEntities(currency: currency, name: name, totalAmount: totalAmount);
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class RateCommentsModel {
  @JsonKey(name: 'checkin_begin_time')
  final dynamic checkinBeginTime;
  @JsonKey(name: 'checkin_end_time')
  final dynamic checkinEndTime;
  @JsonKey(name: 'checkin_instructions')
  final dynamic checkinInstructions;
  @JsonKey(name: 'checkin_special_instructions')
  final dynamic checkinSpecialInstructions;
  @JsonKey(name: 'checkin_min_age')
  final dynamic checkinMinAge;
  @JsonKey(name: 'checkout_time')
  final dynamic checkoutTime;
  final dynamic policies;
  final dynamic mealplan;
  @JsonKey(name: 'pax_comments')
  final dynamic paxComments;
  final dynamic remarks;

  const RateCommentsModel({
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

  factory RateCommentsModel.fromJson(Map<String, dynamic> json) => _$RateCommentsModelFromJson(json);

  Map<String, dynamic> toJson() => _$RateCommentsModelToJson(this);

  RateCommentsEntities toEntities() {
    return RateCommentsEntities(
      checkinBeginTime: checkinBeginTime,
      checkinEndTime: checkinEndTime,
      checkinInstructions: checkinInstructions,
      checkinSpecialInstructions: checkinSpecialInstructions,
      checkinMinAge: checkinMinAge,
      checkoutTime: checkoutTime,
      policies: policies,
      mealplan: mealplan,
      paxComments: paxComments,
      remarks: remarks,
    );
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

  const RoomModel({this.description, this.noOfRooms, this.roomType, this.noOfAdults, this.noOfChildren, this.roomReference});

  factory RoomModel.fromJson(Map<String, dynamic> json) => _$RoomModelFromJson(json);

  Map<String, dynamic> toJson() => _$RoomModelToJson(this);

  RoomEntities toEntities() {
    return RoomEntities(description: description, noOfRooms: noOfRooms, roomType: roomType, noOfAdults: noOfAdults, noOfChildren: noOfChildren, roomReference: roomReference);
  }
}
