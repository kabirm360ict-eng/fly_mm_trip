import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/sign_up_response_entities.dart';
part 'sign_up_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class SignUpResponseModel {
  final bool? success;
  final dynamic message;
  final SignUpResponseDataModel? data;

  SignUpResponseModel({this.success, this.message, this.data});
  factory SignUpResponseModel.fromJson(Map<String, dynamic> json) =>
      _$SignUpResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$SignUpResponseModelToJson(this);

  SignUpResponseEntities toEntities() {
    return SignUpResponseEntities(
      success: success,
      message: message,
      data: data?.toEntities(),
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class SignUpResponseDataModel {
  final dynamic email;
  final PayloadModel? payload;

  SignUpResponseDataModel({this.email, this.payload});

  factory SignUpResponseDataModel.fromJson(Map<String, dynamic> json) =>
      _$SignUpResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$SignUpResponseDataModelToJson(this);

  SignUpResponseDataEntities toEntities() {
    return SignUpResponseDataEntities(
      email: email,
      payload: payload?.toEntities(),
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

  PayloadEntities toEntities() {
    return PayloadEntities(
      firstName: firstName,
      lastName: lastName,
      gender: gender,
      email: email,
      phoneNumber: phoneNumber,
      username: username,
      password: password,
    );
  }
}
