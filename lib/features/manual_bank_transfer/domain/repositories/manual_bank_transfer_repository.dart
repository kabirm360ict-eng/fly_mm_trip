import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/bank_details_response_entities.dart';
import '../entities/manual_bank_transfer_list_response_entities.dart';
import '../entities/manual_bank_transfer_response_entities.dart';

abstract class ManualBankTransferRepository {
  Future<Either<Failure, ManualBankTransferResponseEntities>> submitManualBankTransfer({
    required String invoiceId,
    required String amount,
    required String bankName,
    String? accountNumber,
    String? accountName,
    String? transferDate,
    required String receiptFilePath,
  });

  Future<Either<Failure, ManualBankTransferListResponseEntities>> getManualBankTransferList();

  Future<Either<Failure, BankDetailsResponseEntities>> getBankDetails();
}
