// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sign_up_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SignUpResponseModel _$SignUpResponseModelFromJson(Map<String, dynamic> json) =>
    SignUpResponseModel(
      success: json['success'] as bool?,
      message: json['message'],
      data: json['data'] == null
          ? null
          : SignUpResponseDataModel.fromJson(
              json['data'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$SignUpResponseModelToJson(
  SignUpResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.toJson(),
};

SignUpResponseDataModel _$SignUpResponseDataModelFromJson(
  Map<String, dynamic> json,
) => SignUpResponseDataModel(
  email: json['email'],
  payload: json['payload'] == null
      ? null
      : PayloadModel.fromJson(json['payload'] as Map<String, dynamic>),
);

Map<String, dynamic> _$SignUpResponseDataModelToJson(
  SignUpResponseDataModel instance,
) => <String, dynamic>{
  'email': ?instance.email,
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
