// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_support_booking_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateSupportBookingResponseModel _$CreateSupportBookingResponseModelFromJson(
  Map<String, dynamic> json,
) => CreateSupportBookingResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: json['data'] == null
      ? null
      : CreateSupportBookingResponseDataModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$CreateSupportBookingResponseModelToJson(
  CreateSupportBookingResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.toJson(),
};

CreateSupportBookingResponseDataModel
_$CreateSupportBookingResponseDataModelFromJson(Map<String, dynamic> json) =>
    CreateSupportBookingResponseDataModel(
      id: json['id'],
      attachmentsJson: json['attachmentsJson'],
    );

Map<String, dynamic> _$CreateSupportBookingResponseDataModelToJson(
  CreateSupportBookingResponseDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'attachmentsJson': ?instance.attachmentsJson,
};
