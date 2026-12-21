// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_country_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetCountryModel _$GetCountryModelFromJson(Map<String, dynamic> json) =>
    GetCountryModel(
      success: json['success'] as bool?,
      message: json['message'],
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => GetCountryDataModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$GetCountryModelToJson(GetCountryModel instance) =>
    <String, dynamic>{
      'success': ?instance.success,
      'message': ?instance.message,
      'data': ?instance.data?.map((e) => e.toJson()).toList(),
    };

GetCountryDataModel _$GetCountryDataModelFromJson(Map<String, dynamic> json) =>
    GetCountryDataModel(
      id: json['id'],
      name: json['name'],
      iso: json['iso'],
      iso3: json['iso3'],
      phoneCode: json['phone_code'],
    );

Map<String, dynamic> _$GetCountryDataModelToJson(
  GetCountryDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'name': ?instance.name,
  'iso': ?instance.iso,
  'iso3': ?instance.iso3,
  'phone_code': ?instance.phoneCode,
};
