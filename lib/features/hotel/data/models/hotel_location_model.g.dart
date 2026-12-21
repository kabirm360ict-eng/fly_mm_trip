// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hotel_location_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HotelLocationResponseModel _$HotelLocationResponseModelFromJson(
  Map<String, dynamic> json,
) => HotelLocationResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) =>
            HotelLocationResponseDataModel.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$HotelLocationResponseModelToJson(
  HotelLocationResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

HotelLocationResponseDataModel _$HotelLocationResponseDataModelFromJson(
  Map<String, dynamic> json,
) => HotelLocationResponseDataModel(
  id: json['id'],
  name: json['name'],
  code: json['code'],
  starCategory: json['star_category'],
  type: json['type'],
  cityCode: json['city_code'],
  cityName: json['city_name'],
  countryCode: json['country_code'],
  countryName: json['country_name'],
);

Map<String, dynamic> _$HotelLocationResponseDataModelToJson(
  HotelLocationResponseDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'name': ?instance.name,
  'code': ?instance.code,
  'star_category': ?instance.starCategory,
  'type': ?instance.type,
  'city_code': ?instance.cityCode,
  'city_name': ?instance.cityName,
  'country_code': ?instance.countryCode,
  'country_name': ?instance.countryName,
};
