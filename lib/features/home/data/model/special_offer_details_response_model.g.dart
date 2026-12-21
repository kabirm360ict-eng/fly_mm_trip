// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'special_offer_details_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SpecialOfferDetailsResponseModel _$SpecialOfferDetailsResponseModelFromJson(
  Map<String, dynamic> json,
) => SpecialOfferDetailsResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: json['data'] == null
      ? null
      : SpecialOfferDetailsResponseDataModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$SpecialOfferDetailsResponseModelToJson(
  SpecialOfferDetailsResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.toJson(),
};

SpecialOfferDetailsResponseDataModel
_$SpecialOfferDetailsResponseDataModelFromJson(Map<String, dynamic> json) =>
    SpecialOfferDetailsResponseDataModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      photo: json['photo'],
      type: json['type'],
      status: json['status'],
      createdById: json['created_by_id'],
      video: json['video'],
      panel: json['panel'],
      createdByName: json['created_by_name'],
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$SpecialOfferDetailsResponseDataModelToJson(
  SpecialOfferDetailsResponseDataModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'description': instance.description,
  'photo': instance.photo,
  'type': instance.type,
  'status': instance.status,
  'created_by_id': instance.createdById,
  'video': instance.video,
  'panel': instance.panel,
  'created_by_name': instance.createdByName,
  'created_at': instance.createdAt?.toIso8601String(),
};
