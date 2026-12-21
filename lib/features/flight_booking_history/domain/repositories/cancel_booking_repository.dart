import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/cancel_booking_entities.dart';

abstract class CancelBookingRepository {
  Future<Either<Failure, CancelBookingEntities>> cancelBooking(dynamic id);
}
