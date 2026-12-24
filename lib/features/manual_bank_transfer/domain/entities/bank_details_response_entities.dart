import 'package:equatable/equatable.dart';

class BankDetailsResponseEntities extends Equatable {
  final bool? success;
  final String? message;
  final List<BankDetailItemEntity>? data;
  final String? total;

  const BankDetailsResponseEntities({
    this.success,
    this.message,
    this.data,
    this.total,
  });

  @override
  List<Object?> get props => [success, message, data, total];
}

class BankDetailItemEntity extends Equatable {
  final String? id;
  final String? bankName;
  final String? bankLogo;
  final String? accountNumber;
  final String? accountHolder;
  final String? branch;
  final String? routingNumber;
  final bool? status;

  const BankDetailItemEntity({
    this.id,
    this.bankName,
    this.bankLogo,
    this.accountNumber,
    this.accountHolder,
    this.branch,
    this.routingNumber,
    this.status,
  });

  @override
  List<Object?> get props => [
        id,
        bankName,
        bankLogo,
        accountNumber,
        accountHolder,
        branch,
        routingNumber,
        status,
      ];
}
