import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/umrah_package_details_response_entities.dart';

part 'umrah_package_details_response_entities.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class UmrahPackageDetailsResponseModel {
  final bool? success;
  final dynamic message;
  final UmrahPackageDetailsResponseDataModel? data;

  UmrahPackageDetailsResponseModel({this.success, this.message, this.data});

  factory UmrahPackageDetailsResponseModel.fromJson(Map<String, dynamic> json) => _$UmrahPackageDetailsResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$UmrahPackageDetailsResponseModelToJson(this);

  UmrahPackageDetailsResponseEntities toEntities() =>
      UmrahPackageDetailsResponseEntities(success: success, message: message, data: data?.toEntities());
}

@JsonSerializable()
class UmrahPackageDetailsResponseDataModel {
  final dynamic id;
  @JsonKey(name: 'package_name')
  final dynamic packageName;
  final dynamic slug;
  final dynamic description;
  final dynamic duration;
  @JsonKey(name: 'valid_till_date')
  final DateTime? validTillDate;
  @JsonKey(name: 'group_size')
  final dynamic groupSize;
  @JsonKey(name: 'b2c_price_per_person')
  final dynamic b2CPricePerPerson;
  @JsonKey(name: 'b2c_discount')
  final dynamic b2CDiscount;
  @JsonKey(name: 'b2c_discount_type')
  final dynamic b2CDiscountType;
  @JsonKey(name: 'journey_start_date')
  final DateTime? journeyStartDate;
  @JsonKey(name: 'journey_end_date')
  final DateTime? journeyEndDate;
  final dynamic itinerary;
  @JsonKey(name: 'total_accommodation')
  final dynamic totalAccommodation;
  @JsonKey(name: 'total_destination')
  final dynamic totalDestination;
  @JsonKey(name: 'meeting_point')
  final dynamic meetingPoint;
  @JsonKey(name: 'payment_policy')
  final dynamic paymentPolicy;
  final List<ImageModel>? images;
  @JsonKey(name: 'price_details')
  final List<PriceDetailModel>? priceDetails;
  @JsonKey(name: 'accommodation_details')
  final dynamic accommodationDetails;
  final dynamic include;

  UmrahPackageDetailsResponseDataModel({
    this.id,
    this.packageName,
    this.slug,
    this.description,
    this.duration,
    this.validTillDate,
    this.groupSize,
    this.b2CPricePerPerson,
    this.b2CDiscount,
    this.b2CDiscountType,
    this.journeyStartDate,
    this.journeyEndDate,
    this.itinerary,
    this.totalAccommodation,
    this.totalDestination,
    this.meetingPoint,
    this.paymentPolicy,
    this.images,
    this.priceDetails,
    this.accommodationDetails,
    this.include,
  });

  factory UmrahPackageDetailsResponseDataModel.fromJson(Map<String, dynamic> json) => _$UmrahPackageDetailsResponseDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$UmrahPackageDetailsResponseDataModelToJson(this);

  UmrahPackageDetailsResponseDataEntities toEntities() => UmrahPackageDetailsResponseDataEntities(
    id: id,
    packageName: packageName,
    slug: slug,
    description: description,
    duration: duration,
    validTillDate: validTillDate,
    groupSize: groupSize,
    b2CPricePerPerson: b2CPricePerPerson,
    b2CDiscount: b2CDiscount,
    b2CDiscountType: b2CDiscountType,
    journeyStartDate: journeyStartDate,
    journeyEndDate: journeyEndDate,
    itinerary: itinerary,
    totalAccommodation: totalAccommodation,
    totalDestination: totalDestination,
    meetingPoint: meetingPoint,
    paymentPolicy: paymentPolicy,
    images: images?.map((e) => e.toEntities()).toList(),
    priceDetails: priceDetails?.map((e) => e.toEntities()).toList(),
    accommodationDetails: accommodationDetails,
    include: include,
  );
}

@JsonSerializable()
class ImageModel {
  final dynamic id;
  final dynamic photo;

  ImageModel({this.id, this.photo});

  factory ImageModel.fromJson(Map<String, dynamic> json) => _$ImageModelFromJson(json);

  Map<String, dynamic> toJson() => _$ImageModelToJson(this);

  ImageEntities toEntities() => ImageEntities(id: id, photo: photo);
}

@JsonSerializable()
class PriceDetailModel {
  final dynamic id;
  final dynamic title;
  final dynamic description;

  PriceDetailModel({this.id, this.title, this.description});

  factory PriceDetailModel.fromJson(Map<String, dynamic> json) => _$PriceDetailModelFromJson(json);

  Map<String, dynamic> toJson() => _$PriceDetailModelToJson(this);

  PriceDetailEntities toEntities() => PriceDetailEntities(id: id, title: title, description: description);
}
