// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'article_details_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ArticleDetailsResponseModel _$ArticleDetailsResponseModelFromJson(
  Map<String, dynamic> json,
) => ArticleDetailsResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: json['data'] == null
      ? null
      : ArticleDetailsResponseDataModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$ArticleDetailsResponseModelToJson(
  ArticleDetailsResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.toJson(),
};

ArticleDetailsResponseDataModel _$ArticleDetailsResponseDataModelFromJson(
  Map<String, dynamic> json,
) => ArticleDetailsResponseDataModel(
  id: json['id'],
  title: json['title'],
  slug: json['slug'],
  categoryId: json['category_id'],
  category: json['category'],
  categoryTitle: json['category_title'],
  categorySlug: json['category_slug'],
  description: json['description'],
  thumbnail: json['thumbnail'],
  deleted: json['deleted'] as bool?,
  thumbnailDetails: json['thumbnail_details'],
  status: json['status'] as bool?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$ArticleDetailsResponseDataModelToJson(
  ArticleDetailsResponseDataModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'slug': instance.slug,
  'category_id': instance.categoryId,
  'category': instance.category,
  'category_title': instance.categoryTitle,
  'category_slug': instance.categorySlug,
  'description': instance.description,
  'thumbnail': instance.thumbnail,
  'deleted': instance.deleted,
  'thumbnail_details': instance.thumbnailDetails,
  'status': instance.status,
  'created_at': instance.createdAt?.toIso8601String(),
};
