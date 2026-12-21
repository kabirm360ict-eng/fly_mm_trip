// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'articles_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ArticleResponseModel _$ArticleResponseModelFromJson(
  Map<String, dynamic> json,
) => ArticleResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  total: json['total'],
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => ArticleResponseDataModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ArticleResponseModelToJson(
  ArticleResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'total': ?instance.total,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

ArticleResponseDataModel _$ArticleResponseDataModelFromJson(
  Map<String, dynamic> json,
) => ArticleResponseDataModel(
  id: json['id'],
  title: json['title'],
  slug: json['slug'],
  categoryId: json['category_id'],
  category: json['category'],
  categoryTitle: json['category_title'],
  categorySlug: json['category_slug'],
  thumbnail: json['thumbnail'],
  thumbnailDetails: json['thumbnail_details'],
  status: json['status'] as bool?,
  deleted: json['deleted'] as bool?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$ArticleResponseDataModelToJson(
  ArticleResponseDataModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'slug': instance.slug,
  'category_id': instance.categoryId,
  'category': instance.category,
  'category_title': instance.categoryTitle,
  'category_slug': instance.categorySlug,
  'thumbnail': instance.thumbnail,
  'thumbnail_details': instance.thumbnailDetails,
  'status': instance.status,
  'deleted': instance.deleted,
  'created_at': instance.createdAt?.toIso8601String(),
};
