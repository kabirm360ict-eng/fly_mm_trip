import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/holiday_booking_request_entities.dart';
import '../entities/holiday_booking_response_entities.dart';
import '../repositories/holiday_repositories.dart';

@injectable
class HolidayBookingUsecases {
  final HolidayRepositories _repository;

  HolidayBookingUsecases(this._repository);

  Future<Either<Failure, HolidayBookingResponseEntities>> call({required HolidayBookingRequestEntities request}) async {
    return await _repository.createHolidayBooking(request: request);
  }
}
