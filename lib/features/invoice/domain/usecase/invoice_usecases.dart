import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:fly_mm_trip/core/errors/failures.dart';

import '../entities/invoice_details_response_entities.dart';
import '../entities/invoice_list_response_entities.dart';
import '../repositories/invoice_repository.dart';

@injectable
class InvoiceUseCases {
  final InvoiceRepository invoiceRepository;
  InvoiceUseCases({required this.invoiceRepository});

  Future<Either<Failure, InvoiceListResponseEntities>> getInvoices() async {
    return await invoiceRepository.getInvoices();
  }

  Future<Either<Failure, InvoiceDetailsResponseEntities>> getInvoiceDetailsAllData(dynamic id) async {
    return await invoiceRepository.getInvoiceDetails(id);
  }
}
