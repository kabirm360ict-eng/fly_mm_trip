import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/sigin_in_response_entities.dart';
part 'sigin_in_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class SiginInResponseModel {
  final bool? success;
  final dynamic message;
  final SiginInResponseDataModel? data;
  final dynamic token;
  @JsonKey(name: 'access_token')
  final dynamic accessToken;
  @JsonKey(name: 'refresh_token')
  final dynamic refreshToken;
  @JsonKey(name: 'expires_in')
  final int? expiresIn;

  const SiginInResponseModel({
    this.success,
    this.message,
    this.data,
    this.token,
    this.accessToken,
    this.refreshToken,
    this.expiresIn,
  });
  factory SiginInResponseModel.fromJson(Map<String, dynamic> json) =>
      _$SiginInResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$SiginInResponseModelToJson(this);

  SignInResponseEntities toEntities() {
    return SignInResponseEntities(
      success: success,
      message: message,
      data: data?.toEntities(),
      token: token,
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresIn: expiresIn,
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class SiginInResponseDataModel {
  final dynamic username;
  @JsonKey(name: 'first_name')
  final dynamic firstName;
  @JsonKey(name: 'last_name')
  final dynamic lastName;
  final dynamic gender;
  final dynamic email;
  @JsonKey(name: 'phone_number')
  final dynamic phoneNumber;
  final dynamic photo;
  @JsonKey(name: 'is_verified')
  final bool? isVerified;
  final bool? status;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  final dynamic id;
  final dynamic password;

  const SiginInResponseDataModel({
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
    this.password,
  });

  factory SiginInResponseDataModel.fromJson(Map<String, dynamic> json) =>
      _$SiginInResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$SiginInResponseDataModelToJson(this);

  SignInResponseDataEntities toEntities() {
    return SignInResponseDataEntities(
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
      password: password,
    );
  }
}
