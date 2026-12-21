// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'visa_application_details_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VisaApplicationDetailsResponseModel
_$VisaApplicationDetailsResponseModelFromJson(Map<String, dynamic> json) =>
    VisaApplicationDetailsResponseModel(
      success: json['success'] as bool?,
      data: json['data'] == null
          ? null
          : VisaApplicationDetailsResponseDataModel.fromJson(
              json['data'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$VisaApplicationDetailsResponseModelToJson(
  VisaApplicationDetailsResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'data': ?instance.data?.toJson(),
};

VisaApplicationDetailsResponseDataModel
_$VisaApplicationDetailsResponseDataModelFromJson(Map<String, dynamic> json) =>
    VisaApplicationDetailsResponseDataModel(
      id: json['id'],
      userId: json['userId'],
      username: json['username'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      email: json['email'],
      visaId: json['visaId'],
      maxValidity: json['maxValidity'],
      type: json['type'],
      description: json['description'],
      fromDate: json['fromDate'],
      toDate: json['toDate'],
      traveler: json['traveler'],
      visaFee: json['visaFee'],
      processingFee: json['processingFee'],
      payable: json['payable'],
      applicationDate: json['applicationDate'] == null
          ? null
          : DateTime.parse(json['applicationDate'] as String),
      contactEmail: json['contactEmail'],
      contactNumber: json['contactNumber'],
      whatsappNumber: json['whatsappNumber'],
      countryId: json['countryId'],
      bookingRef: json['bookingRef'],
      countryName: json['countryName'],
      countryIso: json['countryIso'],
      travelerData: (json['travelerData'] as List<dynamic>?)
          ?.map((e) => TravelerDataModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      trackingData: (json['trackingData'] as List<dynamic>?)
          ?.map((e) => TrackingDataModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$VisaApplicationDetailsResponseDataModelToJson(
  VisaApplicationDetailsResponseDataModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'userId': instance.userId,
  'username': instance.username,
  'firstName': instance.firstName,
  'lastName': instance.lastName,
  'email': instance.email,
  'visaId': instance.visaId,
  'maxValidity': instance.maxValidity,
  'type': instance.type,
  'description': instance.description,
  'fromDate': instance.fromDate,
  'toDate': instance.toDate,
  'traveler': instance.traveler,
  'visaFee': instance.visaFee,
  'processingFee': instance.processingFee,
  'payable': instance.payable,
  'applicationDate': instance.applicationDate?.toIso8601String(),
  'contactEmail': instance.contactEmail,
  'contactNumber': instance.contactNumber,
  'whatsappNumber': instance.whatsappNumber,
  'countryId': instance.countryId,
  'bookingRef': instance.bookingRef,
  'countryName': instance.countryName,
  'countryIso': instance.countryIso,
  'travelerData': instance.travelerData,
  'trackingData': instance.trackingData,
};

TrackingDataModel _$TrackingDataModelFromJson(Map<String, dynamic> json) =>
    TrackingDataModel(
      id: json['id'],
      status: json['status'],
      details: json['details'],
      createdDate: json['createdDate'] == null
          ? null
          : DateTime.parse(json['createdDate'] as String),
    );

Map<String, dynamic> _$TrackingDataModelToJson(TrackingDataModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': instance.status,
      'details': instance.details,
      'createdDate': instance.createdDate?.toIso8601String(),
    };

TravelerDataModel _$TravelerDataModelFromJson(Map<String, dynamic> json) =>
    TravelerDataModel(
      id: json['id'],
      title: json['title'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      type: json['type'],
      dateOfBirth: json['dateOfBirth'] == null
          ? null
          : DateTime.parse(json['dateOfBirth'] as String),
      passportNumber: json['passportNumber'],
      passportExpiryDate: json['passportExpiryDate'] == null
          ? null
          : DateTime.parse(json['passportExpiryDate'] as String),
      city: json['city'],
      countryName: json['countryName'],
      address: json['address'],
      passportType: json['passportType'],
      requiredFields: json['requiredFields'] == null
          ? null
          : RequiredFieldsModel.fromJson(
              json['requiredFields'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$TravelerDataModelToJson(TravelerDataModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'type': instance.type,
      'dateOfBirth': instance.dateOfBirth?.toIso8601String(),
      'passportNumber': instance.passportNumber,
      'passportExpiryDate': instance.passportExpiryDate?.toIso8601String(),
      'city': instance.city,
      'countryName': instance.countryName,
      'address': instance.address,
      'passportType': instance.passportType,
      'requiredFields': instance.requiredFields,
    };

RequiredFieldsModel _$RequiredFieldsModelFromJson(Map<String, dynamic> json) =>
    RequiredFieldsModel(
      passport: json['passport'],
      nid: json['nid'],
      birthCertificate: json['birthCertificate'],
    );

Map<String, dynamic> _$RequiredFieldsModelToJson(
  RequiredFieldsModel instance,
) => <String, dynamic>{
  'passport': instance.passport,
  'nid': instance.nid,
  'birthCertificate': instance.birthCertificate,
};
