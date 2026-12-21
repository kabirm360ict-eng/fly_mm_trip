import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/change_password_request_entities.dart';

part 'change_password_request_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class ChangePasswordRequestModel {
  @JsonKey(name: 'old_password')
  final dynamic oldPassword;
  @JsonKey(name: 'new_password')
  final dynamic newPassword;

  ChangePasswordRequestModel({this.oldPassword, this.newPassword});

  factory ChangePasswordRequestModel.fromJson(Map<String, dynamic> json) =>
      _$ChangePasswordRequestModelFromJson(json);
  Map<String, dynamic> toJson() => _$ChangePasswordRequestModelToJson(this);

  factory ChangePasswordRequestModel.fromEntity(
    ChangePasswordRequestEntities entity,
  ) {
    return ChangePasswordRequestModel(
      oldPassword: entity.oldPassword,
      newPassword: entity.newPassword,
    );
  }
}
