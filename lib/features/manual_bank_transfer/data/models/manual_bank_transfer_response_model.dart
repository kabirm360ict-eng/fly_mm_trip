import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/manual_bank_transfer_response_entities.dart';

part 'manual_bank_transfer_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class ManualBankTransferResponseModel {
  final bool? success;
  final dynamic message;
  final dynamic data;

  const ManualBankTransferResponseModel({
    this.success,
    this.message,
    this.data,
  });

  factory ManualBankTransferResponseModel.fromJson(Map<String, dynamic> json) =>
      _$ManualBankTransferResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$ManualBankTransferResponseModelToJson(this);

  ManualBankTransferResponseEntities toEntities() {
    return ManualBankTransferResponseEntities(
      success: success,
      message: message?.toString(),
      data: data,
    );
  }
}
