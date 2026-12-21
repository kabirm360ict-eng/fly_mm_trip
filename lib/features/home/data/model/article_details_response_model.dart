import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/article_details_response_entities.dart';

part 'article_details_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class ArticleDetailsResponseModel {
  final bool? success;
  final dynamic message;
  final ArticleDetailsResponseDataModel? data;

  ArticleDetailsResponseModel({this.success, this.message, this.data});

  factory ArticleDetailsResponseModel.fromJson(Map<String, dynamic> json) => _$ArticleDetailsResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$ArticleDetailsResponseModelToJson(this);

  ArticleDetailsResponseEntities toEntity() => ArticleDetailsResponseEntities(success: success, message: message, data: data?.toEntity());
}

@JsonSerializable()
class ArticleDetailsResponseDataModel {
  final dynamic id;
  final dynamic title;
  final dynamic slug;
  @JsonKey(name: 'category_id')
  final dynamic categoryId;
  final dynamic category;
  @JsonKey(name: 'category_title')
  final dynamic categoryTitle;
  @JsonKey(name: 'category_slug')
  final dynamic categorySlug;
  final dynamic description;
  final dynamic thumbnail;
  final bool? deleted;
  @JsonKey(name: 'thumbnail_details')
  final dynamic thumbnailDetails;
  final bool? status;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  ArticleDetailsResponseDataModel({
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

  factory ArticleDetailsResponseDataModel.fromJson(Map<String, dynamic> json) => _$ArticleDetailsResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$ArticleDetailsResponseDataModelToJson(this);

  ArticleDetailsResponseDataEntities toEntity() => ArticleDetailsResponseDataEntities(
    id: id,
    title: title,
    slug: slug,
    categoryId: categoryId,
    category: category,
    categoryTitle: categoryTitle,
    categorySlug: categorySlug,
    description: description,
    thumbnail: thumbnail,
    deleted: deleted,
    thumbnailDetails: thumbnailDetails,
    status: status,
    createdAt: createdAt,
  );
}
