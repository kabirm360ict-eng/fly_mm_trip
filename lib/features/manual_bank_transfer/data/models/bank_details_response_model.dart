import '../../domain/entities/bank_details_response_entities.dart';

class BankDetailsResponseModel {
  final bool? success;
  final String? message;
  final List<BankDetailItemModel>? data;
  final String? total;

  const BankDetailsResponseModel({
    this.success,
    this.message,
    this.data,
    this.total,
  });

  factory BankDetailsResponseModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return BankDetailsResponseModel(
      success: json['success'] as bool?,
      message: json['message']?.toString(),
      data: rawData is List
          ? rawData.whereType<Map<String, dynamic>>().map(BankDetailItemModel.fromJson).toList()
          : null,
      total: json['total']?.toString(),
    );
  }

  BankDetailsResponseEntities toEntities() {
    return BankDetailsResponseEntities(
      success: success,
      message: message,
      data: data?.map((e) => e.toEntity()).toList(),
      total: total,
    );
  }
}

class BankDetailItemModel {
  final String? id;
  final String? bankName;
  final String? bankLogo;
  final String? accountNumber;
  final String? accountHolder;
  final String? branch;
  final String? routingNumber;
  final bool? status;

  const BankDetailItemModel({
    this.id,
    this.bankName,
    this.bankLogo,
    this.accountNumber,
    this.accountHolder,
    this.branch,
    this.routingNumber,
    this.status,
  });

  factory BankDetailItemModel.fromJson(Map<String, dynamic> json) {
    return BankDetailItemModel(
      id: json['id']?.toString(),
      bankName: json['bank_name']?.toString(),
      bankLogo: json['bank_logo']?.toString(),
      accountNumber: json['account_number']?.toString(),
      accountHolder: json['account_holder']?.toString(),
      branch: json['branch']?.toString(),
      routingNumber: json['routing_number']?.toString(),
      status: json['status'] is bool ? json['status'] as bool : null,
    );
  }

  BankDetailItemEntity toEntity() {
    return BankDetailItemEntity(
      id: id,
      bankName: bankName,
      bankLogo: bankLogo,
      accountNumber: accountNumber,
      accountHolder: accountHolder,
      branch: branch,
      routingNumber: routingNumber,
      status: status,
    );
  }
}
