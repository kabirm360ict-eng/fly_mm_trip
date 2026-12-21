import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/change_password_request_entities.dart';

part 'change_password_request_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class ChangePasswordRequestModel {
  final dynamic email;
  final dynamic password;
  final dynamic token;

  ChangePasswordRequestModel({this.email, this.password, this.token});

  factory ChangePasswordRequestModel.fromJson(Map<String, dynamic> json) =>
      _$ChangePasswordRequestModelFromJson(json);
  Map<String, dynamic> toJson() => _$ChangePasswordRequestModelToJson(this);

  factory ChangePasswordRequestModel.fromEntity(
    ChangePasswordRequestEntities entity,
  ) {
    return ChangePasswordRequestModel(
      email: entity.email,
      password: entity.password,
      token: entity.token,
    );
  }
}
