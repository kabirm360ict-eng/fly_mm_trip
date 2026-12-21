// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'visa_type_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VisaTypeResponseModel _$VisaTypeResponseModelFromJson(
  Map<String, dynamic> json,
) => VisaTypeResponseModel(
  success: json['success'] as bool?,
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) => VisaTypeResponseDataModel.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$VisaTypeResponseModelToJson(
  VisaTypeResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

VisaTypeResponseDataModel _$VisaTypeResponseDataModelFromJson(
  Map<String, dynamic> json,
) => VisaTypeResponseDataModel(id: json['id'], name: json['name']);

Map<String, dynamic> _$VisaTypeResponseDataModelToJson(
  VisaTypeResponseDataModel instance,
) => <String, dynamic>{'id': ?instance.id, 'name': ?instance.name};
