import 'package:equatable/equatable.dart';

class SingleTourPackageEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final SingleTourPackageDataEntities? data;

  const SingleTourPackageEntities({this.success, this.message, this.data});

  @override
  List<Object?> get props => [success, message, data];
}

class SingleTourPackageDataEntities extends Equatable {
  final dynamic id;
  final dynamic cityId;
  final dynamic title;
  final dynamic details;
  final dynamic tourType;
  final dynamic duration;
  final dynamic durationNight;
  final bool? isFeatured;
  final DateTime? validTillDate;
  final dynamic groupSize;
  final bool? status;
  final dynamic createdBy;
  final DateTime? createdAt;
  final bool? isDeleted;
  final dynamic itinerary;
  final dynamic cancellationPolicy;
  final dynamic tax;
  final dynamic generalCondition;
  final dynamic installment;
  final dynamic b2BAdultPrice;
  final dynamic b2BChildPrice;
  final dynamic b2CAdultPrice;
  final dynamic b2CChildPrice;
  final dynamic b2BDiscount;
  final dynamic b2CDiscount;
  final dynamic b2BDiscountType;
  final dynamic b2CDiscountType;
  final dynamic type;
  final dynamic cityName;
  final dynamic countryName;
  final List<PhotoEntities>? photos;
  final List<CludeServiceEntities>? includeServices;
  final List<CludeServiceEntities>? excludeServices;
  final List<dynamic>? highlightServices;

  const SingleTourPackageDataEntities({
    this.id,
    this.cityId,
    this.title,
    this.details,
    this.tourType,
    this.duration,
    this.durationNight,
    this.isFeatured,
    this.validTillDate,
    this.groupSize,
    this.status,
    this.createdBy,
    this.createdAt,
    this.isDeleted,
    this.itinerary,
    this.cancellationPolicy,
    this.tax,
    this.generalCondition,
    this.installment,
    this.b2BAdultPrice,
    this.b2BChildPrice,
    this.b2CAdultPrice,
    this.b2CChildPrice,
    this.b2BDiscount,
    this.b2CDiscount,
    this.b2BDiscountType,
    this.b2CDiscountType,
    this.type,
    this.cityName,
    this.countryName,
    this.photos,
    this.includeServices,
    this.excludeServices,
    this.highlightServices,
  });

  @override
  List<Object?> get props => [
    id,
    cityId,
    title,
    details,
    tourType,
    duration,
    durationNight,
    isFeatured,
    validTillDate,
    groupSize,
    status,
    createdBy,
    createdAt,
    isDeleted,
    itinerary,
    cancellationPolicy,
    tax,
    generalCondition,
    installment,
    b2BAdultPrice,
    b2BChildPrice,
    b2CAdultPrice,
    b2CChildPrice,
    b2BDiscount,
    b2CDiscount,
    b2BDiscountType,
    b2CDiscountType,
    type,
    cityName,
    countryName,
    photos,
    includeServices,
    excludeServices,
    highlightServices,
  ];
}

class CludeServiceEntities extends Equatable {
  final dynamic id;
  final dynamic title;

  const CludeServiceEntities({this.id, this.title});

  @override
  List<Object?> get props => [id, title];
}

class PhotoEntities extends Equatable {
  final dynamic id;
  final dynamic photo;

  const PhotoEntities({this.id, this.photo});

  @override
  List<Object?> get props => [id, photo];
}
