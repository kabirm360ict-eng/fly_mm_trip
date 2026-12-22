import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/forgot_password_request_entities.dart';

part 'forgot_password_request_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class ForgotPasswordRequestModel {
  final dynamic type; // reset_user
  final dynamic email;
  final String? captchaToken;

  ForgotPasswordRequestModel({this.type, this.email, this.captchaToken});

  factory ForgotPasswordRequestModel.fromJson(Map<String, dynamic> json) =>
      _$ForgotPasswordRequestModelFromJson(json);
  Map<String, dynamic> toJson() => _$ForgotPasswordRequestModelToJson(this);

  factory ForgotPasswordRequestModel.fromEntity(
    ForgotPasswordRequestEntities entity,
  ) {
    return ForgotPasswordRequestModel(
      type: entity.type,
      email: entity.email,
      captchaToken: entity.captchaToken,
    );
  }
}
