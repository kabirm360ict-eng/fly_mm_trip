import 'package:equatable/equatable.dart';

class ListOfTourPackageEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final dynamic total;
  final List<ListOfTourPackageDataEntities>? data;

  const ListOfTourPackageEntities({this.success, this.message, this.total, this.data});

  @override
  List<Object?> get props => [success, message, total, data];
}

class ListOfTourPackageDataEntities extends Equatable {
  final dynamic id;
  final dynamic title;
  final dynamic type;
  final dynamic tourType;
  final dynamic duration;
  final dynamic durationNight;
  final dynamic details;
  final DateTime? validTillDate;
  final DateTime? createdAt;
  final dynamic b2BAdultPrice;
  final dynamic b2CAdultPrice;
  final dynamic b2CChildPrice;
  final dynamic b2BChildPrice;
  final dynamic b2BDiscount;
  final dynamic b2CDiscount;
  final dynamic b2BDiscountType;
  final dynamic b2CDiscountType;
  final bool? status;
  final dynamic groupSize;
  final dynamic cityName;
  final dynamic countryName;
  final dynamic photo;

  const ListOfTourPackageDataEntities({
    this.id,
    this.title,
    this.type,
    this.tourType,
    this.duration,
    this.durationNight,
    this.details,
    this.validTillDate,
    this.createdAt,
    this.b2BAdultPrice,
    this.b2CAdultPrice,
    this.b2CChildPrice,
    this.b2BChildPrice,
    this.b2BDiscount,
    this.b2CDiscount,
    this.b2BDiscountType,
    this.b2CDiscountType,
    this.status,
    this.groupSize,
    this.cityName,
    this.countryName,
    this.photo,
  });

  @override
  List<Object?> get props => [
    id,
    title,
    type,
    tourType,
    duration,
    durationNight,
    details,
    validTillDate,
    createdAt,
    b2BAdultPrice,
    b2CAdultPrice,
    b2CChildPrice,
    b2BChildPrice,
    b2BDiscount,
    b2CDiscount,
    b2BDiscountType,
    b2CDiscountType,
    status,
    groupSize,
    cityName,
    countryName,
    photo,
  ];
}
