import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/customer_review_response_entities.dart';
part 'customer_review_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class CustomerReviewResponseModel {
  final bool? success;
  final dynamic message;

  CustomerReviewResponseModel({this.success, this.message});

  factory CustomerReviewResponseModel.fromJson(Map<String, dynamic> json) => _$CustomerReviewResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerReviewResponseModelToJson(this);

  CustomerReviewResponseEntities toEntities() {
    return CustomerReviewResponseEntities(success: success, message: message);
  }
}
