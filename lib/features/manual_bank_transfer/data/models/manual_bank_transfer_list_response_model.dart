import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/manual_bank_transfer_list_response_entities.dart';

part 'manual_bank_transfer_list_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class ManualBankTransferListResponseModel {
  final bool? success;
  final dynamic total;
  final List<ManualBankTransferItemModel>? data;

  const ManualBankTransferListResponseModel({this.success, this.total, this.data});

  factory ManualBankTransferListResponseModel.fromJson(Map<String, dynamic> json) => _$ManualBankTransferListResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$ManualBankTransferListResponseModelToJson(this);

  ManualBankTransferListResponseEntities toEntities() {
    return ManualBankTransferListResponseEntities(success: success, total: total, data: data?.map((e) => e.toEntities()).toList());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class ManualBankTransferItemModel {
  final dynamic id;
  final dynamic amount;
  @JsonKey(name: 'bank_name')
  final dynamic bankName;
  @JsonKey(name: 'transfer_date')
  final dynamic transferDate;
  @JsonKey(name: 'invoice_copy')
  final dynamic invoiceCopy;
  final dynamic status;
  @JsonKey(name: 'created_at')
  final dynamic createdAt;
  @JsonKey(name: 'invoice_id')
  final dynamic invoiceId;
  @JsonKey(name: 'ref_type')
  final dynamic refType;
  final dynamic username;
  @JsonKey(name: 'first_name')
  final dynamic firstName;
  @JsonKey(name: 'last_name')
  final dynamic lastName;

  const ManualBankTransferItemModel({
    this.id,
    this.amount,
    this.bankName,
    this.transferDate,
    this.invoiceCopy,
    this.status,
    this.createdAt,
    this.invoiceId,
    this.refType,
    this.username,
    this.firstName,
    this.lastName,
  });

  factory ManualBankTransferItemModel.fromJson(Map<String, dynamic> json) => _$ManualBankTransferItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$ManualBankTransferItemModelToJson(this);

  ManualBankTransferItemEntities toEntities() {
    return ManualBankTransferItemEntities(
      id: id,
      amount: amount,
      bankName: bankName,
      transferDate: transferDate,
      invoiceCopy: invoiceCopy,
      status: status,
      createdAt: createdAt,
      invoiceId: invoiceId,
      refType: refType,
      username: username,
      firstName: firstName,
      lastName: lastName,
    );
  }
}
