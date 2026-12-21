// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'visa_application_list_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VisaApplicationListResponseModel _$VisaApplicationListResponseModelFromJson(
  Map<String, dynamic> json,
) => VisaApplicationListResponseModel(
  success: json['success'] as bool?,
  total: json['total'],
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) => VisaApplicationListResponseDataModel.fromJson(
          e as Map<String, dynamic>,
        ),
      )
      .toList(),
);

Map<String, dynamic> _$VisaApplicationListResponseModelToJson(
  VisaApplicationListResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'total': ?instance.total,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

VisaApplicationListResponseDataModel
_$VisaApplicationListResponseDataModelFromJson(Map<String, dynamic> json) =>
    VisaApplicationListResponseDataModel(
      id: json['id'],
      userId: json['user_id'],
      username: json['user_name'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      visaId: json['visa_id'],
      maxValidity: json['max_validity'],
      type: json['type'],
      description: json['description'],
      fromDate: json['from_date'],
      toDate: json['to_date'],
      traveler: json['traveler'],
      visaFee: json['visa_fee'],
      processingFee: json['processing_fee'],
      payable: json['payable'],
      applicationDate: json['application_date'] == null
          ? null
          : DateTime.parse(json['application_date'] as String),
      contactEmail: json['contact_email'],
      contactNumber: json['contact_number'],
      bookingRef: json['booking_ref'],
      countryName: json['country_name'],
    );

Map<String, dynamic> _$VisaApplicationListResponseDataModelToJson(
  VisaApplicationListResponseDataModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'user_name': instance.username,
  'first_name': instance.firstName,
  'last_name': instance.lastName,
  'visa_id': instance.visaId,
  'max_validity': instance.maxValidity,
  'type': instance.type,
  'description': instance.description,
  'from_date': instance.fromDate,
  'to_date': instance.toDate,
  'traveler': instance.traveler,
  'visa_fee': instance.visaFee,
  'processing_fee': instance.processingFee,
  'payable': instance.payable,
  'application_date': instance.applicationDate?.toIso8601String(),
  'contact_email': instance.contactEmail,
  'contact_number': instance.contactNumber,
  'booking_ref': instance.bookingRef,
  'country_name': instance.countryName,
};
