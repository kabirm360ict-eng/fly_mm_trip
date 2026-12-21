import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/match_otp_response_entities.dart';

part 'match_otp_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class MatchOtpResponseModel {
  final bool? success;
  final dynamic message;
  final dynamic token;

  MatchOtpResponseModel({this.success, this.message, this.token});

  factory MatchOtpResponseModel.fromJson(Map<String, dynamic> json) =>
      _$MatchOtpResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$MatchOtpResponseModelToJson(this);

  MatchOtpResponseEntities toEntities() {
    return MatchOtpResponseEntities(
      success: success,
      message: message,
      token: token,
    );
  }
}
