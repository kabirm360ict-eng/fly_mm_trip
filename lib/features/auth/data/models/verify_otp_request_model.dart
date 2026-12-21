import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/verify_otp_request_entities.dart';

part 'verify_otp_request_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class VerifyOtpRequestModel {
  final dynamic email;
  final dynamic otp;
  final PayloadModel? payload;

  VerifyOtpRequestModel({this.email, this.otp, this.payload});

  factory VerifyOtpRequestModel.fromJson(Map<String, dynamic> json) =>
      _$VerifyOtpRequestModelFromJson(json);
  Map<String, dynamic> toJson() => _$VerifyOtpRequestModelToJson(this);

  factory VerifyOtpRequestModel.fromEntity(VerifyOtpRequestEntities entity) {
    return VerifyOtpRequestModel(
      email: entity.email,
      otp: entity.otp,
      payload: entity.payload != null
          ? PayloadModel.fromEntity(entity.payload!)
          : null,
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class PayloadModel {
  @JsonKey(name: 'first_name')
  final dynamic firstName;
  @JsonKey(name: 'last_name')
  final dynamic lastName;
  final dynamic gender;
  final dynamic email;
  @JsonKey(name: 'phone_number')
  final dynamic phoneNumber;
  final dynamic username;
  final dynamic password;

  PayloadModel({
    this.firstName,
    this.lastName,
    this.gender,
    this.email,
    this.phoneNumber,
    this.username,
    this.password,
  });

  factory PayloadModel.fromJson(Map<String, dynamic> json) =>
      _$PayloadModelFromJson(json);
  Map<String, dynamic> toJson() => _$PayloadModelToJson(this);

  factory PayloadModel.fromEntity(PayloadEntities entity) {
    return PayloadModel(
      firstName: entity.firstName,
      lastName: entity.lastName,
      gender: entity.gender,
      email: entity.email,
      phoneNumber: entity.phoneNumber,
      username: entity.username,
      password: entity.password,
    );
  }
}
