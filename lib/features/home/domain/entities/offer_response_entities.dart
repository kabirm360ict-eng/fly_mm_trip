import 'package:equatable/equatable.dart';

class OfferResponseEntities extends Equatable {
  final bool? success;
  final dynamic total;
  final List<OfferResponseDataEntities>? data;

  const OfferResponseEntities({this.success, this.total, this.data});

  @override
  List<Object?> get props => [success, total, data];
}

class OfferResponseDataEntities extends Equatable {
  final dynamic id;
  final dynamic title;
  final dynamic description;
  final dynamic banner;
  final DateTime? startDate;
  final DateTime? endDate;
  final dynamic status;
  final dynamic slug;
  final dynamic promoCodeId;
  final dynamic code;
  final DateTime? createdAt;

  const OfferResponseDataEntities({
    this.id,
    this.title,
    this.description,
    this.banner,
    this.startDate,
    this.endDate,
    this.status,
    this.slug,
    this.promoCodeId,
    this.code,
    this.createdAt,
  });

  @override
  List<Object?> get props => [id, title, description, banner, startDate, endDate, status, slug, promoCodeId, code, createdAt];
}
