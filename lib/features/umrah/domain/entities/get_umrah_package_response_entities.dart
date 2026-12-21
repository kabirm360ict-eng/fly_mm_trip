import 'package:equatable/equatable.dart';

class GetUmrahPackageResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final dynamic total;
  final List<GetUmrahPackageResponseDataEntities>? data;

  const GetUmrahPackageResponseEntities({this.success, this.message, this.total, this.data});

  @override
  List<Object?> get props => [success, message, total, data];
}

class GetUmrahPackageResponseDataEntities extends Equatable {
  final dynamic id;
  final dynamic packageName;
  final dynamic duration;
  final DateTime? validTillDate;
  final dynamic groupSize;
  final dynamic b2CPricePerPerson;
  final dynamic b2CDiscount;
  final dynamic b2CDiscountType;
  final dynamic slug;
  final List<ImageEntities>? images;

  const GetUmrahPackageResponseDataEntities({
    this.id,
    this.packageName,
    this.duration,
    this.validTillDate,
    this.groupSize,
    this.b2CPricePerPerson,
    this.b2CDiscount,
    this.b2CDiscountType,
    this.slug,
    this.images,
  });

  @override
  List<Object?> get props => [id, packageName, duration, validTillDate, groupSize, b2CPricePerPerson, b2CDiscount, b2CDiscountType, slug, images];
}

class ImageEntities extends Equatable {
  final dynamic id;
  final dynamic photo;

  const ImageEntities({this.id, this.photo});

  @override
  List<Object?> get props => [id, photo];
}
