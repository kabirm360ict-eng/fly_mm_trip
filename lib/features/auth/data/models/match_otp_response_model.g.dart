// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'match_otp_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MatchOtpResponseModel _$MatchOtpResponseModelFromJson(
  Map<String, dynamic> json,
) => MatchOtpResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  token: json['token'],
);

Map<String, dynamic> _$MatchOtpResponseModelToJson(
  MatchOtpResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'token': ?instance.token,
};
