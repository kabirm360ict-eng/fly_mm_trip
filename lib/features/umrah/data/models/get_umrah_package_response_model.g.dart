// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_umrah_package_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetUmrahPackageResponseModel _$GetUmrahPackageResponseModelFromJson(
  Map<String, dynamic> json,
) => GetUmrahPackageResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  total: json['total'],
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) => GetUmrahPackageResponseDataModel.fromJson(
          e as Map<String, dynamic>,
        ),
      )
      .toList(),
);

Map<String, dynamic> _$GetUmrahPackageResponseModelToJson(
  GetUmrahPackageResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'total': ?instance.total,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

GetUmrahPackageResponseDataModel _$GetUmrahPackageResponseDataModelFromJson(
  Map<String, dynamic> json,
) => GetUmrahPackageResponseDataModel(
  id: json['id'],
  packageName: json['package_name'],
  duration: json['duration'],
  validTillDate: json['valid_till_date'] == null
      ? null
      : DateTime.parse(json['valid_till_date'] as String),
  groupSize: json['group_size'],
  b2CPricePerPerson: json['b2c_price_per_person'],
  b2CDiscount: json['b2c_discount'],
  b2CDiscountType: json['b2c_discount_type'],
  slug: json['slug'],
  images: (json['images'] as List<dynamic>?)
      ?.map((e) => ImageModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$GetUmrahPackageResponseDataModelToJson(
  GetUmrahPackageResponseDataModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'package_name': instance.packageName,
  'duration': instance.duration,
  'valid_till_date': instance.validTillDate?.toIso8601String(),
  'group_size': instance.groupSize,
  'b2c_price_per_person': instance.b2CPricePerPerson,
  'b2c_discount': instance.b2CDiscount,
  'b2c_discount_type': instance.b2CDiscountType,
  'slug': instance.slug,
  'images': instance.images,
};

ImageModel _$ImageModelFromJson(Map<String, dynamic> json) =>
    ImageModel(id: json['id'], photo: json['photo']);

Map<String, dynamic> _$ImageModelToJson(ImageModel instance) =>
    <String, dynamic>{'id': instance.id, 'photo': instance.photo};
