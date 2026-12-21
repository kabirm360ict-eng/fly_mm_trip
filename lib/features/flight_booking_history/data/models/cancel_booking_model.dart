import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/cancel_booking_entities.dart';
part 'cancel_booking_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class CancelBookingModel {
  final bool? success;
  final dynamic message;

  const CancelBookingModel({this.success, this.message});

  factory CancelBookingModel.fromJson(Map<String, dynamic> json) => _$CancelBookingModelFromJson(json);

  Map<String, dynamic> toJson() => _$CancelBookingModelToJson(this);

  CancelBookingEntities toEntity() => CancelBookingEntities(success: success, message: message);
}
