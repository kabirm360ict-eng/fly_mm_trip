import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/forgot_password_response_entities.dart';

part 'forgot_password_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class ForgotPasswordResponseModel {
  final bool? success;
  final dynamic message;
  final ForgotPasswordResponseDataModel? data;

  ForgotPasswordResponseModel({this.success, this.message, this.data});

  factory ForgotPasswordResponseModel.fromJson(Map<String, dynamic> json) =>
      _$ForgotPasswordResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$ForgotPasswordResponseModelToJson(this);

  ForgotPasswordResponseEntities toEntities() {
    return ForgotPasswordResponseEntities(
      success: success,
      message: message,
      data: data?.toEntities(),
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class ForgotPasswordResponseDataModel {
  final dynamic email;

  ForgotPasswordResponseDataModel({this.email});

  factory ForgotPasswordResponseDataModel.fromJson(Map<String, dynamic> json) =>
      _$ForgotPasswordResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() =>
      _$ForgotPasswordResponseDataModelToJson(this);

  ForgotPasswordResponseDataEntities toEntities() {
    return ForgotPasswordResponseDataEntities(email: email);
  }
}
