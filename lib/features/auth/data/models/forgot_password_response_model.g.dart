// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'forgot_password_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ForgotPasswordResponseModel _$ForgotPasswordResponseModelFromJson(
  Map<String, dynamic> json,
) => ForgotPasswordResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: json['data'] == null
      ? null
      : ForgotPasswordResponseDataModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$ForgotPasswordResponseModelToJson(
  ForgotPasswordResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.toJson(),
};

ForgotPasswordResponseDataModel _$ForgotPasswordResponseDataModelFromJson(
  Map<String, dynamic> json,
) => ForgotPasswordResponseDataModel(email: json['email']);

Map<String, dynamic> _$ForgotPasswordResponseDataModelToJson(
  ForgotPasswordResponseDataModel instance,
) => <String, dynamic>{'email': ?instance.email};
