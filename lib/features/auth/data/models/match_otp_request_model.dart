import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/match_otp_request_entities.dart';

part 'match_otp_request_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class MatchOtpRequestModel {
  final dynamic type; // reset_user
  final dynamic email;
  final dynamic otp;

  MatchOtpRequestModel({this.type, this.email, this.otp});

  factory MatchOtpRequestModel.fromJson(Map<String, dynamic> json) =>
      _$MatchOtpRequestModelFromJson(json);
  Map<String, dynamic> toJson() => _$MatchOtpRequestModelToJson(this);

  factory MatchOtpRequestModel.fromEntity(MatchOtpRequestEntities entity) {
    return MatchOtpRequestModel(
      type: entity.type,
      email: entity.email,
      otp: entity.otp,
    );
  }
}
