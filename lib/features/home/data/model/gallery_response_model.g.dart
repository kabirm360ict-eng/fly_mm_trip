// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gallery_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GalleryResponseModel _$GalleryResponseModelFromJson(
  Map<String, dynamic> json,
) => GalleryResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  total: json['total'],
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => GalleryResponseDataModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$GalleryResponseModelToJson(
  GalleryResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'total': ?instance.total,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

GalleryResponseDataModel _$GalleryResponseDataModelFromJson(
  Map<String, dynamic> json,
) => GalleryResponseDataModel(
  id: json['id'],
  attachment: json['attachment'],
  title: json['title'],
  description: json['description'],
  status: json['status'] as bool?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$GalleryResponseDataModelToJson(
  GalleryResponseDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'attachment': ?instance.attachment,
  'title': ?instance.title,
  'description': ?instance.description,
  'status': ?instance.status,
  'created_at': ?instance.createdAt?.toIso8601String(),
};
