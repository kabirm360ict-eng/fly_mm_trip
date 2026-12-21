import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/invoice_details_response_entities.dart';
import '../../domain/entities/invoice_list_response_entities.dart';
import '../../domain/repositories/invoice_repository.dart';
import '../invoice_remote_datasource/invoice_remotedata_source.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: InvoiceRepository)
class InvoiceRepositoryImpl implements InvoiceRepository {
  final InvoiceRemoteDataSource invoiceRemoteDataSource;
  InvoiceRepositoryImpl({required this.invoiceRemoteDataSource});

  @override
  Future<Either<Failure, InvoiceListResponseEntities>> getInvoices() async {
    try {
      final response = await invoiceRemoteDataSource.getInvoices();
      final data = response.data;
      if (data == null) throw ServerException(message: "No data found.");
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, InvoiceDetailsResponseEntities>> getInvoiceDetails(dynamic id) async {
    try {
      final response = await invoiceRemoteDataSource.getInvoiceDetails(id);
      final data = response.data;
      if (data == null) throw ServerException(message: "No data found.");
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }
}
