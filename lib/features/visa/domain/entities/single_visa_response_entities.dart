import 'package:equatable/equatable.dart';

class SingleVisaListResponseEntities extends Equatable {
  final bool? success;
  final SingleVisaListResponseDataEntities? data;

  const SingleVisaListResponseEntities({this.success, this.data});

  @override
  List<Object?> get props => [success, data];
}

class SingleVisaListResponseDataEntities extends Equatable {
  final dynamic id;
  final dynamic countryId;
  final dynamic countryName;
  final dynamic iso;
  final dynamic visaFee;
  final dynamic processingFee;
  final dynamic maxValidity;
  final dynamic type;
  final dynamic description;
  final dynamic stayValidity;
  final dynamic visaMode;
  final dynamic processingType;
  final dynamic documentsDetails;
  final bool? status;
  final dynamic file;
  final RequiredFieldsEntities? requiredFields;

  const SingleVisaListResponseDataEntities({
    this.id,
    this.countryId,
    this.countryName,
    this.iso,
    this.visaFee,
    this.processingFee,
    this.maxValidity,
    this.type,
    this.description,
    this.stayValidity,
    this.visaMode,
    this.processingType,
    this.documentsDetails,
    this.status,
    this.file,
    this.requiredFields,
  });

  @override
  List<Object?> get props => [
    id,
    countryId,
    countryName,
    iso,
    visaFee,
    processingFee,
    maxValidity,
    type,
    description,
    stayValidity,
    visaMode,
    processingType,
    documentsDetails,
    status,
    file,
    requiredFields,
  ];
}

class RequiredFieldsEntities extends Equatable {
  final dynamic passport;

  const RequiredFieldsEntities({this.passport});

  @override
  List<Object?> get props => [passport];
}
