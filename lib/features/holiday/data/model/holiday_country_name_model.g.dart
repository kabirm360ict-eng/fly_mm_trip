// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_country_name_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayCountryNameModel _$HolidayCountryNameModelFromJson(
  Map<String, dynamic> json,
) => HolidayCountryNameModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) => HolidayCountryNameDataModel.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$HolidayCountryNameModelToJson(
  HolidayCountryNameModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

HolidayCountryNameDataModel _$HolidayCountryNameDataModelFromJson(
  Map<String, dynamic> json,
) => HolidayCountryNameDataModel(
  id: json['id'],
  countryName: json['country_name'],
  cityCode: json['city_code'],
  iso: json['iso'],
);

Map<String, dynamic> _$HolidayCountryNameDataModelToJson(
  HolidayCountryNameDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'country_name': ?instance.countryName,
  'city_code': ?instance.cityCode,
  'iso': ?instance.iso,
};
