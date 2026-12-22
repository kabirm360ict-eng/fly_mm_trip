import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/sign_in_request_entities.dart';
part 'sign_in_request_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class SignInRequestModel {
  final dynamic email;
  final dynamic password;
  final String? captchaToken;

  const SignInRequestModel({this.email, this.password, this.captchaToken});
  factory SignInRequestModel.fromJson(Map<String, dynamic> json) =>
      _$SignInRequestModelFromJson(json);
  Map<String, dynamic> toJson() => _$SignInRequestModelToJson(this);

  factory SignInRequestModel.fromEntity(SignInRequestEntities entities) {
    return SignInRequestModel(
      email: entities.email,
      password: entities.password,
      captchaToken: entities.captchaToken,
    );
  }
}
