import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/change_password_response_entities.dart';

part 'change_password_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class ChangePasswordResponseModel {
  final bool? success;
  final dynamic message;

  const ChangePasswordResponseModel({this.success, this.message});

  factory ChangePasswordResponseModel.fromJson(Map<String, dynamic> json) => _$ChangePasswordResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$ChangePasswordResponseModelToJson(this);

  ChangePasswordResponseEntities toEntities() {
    return ChangePasswordResponseEntities(success: success, message: message);
  }
}
