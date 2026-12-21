import 'package:equatable/equatable.dart';

class GetVisaListResponseEntities extends Equatable {
  final bool? success;
  final dynamic total;
  final List<GetVisaListResponseDataEntities>? data;

  const GetVisaListResponseEntities({this.success, this.total, this.data});

  @override
  List<Object?> get props => [success, total, data];
}

class GetVisaListResponseDataEntities extends Equatable {
  final dynamic id;
  final dynamic countryId;
  final dynamic countryName;
  final dynamic visaFee;
  final dynamic processingFee;
  final dynamic type;
  final dynamic maxValidity;
  final dynamic description;
  final dynamic stayValidity;
  final dynamic processingType;
  final bool? status;
  final dynamic file;

  const GetVisaListResponseDataEntities({
    this.id,
    this.countryId,
    this.countryName,
    this.visaFee,
    this.processingFee,
    this.type,
    this.maxValidity,
    this.description,
    this.stayValidity,
    this.processingType,
    this.status,
    this.file,
  });

  @override
  List<Object?> get props => [
    id,
    countryId,
    countryName,
    visaFee,
    processingFee,
    type,
    maxValidity,
    description,
    stayValidity,
    processingType,
    status,
    file,
  ];
}
