import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/manual_bank_transfer_response_entities.dart';
import '../repositories/manual_bank_transfer_repository.dart';

@injectable
class SubmitManualBankTransferUsecase {
  final ManualBankTransferRepository repository;

  SubmitManualBankTransferUsecase({required this.repository});

  Future<Either<Failure, ManualBankTransferResponseEntities>> call({
    required String invoiceId,
    required String amount,
    required String bankName,
    String? accountNumber,
    String? accountName,
    String? transferDate,
    required String receiptFilePath,
  }) {
    return repository.submitManualBankTransfer(
      invoiceId: invoiceId,
      amount: amount,
      bankName: bankName,
      accountNumber: accountNumber,
      accountName: accountName,
      transferDate: transferDate,
      receiptFilePath: receiptFilePath,
    );
  }
}
