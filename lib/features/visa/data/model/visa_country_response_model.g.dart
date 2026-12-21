// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'visa_country_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VisaCountryResponseModel _$VisaCountryResponseModelFromJson(
  Map<String, dynamic> json,
) => VisaCountryResponseModel(
  success: json['success'] as bool?,
  total: json['total'],
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) => VisaCountryResponseDataModel.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$VisaCountryResponseModelToJson(
  VisaCountryResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'total': ?instance.total,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

VisaCountryResponseDataModel _$VisaCountryResponseDataModelFromJson(
  Map<String, dynamic> json,
) => VisaCountryResponseDataModel(
  id: json['id'],
  name: json['name'],
  iso: json['iso'],
);

Map<String, dynamic> _$VisaCountryResponseDataModelToJson(
  VisaCountryResponseDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'name': ?instance.name,
  'iso': ?instance.iso,
};
