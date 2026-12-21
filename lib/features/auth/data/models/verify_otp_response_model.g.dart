// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verify_otp_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VerifyOtpResponseModel _$VerifyOtpResponseModelFromJson(
  Map<String, dynamic> json,
) => VerifyOtpResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: json['data'] == null
      ? null
      : VerifyOtpResponseDataModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
  token: json['token'],
);

Map<String, dynamic> _$VerifyOtpResponseModelToJson(
  VerifyOtpResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.toJson(),
  'token': ?instance.token,
};

VerifyOtpResponseDataModel _$VerifyOtpResponseDataModelFromJson(
  Map<String, dynamic> json,
) => VerifyOtpResponseDataModel(
  id: json['id'],
  username: json['username'],
  firstName: json['first_name'],
  lastName: json['last_name'],
  gender: json['gender'],
  email: json['email'],
  phoneNumber: json['phone_number'],
  isVerified: json['is_verified'] as bool?,
  status: json['status'] as bool?,
  createDate: json['create_date'] == null
      ? null
      : DateTime.parse(json['create_date'] as String),
);

Map<String, dynamic> _$VerifyOtpResponseDataModelToJson(
  VerifyOtpResponseDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'username': ?instance.username,
  'first_name': ?instance.firstName,
  'last_name': ?instance.lastName,
  'gender': ?instance.gender,
  'email': ?instance.email,
  'phone_number': ?instance.phoneNumber,
  'is_verified': ?instance.isVerified,
  'status': ?instance.status,
  'create_date': ?instance.createDate?.toIso8601String(),
};
