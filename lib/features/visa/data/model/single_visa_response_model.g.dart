// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'single_visa_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SingleVisaListResponseModel _$SingleVisaListResponseModelFromJson(
  Map<String, dynamic> json,
) => SingleVisaListResponseModel(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : SingleVisaListResponseDataModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$SingleVisaListResponseModelToJson(
  SingleVisaListResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'data': ?instance.data?.toJson(),
};

SingleVisaListResponseDataModel _$SingleVisaListResponseDataModelFromJson(
  Map<String, dynamic> json,
) => SingleVisaListResponseDataModel(
  id: json['id'],
  countryId: json['country_id'],
  countryName: json['country_name'],
  iso: json['iso'],
  visaFee: json['visa_fee'],
  processingFee: json['processing_fee'],
  maxValidity: json['max_validity'],
  type: json['type'],
  description: json['description'],
  stayValidity: json['stay_validity'],
  visaMode: json['visa_mode'],
  processingType: json['processing_type'],
  documentsDetails: json['documents_details'],
  status: json['status'] as bool?,
  file: json['file'],
  requiredFields: json['required_fields'] == null
      ? null
      : RequiredFieldModel.fromJson(
          json['required_fields'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$SingleVisaListResponseDataModelToJson(
  SingleVisaListResponseDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'country_id': ?instance.countryId,
  'country_name': ?instance.countryName,
  'iso': ?instance.iso,
  'visa_fee': ?instance.visaFee,
  'processing_fee': ?instance.processingFee,
  'max_validity': ?instance.maxValidity,
  'type': ?instance.type,
  'description': ?instance.description,
  'stay_validity': ?instance.stayValidity,
  'visa_mode': ?instance.visaMode,
  'processing_type': ?instance.processingType,
  'documents_details': ?instance.documentsDetails,
  'status': ?instance.status,
  'file': ?instance.file,
  'required_fields': ?instance.requiredFields?.toJson(),
};

RequiredFieldModel _$RequiredFieldModelFromJson(Map<String, dynamic> json) =>
    RequiredFieldModel(passport: json['passport']);

Map<String, dynamic> _$RequiredFieldModelToJson(RequiredFieldModel instance) =>
    <String, dynamic>{'passport': ?instance.passport};
