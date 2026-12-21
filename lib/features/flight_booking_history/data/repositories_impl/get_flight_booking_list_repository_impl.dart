import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/get_flight_booking_list_entities.dart';
import '../../domain/repositories/get_flight_booking_list_repository.dart';
import '../data_source/flight_booking_history_remote_data_source.dart';

@LazySingleton(as: GetFlightBookingListRepository)
class GetFlightBookingListRepositoryImpl implements GetFlightBookingListRepository {
  final FlightBookingHistoryRemoteDataSource _remoteDataSource;

  GetFlightBookingListRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, GetFlightBookingListEntities>> getFlightBookingList({int skip = 0, int limit = 20, String? status}) async {
    try {
      final response = await _remoteDataSource.getFlightBookingList(skip: skip, limit: limit, status: status);
      return Right(response.toEntity());
    } on DioException catch (e) {
      return Left(handleException(e, StackTrace.current));
    } catch (e) {
      return Left(handleException(e, StackTrace.current));
    }
  }
}
