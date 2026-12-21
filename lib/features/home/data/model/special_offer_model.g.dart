// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'special_offer_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SpecialOfferModel _$SpecialOfferModelFromJson(Map<String, dynamic> json) =>
    SpecialOfferModel(
      success: json['success'] as bool?,
      message: json['message'],
      data: (json['data'] as List<dynamic>?)
          ?.map(
            (e) => SpecialOfferDataModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      total: json['total'],
    );

Map<String, dynamic> _$SpecialOfferModelToJson(SpecialOfferModel instance) =>
    <String, dynamic>{
      'success': ?instance.success,
      'message': ?instance.message,
      'data': ?instance.data?.map((e) => e.toJson()).toList(),
      'total': ?instance.total,
    };

SpecialOfferDataModel _$SpecialOfferDataModelFromJson(
  Map<String, dynamic> json,
) => SpecialOfferDataModel(
  id: json['id'],
  title: json['title'],
  description: json['description'],
  photo: json['photo'],
  type: json['type'],
  status: json['status'],
  video: json['video'],
  createdById: json['created_by_id'],
  createdByName: json['created_by_name'],
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  panel: json['panel'],
);

Map<String, dynamic> _$SpecialOfferDataModelToJson(
  SpecialOfferDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'title': ?instance.title,
  'description': ?instance.description,
  'photo': ?instance.photo,
  'type': ?instance.type,
  'status': ?instance.status,
  'video': ?instance.video,
  'created_by_id': ?instance.createdById,
  'created_by_name': ?instance.createdByName,
  'created_at': ?instance.createdAt?.toIso8601String(),
  'panel': ?instance.panel,
};
