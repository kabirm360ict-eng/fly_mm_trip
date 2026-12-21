import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/get_review_response_entities.dart';
part 'get_review_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GetReviewResponseModel {
  final bool? success;
  final dynamic message;
  final dynamic total;
  final GetReviewStatsModel? stats;
  final List<GetReviewResponseDataModel>? data;

  const GetReviewResponseModel({
    this.success,
    this.message,
    this.total,
    this.stats,
    this.data,
  });

  factory GetReviewResponseModel.fromJson(Map<String, dynamic> json) => _$GetReviewResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$GetReviewResponseModelToJson(this);

  GetReviewResponseEntities toEntities() {
    return GetReviewResponseEntities(
      success: success,
      message: message,
      total: total,
      stats: stats?.toEntities(),
      data: data?.map((e) => e.toEntities()).toList(),
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GetReviewStatsModel {
  @JsonKey(name: "total_reviews")
  final dynamic totalReviews;
  @JsonKey(name: "average_rating")
  final dynamic averageRating;

  const GetReviewStatsModel({this.totalReviews, this.averageRating});

  factory GetReviewStatsModel.fromJson(Map<String, dynamic> json) => _$GetReviewStatsModelFromJson(json);
  Map<String, dynamic> toJson() => _$GetReviewStatsModelToJson(this);

  GetReviewStatsEntities toEntities() {
    return GetReviewStatsEntities(
      totalReviews: totalReviews,
      averageRating: averageRating,
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GetReviewResponseDataModel {
  final dynamic id;
  final dynamic rating;
  final dynamic body;
  @JsonKey(name: "reviewer_name")
  final dynamic reviewerName;
  final dynamic email;
  @JsonKey(name: "profile_picture")
  final dynamic profilePicture;
  final dynamic city;
  @JsonKey(name: "service_type")
  final dynamic serviceType;
  final dynamic source;
  final dynamic status;
  @JsonKey(name: "created_at")
  final DateTime? createdAt;

  const GetReviewResponseDataModel({
    this.id,
    this.rating,
    this.body,
    this.reviewerName,
    this.email,
    this.profilePicture,
    this.city,
    this.serviceType,
    this.source,
    this.status,
    this.createdAt,
  });

  factory GetReviewResponseDataModel.fromJson(Map<String, dynamic> json) => _$GetReviewResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$GetReviewResponseDataModelToJson(this);

  GetReviewResponseDataEntities toEntities() {
    return GetReviewResponseDataEntities(
      id: id,
      rating: rating,
      body: body,
      reviewerName: reviewerName,
      email: email,
      profilePicture: profilePicture,
      city: city,
      serviceType: serviceType,
      source: source,
      status: status,
      createdAt: createdAt,
    );
  }
}
