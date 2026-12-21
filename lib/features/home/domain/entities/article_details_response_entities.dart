import 'package:equatable/equatable.dart';

class ArticleDetailsResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final ArticleDetailsResponseDataEntities? data;

  const ArticleDetailsResponseEntities({this.success, this.message, this.data});

  @override
  List<Object?> get props => [success, message, data];
}

class ArticleDetailsResponseDataEntities extends Equatable {
  final dynamic id;
  final dynamic title;
  final dynamic slug;
  final dynamic categoryId;
  final dynamic category;
  final dynamic categoryTitle;
  final dynamic categorySlug;
  final dynamic description;
  final dynamic thumbnail;
  final bool? deleted;
  final dynamic thumbnailDetails;
  final bool? status;
  final DateTime? createdAt;

  const ArticleDetailsResponseDataEntities({
    this.id,
    this.title,
    this.slug,
    this.categoryId,
    this.category,
    this.categoryTitle,
    this.categorySlug,
    this.description,
    this.thumbnail,
    this.deleted,
    this.thumbnailDetails,
    this.status,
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
    description,
    thumbnail,
    deleted,
    thumbnailDetails,
    status,
    createdAt,
  ];
}
