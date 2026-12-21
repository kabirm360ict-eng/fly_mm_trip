// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'airport_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AirportResponseModel _$AirportResponseModelFromJson(
  Map<String, dynamic> json,
) => AirportResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  total: json['total'],
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => AirportResponseDataModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$AirportResponseModelToJson(
  AirportResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'total': ?instance.total,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

AirportResponseDataModel _$AirportResponseDataModelFromJson(
  Map<String, dynamic> json,
) => AirportResponseDataModel(
  id: json['id'],
  countryId: json['country_id'],
  country: json['country'],
  iso: json['iso'],
  name: json['name'],
  iataCode: json['iata_code'],
  cityId: json['city_id'],
  cityName: json['city_name'],
);

Map<String, dynamic> _$AirportResponseDataModelToJson(
  AirportResponseDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'country_id': ?instance.countryId,
  'country': ?instance.country,
  'iso': ?instance.iso,
  'name': ?instance.name,
  'iata_code': ?instance.iataCode,
  'city_id': ?instance.cityId,
  'city_name': ?instance.cityName,
};
