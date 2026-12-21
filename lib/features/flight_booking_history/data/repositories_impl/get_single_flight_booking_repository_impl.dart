import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/get_single_flight_booking_entities.dart';
import '../../domain/repositories/get_single_flight_booking_repository.dart';
import '../data_source/flight_booking_history_remote_data_source.dart';

@LazySingleton(as: GetSingleFlightBookingRepository)
class GetSingleFlightBookingRepositoryImpl implements GetSingleFlightBookingRepository {
  final FlightBookingHistoryRemoteDataSource _remoteDataSource;

  GetSingleFlightBookingRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, GetSingleFlightBookingEntities>> getSingleFlightBooking(String id) async {
    try {
      final response = await _remoteDataSource.getSingleFlightBooking(id);
      return Right(response.toEntity());
    } on DioException catch (e) {
      return Left(handleException(e, StackTrace.current));
    } catch (e) {
      return Left(handleException(e, StackTrace.current));
    }
  }
}
