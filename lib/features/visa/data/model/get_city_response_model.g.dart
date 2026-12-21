// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_city_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetCityResponseModel _$GetCityResponseModelFromJson(
  Map<String, dynamic> json,
) => GetCityResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => GetCityResponseDataModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$GetCityResponseModelToJson(
  GetCityResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

GetCityResponseDataModel _$GetCityResponseDataModelFromJson(
  Map<String, dynamic> json,
) => GetCityResponseDataModel(id: json['id'], name: json['name']);

Map<String, dynamic> _$GetCityResponseDataModelToJson(
  GetCityResponseDataModel instance,
) => <String, dynamic>{'id': ?instance.id, 'name': ?instance.name};
