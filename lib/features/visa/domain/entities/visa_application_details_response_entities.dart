import 'package:equatable/equatable.dart';

class VisaApplicationDetailsResponseEntities extends Equatable {
  final bool? success;
  final VisaApplicationDetailsResponseDataEntities? data;

  const VisaApplicationDetailsResponseEntities({this.success, this.data});

  @override
  List<Object?> get props => [success, data];
}

class VisaApplicationDetailsResponseDataEntities extends Equatable {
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
  final List<TravelerDataEntities>? travelerData;
  final List<TrackingDataEntities>? trackingData;

  const VisaApplicationDetailsResponseDataEntities({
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

  @override
  List<Object?> get props => [
    id,
    userId,
    username,
    firstName,
    lastName,
    email,
    visaId,
    maxValidity,
    type,
    description,
    fromDate,
    toDate,
    traveler,
    visaFee,
    processingFee,
    payable,
    applicationDate,
    contactEmail,
    contactNumber,
    whatsappNumber,
    countryId,
    bookingRef,
    countryName,
    countryIso,
    travelerData,
    trackingData,
  ];
}

class TrackingDataEntities extends Equatable {
  final dynamic id;
  final dynamic status;
  final dynamic details;
  final DateTime? createdDate;

  const TrackingDataEntities({this.id, this.status, this.details, this.createdDate});

  @override
  List<Object?> get props => [id, status, details, createdDate];
}

class TravelerDataEntities extends Equatable {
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
  final RequiredFieldsEntities? requiredFields;

  const TravelerDataEntities({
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

  @override
  List<Object?> get props => [
    id,
    title,
    firstName,
    lastName,
    type,
    dateOfBirth,
    passportNumber,
    passportExpiryDate,
    city,
    countryName,
    address,
    passportType,
    requiredFields,
  ];
}

class RequiredFieldsEntities extends Equatable {
  final dynamic passport;
  final dynamic nid;
  final dynamic birthCertificate;

  const RequiredFieldsEntities({this.passport, this.nid, this.birthCertificate});

  @override
  List<Object?> get props => [passport, nid, birthCertificate];
}
