import 'package:equatable/equatable.dart';

class ArticlesResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final dynamic total;
  final List<ArticlesResponseDataEntities>? data;

  const ArticlesResponseEntities({this.success, this.message, this.total, this.data});

  @override
  List<Object?> get props => [success, message, total, data];
}

class ArticlesResponseDataEntities extends Equatable {
  final dynamic id;
  final dynamic title;
  final dynamic slug;
  final dynamic categoryId;
  final dynamic category;
  final dynamic categoryTitle;
  final dynamic categorySlug;
  final dynamic thumbnail;
  final dynamic thumbnailDetails;
  final bool? status;
  final bool? deleted;
  final DateTime? createdAt;

  const ArticlesResponseDataEntities({
    this.id,
    this.title,
    this.slug,
    this.categoryId,
    this.category,
    this.categoryTitle,
    this.categorySlug,
    this.thumbnail,
    this.thumbnailDetails,
    this.status,
    this.deleted,
    this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    title,
    slug,
    categoryId,
    category,
    categoryTitle,
    categorySlug,
    thumbnail,
    thumbnailDetails,
    status,
    deleted,
    createdAt,
  ];
}
