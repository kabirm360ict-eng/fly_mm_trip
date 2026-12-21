// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_travelers_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetTravelersModel _$GetTravelersModelFromJson(Map<String, dynamic> json) =>
    GetTravelersModel(
      success: json['success'] as bool?,
      data: (json['data'] as List<dynamic>?)
          ?.map(
            (e) => GetTravelersDataModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      total: json['total'],
      message: json['message'],
    );

Map<String, dynamic> _$GetTravelersModelToJson(GetTravelersModel instance) =>
    <String, dynamic>{
      'success': ?instance.success,
      'data': ?instance.data?.map((e) => e.toJson()).toList(),
      'total': ?instance.total,
      'message': ?instance.message,
    };

GetTravelersDataModel _$GetTravelersDataModelFromJson(
  Map<String, dynamic> json,
) => GetTravelersDataModel(
  id: json['id'],
  reference: json['reference'],
  midName: json['mid_name'],
  surName: json['sur_name'],
  phone: json['phone'],
  type: json['type'],
  dateOfBirth: json['date_of_birth'] == null
      ? null
      : DateTime.parse(json['date_of_birth'] as String),
  email: json['email'],
  city: json['city'],
  passportNumber: json['passport_number'],
  passportExpireDate: json['passport_expire_date'] == null
      ? null
      : DateTime.parse(json['passport_expire_date'] as String),
  frequentFlyerNumber: json['frequent_flyer_number'],
  frequentFlyerAirline: json['frequent_flyer_airline'],
  country: json['country'],
  countryId: json['country_id'],
  gender: json['gender'],
  status: json['status'],
  visaFile: json['visa_file'],
  passportFile: json['passport_file'],
  nationality: json['nationality'],
  issuingCountry: json['issuing_country'],
);

Map<String, dynamic> _$GetTravelersDataModelToJson(
  GetTravelersDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'reference': ?instance.reference,
  'mid_name': ?instance.midName,
  'sur_name': ?instance.surName,
  'phone': ?instance.phone,
  'type': ?instance.type,
  'date_of_birth': ?instance.dateOfBirth?.toIso8601String(),
  'email': ?instance.email,
  'city': ?instance.city,
  'passport_number': ?instance.passportNumber,
  'passport_expire_date': ?instance.passportExpireDate?.toIso8601String(),
  'frequent_flyer_number': ?instance.frequentFlyerNumber,
  'frequent_flyer_airline': ?instance.frequentFlyerAirline,
  'country': ?instance.country,
  'country_id': ?instance.countryId,
  'gender': ?instance.gender,
  'status': ?instance.status,
  'visa_file': ?instance.visaFile,
  'passport_file': ?instance.passportFile,
  'nationality': ?instance.nationality,
  'issuing_country': ?instance.issuingCountry,
};
