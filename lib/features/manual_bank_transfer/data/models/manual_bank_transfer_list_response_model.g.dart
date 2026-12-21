// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manual_bank_transfer_list_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManualBankTransferListResponseModel _$ManualBankTransferListResponseModelFromJson(Map<String, dynamic> json) => ManualBankTransferListResponseModel(
  success: json['success'] as bool?,
  total: json['total'],
  data: (json['data'] as List<dynamic>?)?.map((e) => ManualBankTransferItemModel.fromJson(e as Map<String, dynamic>)).toList(),
);

Map<String, dynamic> _$ManualBankTransferListResponseModelToJson(ManualBankTransferListResponseModel instance) => <String, dynamic>{
  if (instance.success != null) 'success': instance.success,
  if (instance.total != null) 'total': instance.total,
  if (instance.data?.map((e) => e.toJson()).toList() != null) 'data': instance.data?.map((e) => e.toJson()).toList(),
};

ManualBankTransferItemModel _$ManualBankTransferItemModelFromJson(Map<String, dynamic> json) => ManualBankTransferItemModel(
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

Map<String, dynamic> _$ManualBankTransferItemModelToJson(ManualBankTransferItemModel instance) => <String, dynamic>{
  if (instance.id != null) 'id': instance.id,
  if (instance.amount != null) 'amount': instance.amount,
  if (instance.bankName != null) 'bank_name': instance.bankName,
  if (instance.transferDate != null) 'transfer_date': instance.transferDate,
  if (instance.invoiceCopy != null) 'invoice_copy': instance.invoiceCopy,
  if (instance.status != null) 'status': instance.status,
  if (instance.createdAt != null) 'created_at': instance.createdAt,
  if (instance.invoiceId != null) 'invoice_id': instance.invoiceId,
  if (instance.refType != null) 'ref_type': instance.refType,
  if (instance.username != null) 'username': instance.username,
  if (instance.firstName != null) 'first_name': instance.firstName,
  if (instance.lastName != null) 'last_name': instance.lastName,
};
