import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/bank_details_response_entities.dart';
import '../../domain/entities/manual_bank_transfer_list_response_entities.dart';
import '../../domain/entities/manual_bank_transfer_response_entities.dart';
import '../../domain/repositories/manual_bank_transfer_repository.dart';
import '../data_sources/manual_bank_transfer_remote_datasource.dart';

@LazySingleton(as: ManualBankTransferRepository)
class ManualBankTransferRepositoryImpl implements ManualBankTransferRepository {
  final ManualBankTransferRemoteDataSource _remoteDataSource;

  ManualBankTransferRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, ManualBankTransferResponseEntities>> submitManualBankTransfer({
    required String invoiceId,
    required String amount,
    required String bankName,
    String? accountNumber,
    String? accountName,
    String? transferDate,
    required String receiptFilePath,
  }) async {
    try {
      final response = await _remoteDataSource.submitManualBankTransfer(
        invoiceId: invoiceId,
        amount: amount,
        bankName: bankName,
        accountNumber: accountNumber,
        accountName: accountName,
        transferDate: transferDate,
        receiptFilePath: receiptFilePath,
      );
      return Right(response.toEntities());
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, ManualBankTransferListResponseEntities>> getManualBankTransferList() async {
    try {
      final response = await _remoteDataSource.getManualBankTransferList();
      return Right(response.toEntities());
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, BankDetailsResponseEntities>> getBankDetails() async {
    try {
      final response = await _remoteDataSource.getBankDetails();
      return Right(response.toEntities());
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }
}
