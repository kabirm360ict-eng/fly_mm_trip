// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_profile_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateProfileResponseModel _$UpdateProfileResponseModelFromJson(
  Map<String, dynamic> json,
) => UpdateProfileResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: json['data'] == null
      ? null
      : UpdateProfileResponseDataModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$UpdateProfileResponseModelToJson(
  UpdateProfileResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.toJson(),
};

UpdateProfileResponseDataModel _$UpdateProfileResponseDataModelFromJson(
  Map<String, dynamic> json,
) => UpdateProfileResponseDataModel(
  username: json['username'],
  firstName: json['first_name'],
  lastName: json['last_name'],
  gender: json['gender'],
  photo: json['photo'],
);

Map<String, dynamic> _$UpdateProfileResponseDataModelToJson(
  UpdateProfileResponseDataModel instance,
) => <String, dynamic>{
  'username': ?instance.username,
  'first_name': ?instance.firstName,
  'last_name': ?instance.lastName,
  'gender': ?instance.gender,
  'photo': ?instance.photo,
};
