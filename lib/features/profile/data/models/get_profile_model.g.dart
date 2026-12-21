// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_profile_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetProfileResponseModel _$GetProfileResponseModelFromJson(
  Map<String, dynamic> json,
) => GetProfileResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: json['data'] == null
      ? null
      : GetProfileResponseDataModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$GetProfileResponseModelToJson(
  GetProfileResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.toJson(),
};

GetProfileResponseDataModel _$GetProfileResponseDataModelFromJson(
  Map<String, dynamic> json,
) => GetProfileResponseDataModel(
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
);

Map<String, dynamic> _$GetProfileResponseDataModelToJson(
  GetProfileResponseDataModel instance,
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
};
