// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manual_bank_transfer_list_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManualBankTransferListResponseModel
_$ManualBankTransferListResponseModelFromJson(Map<String, dynamic> json) =>
    ManualBankTransferListResponseModel(
      success: json['success'] as bool?,
      total: json['total'],
      data: (json['data'] as List<dynamic>?)
          ?.map(
            (e) =>
                ManualBankTransferItemModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );

Map<String, dynamic> _$ManualBankTransferListResponseModelToJson(
  ManualBankTransferListResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'total': ?instance.total,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

ManualBankTransferItemModel _$ManualBankTransferItemModelFromJson(
  Map<String, dynamic> json,
) => ManualBankTransferItemModel(
  id: json['id'],
  amount: json['amount'],
  bankName: json['bank_name'],
  transferDate: json['transfer_date'],
  invoiceCopy: json['invoice_copy'],
  status: json['status'],
  createdAt: json['created_at'],
  invoiceId: json['invoice_id'],
  refType: json['ref_type'],
  username: json['username'],
  firstName: json['first_name'],
  lastName: json['last_name'],
);

Map<String, dynamic> _$ManualBankTransferItemModelToJson(
  ManualBankTransferItemModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'amount': ?instance.amount,
  'bank_name': ?instance.bankName,
  'transfer_date': ?instance.transferDate,
  'invoice_copy': ?instance.invoiceCopy,
  'status': ?instance.status,
  'created_at': ?instance.createdAt,
  'invoice_id': ?instance.invoiceId,
  'ref_type': ?instance.refType,
  'username': ?instance.username,
  'first_name': ?instance.firstName,
  'last_name': ?instance.lastName,
};
