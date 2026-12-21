import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/create_support_booking_response_entities.dart';
import '../../domain/entities/get_booking_support_details_entities.dart';
import '../../domain/entities/get_booking_support_list_entities.dart';
import '../../domain/entities/send_message_response_entities.dart';
import '../../domain/repositories/booking_support_repositories.dart';
import '../data_source/booking_support_remote_datasource.dart';

@LazySingleton(as: BookingSupportRepositories)
class BookingSupportRepositoriesImpl implements BookingSupportRepositories {
  final BookingSupportRemoteDataSource _bookingSupportRemoteDataSource;

  BookingSupportRepositoriesImpl(this._bookingSupportRemoteDataSource);

  @override
  Future<Either<Failure, GetbookingSupportListEntities>> getBookingSupportList() async {
    try {
      final response = await _bookingSupportRemoteDataSource.getBookingSupportList();
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, GetbookingSupportDetailsEntities>> getBookingSupportDetails(dynamic id) async {
    try {
      final response = await _bookingSupportRemoteDataSource.getBookingSupportDetails(id);
      return Right(response.toEntity());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, SendMessageResponseEntities>> sendMessage({
    required dynamic id,
    Map<String, dynamic>? body,
    Map<String, String>? files,
  }) async {
    try {
      final response = await _bookingSupportRemoteDataSource.sendMessage(id: id, body: body, files: files);
      return Right(response.toEntity());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, CreateSupportBookingResponseEntities>> createSupportBooking({
    Map<String, dynamic>? body,
    Map<String, String>? files,
  }) async {
    try {
      final response = await _bookingSupportRemoteDataSource.createSupportBooking(body: body, files: files);
      return Right(response.toEntity());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }
}
