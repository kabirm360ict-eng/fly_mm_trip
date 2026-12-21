import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/enitites/ssl_payment_response_entity.dart';
import '../../domain/repositories/payment_repositories.dart';
import '../data_source/payment_remote_datasource.dart';

@LazySingleton(as: PaymentRepositories)
class PaymentRepositoriesImpl implements PaymentRepositories {
  final PaymentRemoteDataSource _paymentRemoteDataSource;

  PaymentRepositoriesImpl(this._paymentRemoteDataSource);

  @override
  Future<Either<Failure, SslPaymentResponseEntities>> sslPayment(String invoiceId) async {
    try {
      final response = await _paymentRemoteDataSource.sslPayment(invoiceId);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }
}
