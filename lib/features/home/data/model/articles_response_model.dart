import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/articles_response_entities.dart';

part 'articles_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class ArticleResponseModel {
  final bool? success;
  final dynamic message;
  final dynamic total;
  final List<ArticleResponseDataModel>? data;

  ArticleResponseModel({this.success, this.message, this.total, this.data});

  factory ArticleResponseModel.fromJson(Map<String, dynamic> json) => _$ArticleResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$ArticleResponseModelToJson(this);

  ArticlesResponseEntities toEntity() {
    return ArticlesResponseEntities(success: success, message: message, total: total, data: data?.map((e) => e.toEntity()).toList());
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ArticleResponseDataModel {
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
  final dynamic thumbnail;
  @JsonKey(name: 'thumbnail_details')
  final dynamic thumbnailDetails;
  final bool? status;
  final bool? deleted;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  ArticleResponseDataModel({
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

  factory ArticleResponseDataModel.fromJson(Map<String, dynamic> json) => _$ArticleResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$ArticleResponseDataModelToJson(this);

  ArticlesResponseDataEntities toEntity() {
    return ArticlesResponseDataEntities(
      id: id,
      title: title,
      slug: slug,
      categoryId: categoryId,
      category: category,
      categoryTitle: categoryTitle,
      categorySlug: categorySlug,
      thumbnail: thumbnail,
      thumbnailDetails: thumbnailDetails,
      status: status,
      deleted: deleted,
      createdAt: createdAt,
    );
  }
}
