import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/update_profile_response_entities.dart';
part 'update_profile_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class UpdateProfileResponseModel {
  final bool? success;
  final dynamic message;
  final UpdateProfileResponseDataModel? data;

  const UpdateProfileResponseModel({this.success, this.message, this.data});

  factory UpdateProfileResponseModel.fromJson(Map<String, dynamic> json) => _$UpdateProfileResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$UpdateProfileResponseModelToJson(this);

  UpdateProfileResponseEntities toEntities() {
    return UpdateProfileResponseEntities(success: success, message: message, data: data?.toEntities());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class UpdateProfileResponseDataModel {
  final dynamic username;
  @JsonKey(name: "first_name")
  final dynamic firstName;
  @JsonKey(name: "last_name")
  final dynamic lastName;
  final dynamic gender;
  final dynamic photo;

  const UpdateProfileResponseDataModel({this.username, this.firstName, this.lastName, this.gender, this.photo});

  factory UpdateProfileResponseDataModel.fromJson(Map<String, dynamic> json) => _$UpdateProfileResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$UpdateProfileResponseDataModelToJson(this);

  UpdateProfileResponseDataEntities toEntities() {
    return UpdateProfileResponseDataEntities(username: username, firstName: firstName, lastName: lastName, gender: gender, photo: photo);
  }
}
