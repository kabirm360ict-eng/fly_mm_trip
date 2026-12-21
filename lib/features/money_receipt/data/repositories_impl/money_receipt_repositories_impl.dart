import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/money_receipt_response_entities.dart';
import '../../domain/repositories/money_receipt_repositories.dart';
import '../data_source/money_receipt_remote_datasource.dart';

@LazySingleton(as: MoneyReceiptRepositories)
class MoneyReceiptRepositoriesImpl implements MoneyReceiptRepositories {
  final MoneyReceiptRemoteDataSource _moneyReceiptRemoteDataSource;

  MoneyReceiptRepositoriesImpl(this._moneyReceiptRemoteDataSource);

  @override
  Future<Either<Failure, MoneyReceiptResponseEntities>> getMoneyReceipt() async {
    try {
      final response = await _moneyReceiptRemoteDataSource.getMoneyReceipt();
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }
}
