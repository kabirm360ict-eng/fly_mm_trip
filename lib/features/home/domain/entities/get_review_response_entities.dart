import 'package:equatable/equatable.dart';

class GetReviewResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final dynamic total;
  final GetReviewStatsEntities? stats;
  final List<GetReviewResponseDataEntities>? data;

  const GetReviewResponseEntities({
    this.success,
    this.message,
    this.total,
    this.stats,
    this.data,
  });

  @override
  List<Object?> get props => [success, message, total, stats, data];
}

class GetReviewStatsEntities extends Equatable {
  final dynamic totalReviews;
  final dynamic averageRating;

  const GetReviewStatsEntities({this.totalReviews, this.averageRating});

  @override
  List<Object?> get props => [totalReviews, averageRating];
}

class GetReviewResponseDataEntities extends Equatable {
  final dynamic id;
  final dynamic rating;
  final dynamic body;
  final dynamic reviewerName;
  final dynamic email;
  final dynamic profilePicture;
  final dynamic city;
  final dynamic serviceType;
  final dynamic source;
  final dynamic status;
  final DateTime? createdAt;

  const GetReviewResponseDataEntities({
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

  @override
  List<Object?> get props => [
        id,
        rating,
        body,
        reviewerName,
        email,
        profilePicture,
        city,
        serviceType,
        source,
        status,
        createdAt,
      ];
}
