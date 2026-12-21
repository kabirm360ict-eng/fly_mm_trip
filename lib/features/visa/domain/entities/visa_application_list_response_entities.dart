import 'package:equatable/equatable.dart';

class VisaApplicationListResponseEntities extends Equatable {
  final bool? success;
  final dynamic total;
  final List<VisaApplicationListResponseDataEntities>? data;

  const VisaApplicationListResponseEntities({this.success, this.total, this.data});

  @override
  List<Object?> get props => [success, total, data];
}

class VisaApplicationListResponseDataEntities extends Equatable {
  final dynamic id;
  final dynamic userId;
  final dynamic username;
  final dynamic firstName;
  final dynamic lastName;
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
  final dynamic bookingRef;
  final dynamic countryName;

  const VisaApplicationListResponseDataEntities({
    this.id,
    this.userId,
    this.username,
    this.firstName,
    this.lastName,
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
    this.bookingRef,
    this.countryName,
  });

  @override
  List<Object?> get props => [
    id,
    userId,
    username,
    firstName,
    lastName,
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
    bookingRef,
    countryName,
  ];
}
