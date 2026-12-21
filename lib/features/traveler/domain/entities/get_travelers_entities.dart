import 'package:equatable/equatable.dart';

class GetTravelersEntities extends Equatable {
  final bool? success;
  final List<GetTravelersDataEntities>? data;
  final dynamic total;
  final dynamic message;

  const GetTravelersEntities({
    this.success,
    this.data,
    this.total,
    this.message,
  });

  @override
  List<Object?> get props => [success, data, total, message];
}

class GetTravelersDataEntities extends Equatable {
  final dynamic id;
  final dynamic reference;
  final dynamic midName;
  final dynamic surName;
  final dynamic phone;
  final dynamic type;
  final DateTime? dateOfBirth;
  final dynamic email;
  final dynamic city;
  final dynamic passportNumber;
  final DateTime? passportExpireDate;
  final dynamic frequentFlyerNumber;
  final dynamic frequentFlyerAirline;
  final dynamic country;
  final dynamic countryId;
  final dynamic gender;
  final dynamic status;
  final dynamic visaFile;
  final dynamic passportFile;
  final dynamic nationality;
  final dynamic issuingCountry;

  const GetTravelersDataEntities({
    this.id,
    this.reference,
    this.midName,
    this.surName,
    this.phone,
    this.type,
    this.dateOfBirth,
    this.email,
    this.city,
    this.passportNumber,
    this.passportExpireDate,
    this.frequentFlyerNumber,
    this.frequentFlyerAirline,
    this.country,
    this.countryId,
    this.gender,
    this.status,
    this.visaFile,
    this.passportFile,
    this.nationality,
    this.issuingCountry,
  });

  @override
  List<Object?> get props => [
    id,
    reference,
    midName,
    surName,
    phone,
    type,
    dateOfBirth,
    email,
    city,
    passportNumber,
    passportExpireDate,
    frequentFlyerNumber,
    frequentFlyerAirline,
    country,
    countryId,
    gender,
    status,
    visaFile,
    passportFile,
    nationality,
    issuingCountry,
  ];
}
