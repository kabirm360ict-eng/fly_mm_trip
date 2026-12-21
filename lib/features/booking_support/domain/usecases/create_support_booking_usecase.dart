import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/create_support_booking_response_entities.dart';
import '../repositories/booking_support_repositories.dart';

@lazySingleton
class CreateSupportBookingUseCase {
  final BookingSupportRepositories repository;

  CreateSupportBookingUseCase(this.repository);

  Future<Either<Failure, CreateSupportBookingResponseEntities>> call({Map<String, dynamic>? body, Map<String, String>? files}) async {
    return await repository.createSupportBooking(body: body, files: files);
  }
}
