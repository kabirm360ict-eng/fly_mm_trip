import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/money_receipt_response_entities.dart';

abstract class MoneyReceiptRepositories {
  Future<Either<Failure, MoneyReceiptResponseEntities>> getMoneyReceipt();
}
