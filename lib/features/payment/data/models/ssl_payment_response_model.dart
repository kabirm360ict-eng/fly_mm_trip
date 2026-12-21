import 'package:json_annotation/json_annotation.dart';

import '../../domain/enitites/ssl_payment_response_entity.dart';
part 'ssl_payment_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class SslPaymentResponseModel {
  final bool? success;
  @JsonKey(name: 'redirect_url')
  final dynamic redirectUrl;

  const SslPaymentResponseModel({this.success, this.redirectUrl});

  factory SslPaymentResponseModel.fromJson(Map<String, dynamic> json) => _$SslPaymentResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$SslPaymentResponseModelToJson(this);

  SslPaymentResponseEntities toEntities() {
    return SslPaymentResponseEntities(success: success, redirectUrl: redirectUrl);
  }
}
