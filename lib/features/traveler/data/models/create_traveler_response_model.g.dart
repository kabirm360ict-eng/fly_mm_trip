// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_traveler_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateTravelerResponseModel _$CreateTravelerResponseModelFromJson(
  Map<String, dynamic> json,
) => CreateTravelerResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
);

Map<String, dynamic> _$CreateTravelerResponseModelToJson(
  CreateTravelerResponseModel instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
};
