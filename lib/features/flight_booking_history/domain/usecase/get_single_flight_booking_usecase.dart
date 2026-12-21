import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/get_single_flight_booking_entities.dart';
import '../repositories/get_single_flight_booking_repository.dart';

@LazySingleton()
class GetSingleFlightBookingUseCase {
  final GetSingleFlightBookingRepository repository;

  GetSingleFlightBookingUseCase(this.repository);

  Future<Either<Failure, GetSingleFlightBookingEntities>> call(GetSingleFlightBookingParams params) async {
    return await repository.getSingleFlightBooking(params.id);
  }
}

class GetSingleFlightBookingParams {
  final String id;

  GetSingleFlightBookingParams({required this.id});
}
