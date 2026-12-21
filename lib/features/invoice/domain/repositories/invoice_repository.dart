import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/invoice_details_response_entities.dart';
import '../entities/invoice_list_response_entities.dart';

abstract class InvoiceRepository {
  Future<Either<Failure, InvoiceListResponseEntities>> getInvoices();
  Future<Either<Failure, InvoiceDetailsResponseEntities>> getInvoiceDetails(dynamic id);
}
