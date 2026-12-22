// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'forgot_password_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ForgotPasswordRequestModel _$ForgotPasswordRequestModelFromJson(
  Map<String, dynamic> json,
) => ForgotPasswordRequestModel(
  type: json['type'],
  email: json['email'],
  captchaToken: json['captchaToken'] as String?,
);

Map<String, dynamic> _$ForgotPasswordRequestModelToJson(
  ForgotPasswordRequestModel instance,
) => <String, dynamic>{
  'type': ?instance.type,
  'email': ?instance.email,
  'captchaToken': ?instance.captchaToken,
};
