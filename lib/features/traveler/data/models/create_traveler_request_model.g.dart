// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_traveler_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateTravelerRequestModel _$CreateTravelerRequestModelFromJson(
  Map<String, dynamic> json,
) => CreateTravelerRequestModel(
  type: json['type'],
  reference: json['reference'],
  midName: json['mid_name'],
  surName: json['sur_name'],
  dateOfBirth: json['date_of_birth'] == null
      ? null
      : DateTime.parse(json['date_of_birth'] as String),
  email: json['email'],
  phone: json['phone'],
  passportNumber: json['passport_number'],
  passportExpireDate: json['passport_expire_date'] == null
      ? null
      : DateTime.parse(json['passport_expire_date'] as String),
  country: json['country'],
  gender: json['gender'],
);

Map<String, dynamic> _$CreateTravelerRequestModelToJson(
  CreateTravelerRequestModel instance,
) => <String, dynamic>{
  'type': ?instance.type,
  'reference': ?instance.reference,
  'mid_name': ?instance.midName,
  'sur_name': ?instance.surName,
  'date_of_birth': ?instance.dateOfBirth?.toIso8601String(),
  'email': ?instance.email,
  'phone': ?instance.phone,
  'passport_number': ?instance.passportNumber,
  'passport_expire_date': ?instance.passportExpireDate?.toIso8601String(),
  'country': ?instance.country,
  'gender': ?instance.gender,
};
