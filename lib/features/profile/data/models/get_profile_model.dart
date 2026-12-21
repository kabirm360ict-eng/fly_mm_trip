import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/get_profile_entitites.dart';
part 'get_profile_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GetProfileResponseModel {
  final bool? success;
  final dynamic message;
  final GetProfileResponseDataModel? data;

  const GetProfileResponseModel({this.success, this.message, this.data});

  factory GetProfileResponseModel.fromJson(Map<String, dynamic> json) => _$GetProfileResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$GetProfileResponseModelToJson(this);

  GetProfileResponseEntities toEntities() {
    return GetProfileResponseEntities(success: success, message: message, data: data?.toEntities());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GetProfileResponseDataModel {
  final dynamic username;
  @JsonKey(name: "first_name")
  final dynamic firstName;
  @JsonKey(name: "last_name")
  final dynamic lastName;
  final dynamic gender;
  final dynamic email;
  @JsonKey(name: "phone_number")
  final dynamic phoneNumber;
  final dynamic photo;
  @JsonKey(name: "is_verified")
  final bool? isVerified;
  final bool? status;
  @JsonKey(name: "created_at")
  final DateTime? createdAt;
  final dynamic id;

  const GetProfileResponseDataModel({
    this.username,
    this.firstName,
    this.lastName,
    this.gender,
    this.email,
    this.phoneNumber,
    this.photo,
    this.isVerified,
    this.status,
    this.createdAt,
    this.id,
  });

  factory GetProfileResponseDataModel.fromJson(Map<String, dynamic> json) => _$GetProfileResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$GetProfileResponseDataModelToJson(this);

  GetProfileResponseDataEntities toEntities() {
    return GetProfileResponseDataEntities(
      username: username,
      firstName: firstName,
      lastName: lastName,
      gender: gender,
      email: email,
      phoneNumber: phoneNumber,
      photo: photo,
      isVerified: isVerified,
      status: status,
      createdAt: createdAt,
      id: id,
    );
  }
}
