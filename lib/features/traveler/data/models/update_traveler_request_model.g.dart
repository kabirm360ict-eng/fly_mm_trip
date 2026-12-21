// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_traveler_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateTravelerRequestModel _$UpdateTravelerRequestModelFromJson(
  Map<String, dynamic> json,
) => UpdateTravelerRequestModel(
  reference: json['reference'],
  midName: json['mid_name'],
  surName: json['sur_name'],
  phone: json['phone'],
  status: json['status'],
  email: json['email'],
  dateOfBirth: json['date_of_birth'] == null
      ? null
      : DateTime.parse(json['date_of_birth'] as String),
  passportExpireDate: json['passport_expire_date'] == null
      ? null
      : DateTime.parse(json['passport_expire_date'] as String),
  passportNumber: json['passport_number'],
  frequentFlyerNumber: json['frequent_flyer_number'],
  frequentFlyerAirline: json['frequent_flyer_airline'],
);

Map<String, dynamic> _$UpdateTravelerRequestModelToJson(
  UpdateTravelerRequestModel instance,
) => <String, dynamic>{
  'reference': ?instance.reference,
  'mid_name': ?instance.midName,
  'sur_name': ?instance.surName,
  'phone': ?instance.phone,
  'status': ?instance.status,
  'email': ?instance.email,
  'date_of_birth': ?instance.dateOfBirth?.toIso8601String(),
  'passport_expire_date': ?instance.passportExpireDate?.toIso8601String(),
  'passport_number': ?instance.passportNumber,
  'frequent_flyer_number': ?instance.frequentFlyerNumber,
  'frequent_flyer_airline': ?instance.frequentFlyerAirline,
};
