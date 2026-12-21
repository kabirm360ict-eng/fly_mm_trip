// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_review_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetReviewResponseModel _$GetReviewResponseModelFromJson(
  Map<String, dynamic> json,
) => GetReviewResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  total: json['total'],
  stats: json['stats'] == null
      ? null
      : GetReviewStatsModel.fromJson(json['stats'] as Map<String, dynamic>),
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) => GetReviewResponseDataModel.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$GetReviewResponseModelToJson(
  GetReviewResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'total': ?instance.total,
  'stats': ?instance.stats?.toJson(),
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

GetReviewStatsModel _$GetReviewStatsModelFromJson(Map<String, dynamic> json) =>
    GetReviewStatsModel(
      totalReviews: json['total_reviews'],
      averageRating: json['average_rating'],
    );

Map<String, dynamic> _$GetReviewStatsModelToJson(
  GetReviewStatsModel instance,
) => <String, dynamic>{
  'total_reviews': ?instance.totalReviews,
  'average_rating': ?instance.averageRating,
};

GetReviewResponseDataModel _$GetReviewResponseDataModelFromJson(
  Map<String, dynamic> json,
) => GetReviewResponseDataModel(
  id: json['id'],
  rating: json['rating'],
  body: json['body'],
  reviewerName: json['reviewer_name'],
  email: json['email'],
  profilePicture: json['profile_picture'],
  city: json['city'],
  serviceType: json['service_type'],
  source: json['source'],
  status: json['status'],
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$GetReviewResponseDataModelToJson(
  GetReviewResponseDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'rating': ?instance.rating,
  'body': ?instance.body,
  'reviewer_name': ?instance.reviewerName,
  'email': ?instance.email,
  'profile_picture': ?instance.profilePicture,
  'city': ?instance.city,
  'service_type': ?instance.serviceType,
  'source': ?instance.source,
  'status': ?instance.status,
  'created_at': ?instance.createdAt?.toIso8601String(),
};
