// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_password_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChangePasswordRequestModel _$ChangePasswordRequestModelFromJson(
  Map<String, dynamic> json,
) => ChangePasswordRequestModel(
  oldPassword: json['old_password'],
  newPassword: json['new_password'],
);

Map<String, dynamic> _$ChangePasswordRequestModelToJson(
  ChangePasswordRequestModel instance,
) => <String, dynamic>{
  'old_password': ?instance.oldPassword,
  'new_password': ?instance.newPassword,
};
