import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/hotel_booking_request_entities.dart';
import '../entities/hotel_booking_response_entities.dart';
import '../repositories/hotel_repositories.dart';

@lazySingleton
class CreateHotelBookingUsecase {
  final HotelRepositories _repository;

  CreateHotelBookingUsecase(this._repository);

  Future<Either<Failure, HotelBookingResponseEntities>> call(HotelBookingRequestEntities params) {
    return _repository.createHotelBooking(params);
  }
}
