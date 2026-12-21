import 'package:equatable/equatable.dart';

class SpecialOfferEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final List<SpecialOfferDataEntities>? data;
  final dynamic total;

  const SpecialOfferEntities({this.success, this.message, this.data, this.total});

  @override
  List<Object?> get props => [success, message, data, total];
}

class SpecialOfferDataEntities extends Equatable {
  final dynamic id;
  final dynamic title;
  final dynamic description;
  final dynamic photo;
  final dynamic type;
  final dynamic status;
  final dynamic video;
  final dynamic createdById;
  final dynamic createdByName;
  final DateTime? createdAt;
  final dynamic panel;

  const SpecialOfferDataEntities({
    this.id,
    this.title,
    this.description,
    this.photo,
    this.type,
    this.status,
    this.video,
    this.createdById,
    this.createdByName,
    this.createdAt,
    this.panel,
  });

  @override
  List<Object?> get props => [id, title, description, photo, type, status, video, createdById, createdByName, createdAt, panel];
}
