import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/visa_application_details_response_entities.dart';

part 'visa_application_details_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class VisaApplicationDetailsResponseModel {
  final bool? success;
  final VisaApplicationDetailsResponseDataModel? data;

  VisaApplicationDetailsResponseModel({this.success, this.data});

  factory VisaApplicationDetailsResponseModel.fromJson(Map<String, dynamic> json) => _$VisaApplicationDetailsResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$VisaApplicationDetailsResponseModelToJson(this);

  VisaApplicationDetailsResponseEntities toEntity() {
    return VisaApplicationDetailsResponseEntities(success: success, data: data?.toEntity());
  }
}

@JsonSerializable()
class VisaApplicationDetailsResponseDataModel {
  final dynamic id;
  final dynamic userId;
  final dynamic username;
  final dynamic firstName;
  final dynamic lastName;
  final dynamic email;
  final dynamic visaId;
  final dynamic maxValidity;
  final dynamic type;
  final dynamic description;
  final dynamic fromDate;
  final dynamic toDate;
  final dynamic traveler;
  final dynamic visaFee;
  final dynamic processingFee;
  final dynamic payable;
  final DateTime? applicationDate;
  final dynamic contactEmail;
  final dynamic contactNumber;
  final dynamic whatsappNumber;
  final dynamic countryId;
  final dynamic bookingRef;
  final dynamic countryName;
  final dynamic countryIso;
  final List<TravelerDataModel>? travelerData;
  final List<TrackingDataModel>? trackingData;

  VisaApplicationDetailsResponseDataModel({
    this.id,
    this.userId,
    this.username,
    this.firstName,
    this.lastName,
    this.email,
    this.visaId,
    this.maxValidity,
    this.type,
    this.description,
    this.fromDate,
    this.toDate,
    this.traveler,
    this.visaFee,
    this.processingFee,
    this.payable,
    this.applicationDate,
    this.contactEmail,
    this.contactNumber,
    this.whatsappNumber,
    this.countryId,
    this.bookingRef,
    this.countryName,
    this.countryIso,
    this.travelerData,
    this.trackingData,
  });

  factory VisaApplicationDetailsResponseDataModel.fromJson(Map<String, dynamic> json) => _$VisaApplicationDetailsResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$VisaApplicationDetailsResponseDataModelToJson(this);

  VisaApplicationDetailsResponseDataEntities toEntity() {
    return VisaApplicationDetailsResponseDataEntities(
      id: id,
      userId: userId,
      username: username,
      firstName: firstName,
      lastName: lastName,
      email: email,
      visaId: visaId,
      maxValidity: maxValidity,
      type: type,
      description: description,
      fromDate: fromDate,
      toDate: toDate,
      traveler: traveler,
      visaFee: visaFee,
      processingFee: processingFee,
      payable: payable,
      applicationDate: applicationDate,
      contactEmail: contactEmail,
      contactNumber: contactNumber,
      whatsappNumber: whatsappNumber,
      countryId: countryId,
      bookingRef: bookingRef,
      countryName: countryName,
      countryIso: countryIso,
      travelerData: travelerData?.map((e) => e.toEntity()).toList(),
      trackingData: trackingData?.map((e) => e.toEntity()).toList(),
    );
  }
}

@JsonSerializable()
class TrackingDataModel {
  final dynamic id;
  final dynamic status;
  final dynamic details;
  final DateTime? createdDate;

  TrackingDataModel({this.id, this.status, this.details, this.createdDate});

  factory TrackingDataModel.fromJson(Map<String, dynamic> json) => _$TrackingDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$TrackingDataModelToJson(this);

  TrackingDataEntities toEntity() {
    return TrackingDataEntities(id: id, status: status, details: details, createdDate: createdDate);
  }
}

@JsonSerializable()
class TravelerDataModel {
  final dynamic id;
  final dynamic title;
  final dynamic firstName;
  final dynamic lastName;
  final dynamic type;
  final DateTime? dateOfBirth;
  final dynamic passportNumber;
  final DateTime? passportExpiryDate;
  final dynamic city;
  final dynamic countryName;
  final dynamic address;
  final dynamic passportType;
  final RequiredFieldsModel? requiredFields;

  TravelerDataModel({
    this.id,
    this.title,
    this.firstName,
    this.lastName,
    this.type,
    this.dateOfBirth,
    this.passportNumber,
    this.passportExpiryDate,
    this.city,
    this.countryName,
    this.address,
    this.passportType,
    this.requiredFields,
  });

  factory TravelerDataModel.fromJson(Map<String, dynamic> json) => _$TravelerDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$TravelerDataModelToJson(this);

  TravelerDataEntities toEntity() {
    return TravelerDataEntities(
      id: id,
      title: title,
      firstName: firstName,
      lastName: lastName,
      type: type,
      dateOfBirth: dateOfBirth,
      passportNumber: passportNumber,
      passportExpiryDate: passportExpiryDate,
      city: city,
      countryName: countryName,
      address: address,
      passportType: passportType,
      requiredFields: requiredFields?.toEntity(),
    );
  }
}

@JsonSerializable()
class RequiredFieldsModel {
  final dynamic passport;
  final dynamic nid;
  final dynamic birthCertificate;

  RequiredFieldsModel({this.passport, this.nid, this.birthCertificate});

  factory RequiredFieldsModel.fromJson(Map<String, dynamic> json) => _$RequiredFieldsModelFromJson(json);
  Map<String, dynamic> toJson() => _$RequiredFieldsModelToJson(this);

  RequiredFieldsEntities toEntity() {
    return RequiredFieldsEntities(passport: passport, nid: nid, birthCertificate: birthCertificate);
  }
}
