// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'umrah_package_details_response_entities.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UmrahPackageDetailsResponseModel _$UmrahPackageDetailsResponseModelFromJson(
  Map<String, dynamic> json,
) => UmrahPackageDetailsResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: json['data'] == null
      ? null
      : UmrahPackageDetailsResponseDataModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$UmrahPackageDetailsResponseModelToJson(
  UmrahPackageDetailsResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.toJson(),
};

UmrahPackageDetailsResponseDataModel
_$UmrahPackageDetailsResponseDataModelFromJson(Map<String, dynamic> json) =>
    UmrahPackageDetailsResponseDataModel(
      id: json['id'],
      packageName: json['package_name'],
      slug: json['slug'],
      description: json['description'],
      duration: json['duration'],
      validTillDate: json['valid_till_date'] == null
          ? null
          : DateTime.parse(json['valid_till_date'] as String),
      groupSize: json['group_size'],
      b2CPricePerPerson: json['b2c_price_per_person'],
      b2CDiscount: json['b2c_discount'],
      b2CDiscountType: json['b2c_discount_type'],
      journeyStartDate: json['journey_start_date'] == null
          ? null
          : DateTime.parse(json['journey_start_date'] as String),
      journeyEndDate: json['journey_end_date'] == null
          ? null
          : DateTime.parse(json['journey_end_date'] as String),
      itinerary: json['itinerary'],
      totalAccommodation: json['total_accommodation'],
      totalDestination: json['total_destination'],
      meetingPoint: json['meeting_point'],
      paymentPolicy: json['payment_policy'],
      images: (json['images'] as List<dynamic>?)
          ?.map((e) => ImageModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      priceDetails: (json['price_details'] as List<dynamic>?)
          ?.map((e) => PriceDetailModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      accommodationDetails: json['accommodation_details'],
      include: json['include'],
    );

Map<String, dynamic> _$UmrahPackageDetailsResponseDataModelToJson(
  UmrahPackageDetailsResponseDataModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'package_name': instance.packageName,
  'slug': instance.slug,
  'description': instance.description,
  'duration': instance.duration,
  'valid_till_date': instance.validTillDate?.toIso8601String(),
  'group_size': instance.groupSize,
  'b2c_price_per_person': instance.b2CPricePerPerson,
  'b2c_discount': instance.b2CDiscount,
  'b2c_discount_type': instance.b2CDiscountType,
  'journey_start_date': instance.journeyStartDate?.toIso8601String(),
  'journey_end_date': instance.journeyEndDate?.toIso8601String(),
  'itinerary': instance.itinerary,
  'total_accommodation': instance.totalAccommodation,
  'total_destination': instance.totalDestination,
  'meeting_point': instance.meetingPoint,
  'payment_policy': instance.paymentPolicy,
  'images': instance.images,
  'price_details': instance.priceDetails,
  'accommodation_details': instance.accommodationDetails,
  'include': instance.include,
};

ImageModel _$ImageModelFromJson(Map<String, dynamic> json) =>
    ImageModel(id: json['id'], photo: json['photo']);

Map<String, dynamic> _$ImageModelToJson(ImageModel instance) =>
    <String, dynamic>{'id': instance.id, 'photo': instance.photo};

PriceDetailModel _$PriceDetailModelFromJson(Map<String, dynamic> json) =>
    PriceDetailModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
    );

Map<String, dynamic> _$PriceDetailModelToJson(PriceDetailModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
    };
