import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/verify_otp_response_entities.dart';

part 'verify_otp_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class VerifyOtpResponseModel {
  final bool? success;
  final dynamic message;
  final VerifyOtpResponseDataModel? data;
  final dynamic token;

  VerifyOtpResponseModel({this.success, this.message, this.data, this.token});

  factory VerifyOtpResponseModel.fromJson(Map<String, dynamic> json) =>
      _$VerifyOtpResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$VerifyOtpResponseModelToJson(this);

  VerifyOtpResponseEntities toEntities() {
    return VerifyOtpResponseEntities(
      success: success,
      message: message,
      data: data?.toEntities(),
      token: token,
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class VerifyOtpResponseDataModel {
  final dynamic id;
  final dynamic username;
  @JsonKey(name: 'first_name')
  final dynamic firstName;
  @JsonKey(name: 'last_name')
  final dynamic lastName;
  final dynamic gender;
  final dynamic email;
  @JsonKey(name: 'phone_number')
  final dynamic phoneNumber;
  @JsonKey(name: 'is_verified')
  final bool? isVerified;
  final bool? status;
  @JsonKey(name: 'create_date')
  final DateTime? createDate;

  VerifyOtpResponseDataModel({
    this.id,
    this.username,
    this.firstName,
    this.lastName,
    this.gender,
    this.email,
    this.phoneNumber,
    this.isVerified,
    this.status,
    this.createDate,
  });

  factory VerifyOtpResponseDataModel.fromJson(Map<String, dynamic> json) =>
      _$VerifyOtpResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$VerifyOtpResponseDataModelToJson(this);

  VerifyOtpResponseDataEntities toEntities() {
    return VerifyOtpResponseDataEntities(
      id: id,
      username: username,
      firstName: firstName,
      lastName: lastName,
      gender: gender,
      email: email,
      phoneNumber: phoneNumber,
      isVerified: isVerified,
      status: status,
      createDate: createDate,
    );
  }
}
