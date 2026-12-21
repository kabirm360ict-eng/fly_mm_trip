// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_review_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerReviewResponseModel _$CustomerReviewResponseModelFromJson(
  Map<String, dynamic> json,
) => CustomerReviewResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
);

Map<String, dynamic> _$CustomerReviewResponseModelToJson(
  CustomerReviewResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
};
