import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/cancel_booking_entities.dart';
import '../../domain/repositories/cancel_booking_repository.dart';
import '../data_source/flight_booking_history_remote_data_source.dart';

@LazySingleton(as: CancelBookingRepository)
class CancelBookingRepositoryImpl implements CancelBookingRepository {
  final FlightBookingHistoryRemoteDataSource remoteDataSource;

  CancelBookingRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, CancelBookingEntities>> cancelBooking(dynamic id) async {
    try {
      final response = await remoteDataSource.cancelBooking(id);
      return Right(response.toEntity());
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        final data = e.response?.data;
        if (data is Map<String, dynamic>) {
          final message = data['message']?.toString();
          final bool isSuccess = data['success'] == true;
          if (isSuccess) {
            return Right(CancelBookingEntities(success: true, message: message));
          } else if (message != null && message.isNotEmpty) {
            return Left(ApiFailure(message));
          }
        }
      }
      return Left(handleException(e, StackTrace.current));
    } catch (e) {
      return Left(handleException(e, StackTrace.current));
    }
  }
}
