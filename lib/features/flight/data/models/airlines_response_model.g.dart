// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'airlines_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AirlinesResponseModel _$AirlinesResponseModelFromJson(
  Map<String, dynamic> json,
) => AirlinesResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  total: json['total'],
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) => AirlinesResponseDataModel.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$AirlinesResponseModelToJson(
  AirlinesResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'total': ?instance.total,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

AirlinesResponseDataModel _$AirlinesResponseDataModelFromJson(
  Map<String, dynamic> json,
) => AirlinesResponseDataModel(
  id: json['id'],
  code: json['code'],
  name: json['name'],
  logo: json['logo'],
);

Map<String, dynamic> _$AirlinesResponseDataModelToJson(
  AirlinesResponseDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'code': ?instance.code,
  'name': ?instance.name,
  'logo': ?instance.logo,
};
