import 'package:equatable/equatable.dart';

class GalleryResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final dynamic total;
  final List<GalleryResponseDataEntities>? data;

  const GalleryResponseEntities({this.success, this.message, this.total, this.data});

  @override
  List<Object?> get props => [success, message, total, data];
}

class GalleryResponseDataEntities extends Equatable {
  final dynamic id;
  final dynamic attachment;
  final dynamic title;
  final dynamic description;
  final bool? status;
  final DateTime? createdAt;

  const GalleryResponseDataEntities({this.id, this.attachment, this.title, this.description, this.status, this.createdAt});

  @override
  List<Object?> get props => [id, attachment, title, description, status, createdAt];
}
