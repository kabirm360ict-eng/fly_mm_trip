// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_password_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChangePasswordRequestModel _$ChangePasswordRequestModelFromJson(
  Map<String, dynamic> json,
) => ChangePasswordRequestModel(
  email: json['email'],
  password: json['password'],
  token: json['token'],
  captchaToken: json['captchaToken'] as String?,
);

Map<String, dynamic> _$ChangePasswordRequestModelToJson(
  ChangePasswordRequestModel instance,
) => <String, dynamic>{
  'email': ?instance.email,
  'password': ?instance.password,
  'token': ?instance.token,
  'captchaToken': ?instance.captchaToken,
};
