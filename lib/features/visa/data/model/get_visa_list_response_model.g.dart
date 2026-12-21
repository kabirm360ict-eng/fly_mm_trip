// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_visa_list_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetVisaListResponseModel _$GetVisaListResponseModelFromJson(
  Map<String, dynamic> json,
) => GetVisaListResponseModel(
  success: json['success'] as bool?,
  total: json['total'],
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) => GetVisaListResponseDataModel.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$GetVisaListResponseModelToJson(
  GetVisaListResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'total': ?instance.total,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

GetVisaListResponseDataModel _$GetVisaListResponseDataModelFromJson(
  Map<String, dynamic> json,
) => GetVisaListResponseDataModel(
  id: json['id'],
  countryId: json['country_id'],
  countryName: json['country_name'],
  visaFee: json['visa_fee'],
  processingFee: json['processing_fee'],
  type: json['type'],
  maxValidity: json['max_validity'],
  description: json['description'],
  stayValidity: json['stay_validity'],
  processingType: json['processing_type'],
  status: json['status'] as bool?,
  file: json['file'],
);

Map<String, dynamic> _$GetVisaListResponseDataModelToJson(
  GetVisaListResponseDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'country_id': ?instance.countryId,
  'country_name': ?instance.countryName,
  'visa_fee': ?instance.visaFee,
  'processing_fee': ?instance.processingFee,
  'type': ?instance.type,
  'max_validity': ?instance.maxValidity,
  'description': ?instance.description,
  'stay_validity': ?instance.stayValidity,
  'processing_type': ?instance.processingType,
  'status': ?instance.status,
  'file': ?instance.file,
};
