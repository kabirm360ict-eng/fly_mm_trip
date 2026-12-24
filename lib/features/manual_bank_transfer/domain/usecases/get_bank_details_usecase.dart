import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/bank_details_response_entities.dart';
import '../repositories/manual_bank_transfer_repository.dart';

@lazySingleton
class GetBankDetailsUsecase {
  final ManualBankTransferRepository _repository;

  GetBankDetailsUsecase(this._repository);

  Future<Either<Failure, BankDetailsResponseEntities>> call() {
    return _repository.getBankDetails();
  }
}
