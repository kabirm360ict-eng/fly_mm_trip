import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/get_single_flight_booking_entities.dart';

abstract class GetSingleFlightBookingRepository {
  Future<Either<Failure, GetSingleFlightBookingEntities>> getSingleFlightBooking(String id);
}
