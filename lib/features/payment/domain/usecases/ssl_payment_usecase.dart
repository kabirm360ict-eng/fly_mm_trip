import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../enitites/ssl_payment_response_entity.dart';
import '../repositories/payment_repositories.dart';

@injectable
class SslPaymentUsecase {
  final PaymentRepositories paymentRepositories;
  SslPaymentUsecase({required this.paymentRepositories});

  Future<Either<Failure, SslPaymentResponseEntities>> call(String invoiceId) {
    return paymentRepositories.sslPayment(invoiceId);
  }
}

