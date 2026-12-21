// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'match_otp_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MatchOtpRequestModel _$MatchOtpRequestModelFromJson(
  Map<String, dynamic> json,
) => MatchOtpRequestModel(
  type: json['type'],
  email: json['email'],
  otp: json['otp'],
);

Map<String, dynamic> _$MatchOtpRequestModelToJson(
  MatchOtpRequestModel instance,
) => <String, dynamic>{
  'type': ?instance.type,
  'email': ?instance.email,
  'otp': ?instance.otp,
};
