import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/manual_bank_transfer_list_response_entities.dart';
import '../repositories/manual_bank_transfer_repository.dart';

@lazySingleton
class GetManualBankTransferListUsecase {
  final ManualBankTransferRepository repository;

  GetManualBankTransferListUsecase({required this.repository});

  Future<Either<Failure, ManualBankTransferListResponseEntities>> call() async {
    return await repository.getManualBankTransferList();
  }
}
