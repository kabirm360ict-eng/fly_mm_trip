// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verify_otp_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VerifyOtpRequestModel _$VerifyOtpRequestModelFromJson(
  Map<String, dynamic> json,
) => VerifyOtpRequestModel(
  email: json['email'],
  otp: json['otp'],
  payload: json['payload'] == null
      ? null
      : PayloadModel.fromJson(json['payload'] as Map<String, dynamic>),
);

Map<String, dynamic> _$VerifyOtpRequestModelToJson(
  VerifyOtpRequestModel instance,
) => <String, dynamic>{
  'email': ?instance.email,
  'otp': ?instance.otp,
  'payload': ?instance.payload?.toJson(),
};

PayloadModel _$PayloadModelFromJson(Map<String, dynamic> json) => PayloadModel(
  firstName: json['first_name'],
  lastName: json['last_name'],
  gender: json['gender'],
  email: json['email'],
  phoneNumber: json['phone_number'],
  username: json['username'],
  password: json['password'],
);

Map<String, dynamic> _$PayloadModelToJson(PayloadModel instance) =>
    <String, dynamic>{
      'first_name': ?instance.firstName,
      'last_name': ?instance.lastName,
      'gender': ?instance.gender,
      'email': ?instance.email,
      'phone_number': ?instance.phoneNumber,
      'username': ?instance.username,
      'password': ?instance.password,
    };
