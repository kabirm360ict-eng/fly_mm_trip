import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../enitites/ssl_payment_response_entity.dart';
abstract class PaymentRepositories {
  Future<Either<Failure, SslPaymentResponseEntities>> sslPayment(String invoiceId);
}
