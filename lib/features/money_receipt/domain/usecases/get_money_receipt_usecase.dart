import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/money_receipt_response_entities.dart';
import '../repositories/money_receipt_repositories.dart';

@lazySingleton
class GetMoneyReceiptUseCase {
  final MoneyReceiptRepositories repository;

  GetMoneyReceiptUseCase(this.repository);

  Future<Either<Failure, MoneyReceiptResponseEntities>> call() async {
    return await repository.getMoneyReceipt();
  }
}
