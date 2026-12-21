import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/get_flight_booking_list_entities.dart';

abstract class GetFlightBookingListRepository {
  Future<Either<Failure, GetFlightBookingListEntities>> getFlightBookingList({int skip = 0, int limit = 20, String? status});
}
