// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sigin_in_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SiginInResponseModel _$SiginInResponseModelFromJson(
  Map<String, dynamic> json,
) => SiginInResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: json['data'] == null
      ? null
      : SiginInResponseDataModel.fromJson(json['data'] as Map<String, dynamic>),
  token: json['token'],
  accessToken: json['access_token'],
  refreshToken: json['refresh_token'],
  expiresIn: (json['expires_in'] as num?)?.toInt(),
);

Map<String, dynamic> _$SiginInResponseModelToJson(
  SiginInResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.toJson(),
  'token': ?instance.token,
  'access_token': ?instance.accessToken,
  'refresh_token': ?instance.refreshToken,
  'expires_in': ?instance.expiresIn,
};

SiginInResponseDataModel _$SiginInResponseDataModelFromJson(
  Map<String, dynamic> json,
) => SiginInResponseDataModel(
  username: json['username'],
  firstName: json['first_name'],
  lastName: json['last_name'],
  gender: json['gender'],
  email: json['email'],
  phoneNumber: json['phone_number'],
  photo: json['photo'],
  isVerified: json['is_verified'] as bool?,
  status: json['status'] as bool?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  id: json['id'],
  password: json['password'],
);

Map<String, dynamic> _$SiginInResponseDataModelToJson(
  SiginInResponseDataModel instance,
) => <String, dynamic>{
  'username': ?instance.username,
  'first_name': ?instance.firstName,
  'last_name': ?instance.lastName,
  'gender': ?instance.gender,
  'email': ?instance.email,
  'phone_number': ?instance.phoneNumber,
  'photo': ?instance.photo,
  'is_verified': ?instance.isVerified,
  'status': ?instance.status,
  'created_at': ?instance.createdAt?.toIso8601String(),
  'id': ?instance.id,
  'password': ?instance.password,
};
