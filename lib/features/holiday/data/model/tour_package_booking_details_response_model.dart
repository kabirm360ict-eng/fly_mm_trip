import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/tour_package_booking_details_response_entities.dart';

part 'tour_package_booking_details_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class TourPackageBookingDetailsResponseModel {
  final bool? success;
  final dynamic message;
  final TourPackageBookingDetailsResponseDataModel? data;

  TourPackageBookingDetailsResponseModel({this.success, this.message, this.data});

  factory TourPackageBookingDetailsResponseModel.fromJson(Map<String, dynamic> json) => _$TourPackageBookingDetailsResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$TourPackageBookingDetailsResponseModelToJson(this);

  TourPackageBookingDetailsResponseEntities toEntity() {
    return TourPackageBookingDetailsResponseEntities(success: success, message: message, data: data?.toEntity());
  }
}

@JsonSerializable()
class TourPackageBookingDetailsResponseDataModel {
  final dynamic id;
  @JsonKey(name: 'tour_id')
  final dynamic tourId;
  @JsonKey(name: 'user_id')
  final dynamic userId;
  @JsonKey(name: 'traveler_adult')
  final dynamic travelerAdult;
  @JsonKey(name: 'traveler_child')
  final dynamic travelerChild;
  @JsonKey(name: 'adult_price')
  final dynamic adultPrice;
  @JsonKey(name: 'child_price')
  final dynamic childPrice;
  final dynamic discount;
  @JsonKey(name: 'discount_type')
  final dynamic discountType;
  @JsonKey(name: 'note_from_customer')
  final dynamic noteFromCustomer;
  @JsonKey(name: 'travel_date')
  final DateTime? travelDate;
  @JsonKey(name: 'double_room')
  final dynamic doubleRoom;
  @JsonKey(name: 'twin_room')
  final dynamic twinRoom;
  final dynamic status;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'first_name')
  final dynamic firstName;
  final dynamic email;
  final dynamic phone;
  final dynamic address;
  @JsonKey(name: 'contact_created_at')
  final DateTime? contactCreatedAt;
  final dynamic title;
  final dynamic details;
  @JsonKey(name: 'tour_type')
  final dynamic tourType;
  final dynamic duration;
  @JsonKey(name: 'is_featured')
  final bool? isFeatured;
  @JsonKey(name: 'valid_till_date')
  final DateTime? validTillDate;
  @JsonKey(name: 'group_size')
  final dynamic groupSize;
  @JsonKey(name: 'tour_status')
  final bool? tourStatus;
  @JsonKey(name: 'city_name')
  final dynamic cityName;
  final double? lat;
  final double? lng;
  @JsonKey(name: 'country_name')
  final dynamic countryName;
  @JsonKey(name: 'booking_ref')
  final dynamic bookingRef;
  final List<PhotoModel>? photos;
  @JsonKey(name: 'include_services')
  final List<CludeServiceModel>? includeServices;
  @JsonKey(name: 'exclude_services')
  final List<CludeServiceModel>? excludeServices;
  @JsonKey(name: 'highlight_services')
  final List<dynamic>? highlightServices;

  TourPackageBookingDetailsResponseDataModel({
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

  factory TourPackageBookingDetailsResponseDataModel.fromJson(Map<String, dynamic> json) =>
      _$TourPackageBookingDetailsResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$TourPackageBookingDetailsResponseDataModelToJson(this);

  TourPackageBookingDetailsResponseDataEntities toEntity() {
    return TourPackageBookingDetailsResponseDataEntities(
      id: id,
      tourId: tourId,
      userId: userId,
      travelerAdult: travelerAdult,
      travelerChild: travelerChild,
      adultPrice: adultPrice,
      childPrice: childPrice,
      discount: discount,
      discountType: discountType,
      noteFromCustomer: noteFromCustomer,
      travelDate: travelDate,
      doubleRoom: doubleRoom,
      twinRoom: twinRoom,
      status: status,
      createdAt: createdAt,
      firstName: firstName,
      email: email,
      phone: phone,
      address: address,
      contactCreatedAt: contactCreatedAt,
      title: title,
      details: details,
      tourType: tourType,
      duration: duration,
      isFeatured: isFeatured,
      validTillDate: validTillDate,
      groupSize: groupSize,
      tourStatus: tourStatus,
      cityName: cityName,
      lat: lat,
      lng: lng,
      countryName: countryName,
      bookingRef: bookingRef,
      photos: photos?.map((e) => e.toEntity()).toList(),
      includeServices: includeServices?.map((e) => e.toEntity()).toList(),
      excludeServices: excludeServices?.map((e) => e.toEntity()).toList(),
      highlightServices: highlightServices,
    );
  }
}

@JsonSerializable()
class CludeServiceModel {
  final dynamic id;
  final dynamic title;

  CludeServiceModel({this.id, this.title});

  factory CludeServiceModel.fromJson(Map<String, dynamic> json) => _$CludeServiceModelFromJson(json);
  Map<String, dynamic> toJson() => _$CludeServiceModelToJson(this);

  CludeServiceEntities toEntity() {
    return CludeServiceEntities(id: id, title: title);
  }
}

@JsonSerializable()
class PhotoModel {
  final dynamic id;
  final dynamic photo;

  PhotoModel({this.id, this.photo});

  factory PhotoModel.fromJson(Map<String, dynamic> json) => _$PhotoModelFromJson(json);
  Map<String, dynamic> toJson() => _$PhotoModelToJson(this);

  PhotoEntities toEntity() {
    return PhotoEntities(id: id, photo: photo);
  }
}
