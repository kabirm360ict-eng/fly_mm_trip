// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offer_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OfferResponseModel _$OfferResponseModelFromJson(Map<String, dynamic> json) =>
    OfferResponseModel(
      success: json['success'] as bool?,
      total: json['total'],
      data: (json['data'] as List<dynamic>?)
          ?.map(
            (e) => OfferResponseDataModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );

Map<String, dynamic> _$OfferResponseModelToJson(OfferResponseModel instance) =>
    <String, dynamic>{
      'success': ?instance.success,
      'total': ?instance.total,
      'data': ?instance.data?.map((e) => e.toJson()).toList(),
    };

OfferResponseDataModel _$OfferResponseDataModelFromJson(
  Map<String, dynamic> json,
) => OfferResponseDataModel(
  id: json['id'],
  title: json['title'],
  description: json['description'],
  banner: json['banner'],
  startDate: json['start_date'] == null
      ? null
      : DateTime.parse(json['start_date'] as String),
  endDate: json['end_date'] == null
      ? null
      : DateTime.parse(json['end_date'] as String),
  status: json['status'],
  slug: json['slug'],
  promoCodeId: json['promo_code_id'],
  code: json['code'],
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$OfferResponseDataModelToJson(
  OfferResponseDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'title': ?instance.title,
  'description': ?instance.description,
  'banner': ?instance.banner,
  'start_date': ?instance.startDate?.toIso8601String(),
  'end_date': ?instance.endDate?.toIso8601String(),
  'status': ?instance.status,
  'slug': ?instance.slug,
  'promo_code_id': ?instance.promoCodeId,
  'code': ?instance.code,
  'created_at': ?instance.createdAt?.toIso8601String(),
};
