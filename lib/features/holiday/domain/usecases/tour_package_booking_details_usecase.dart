import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/tour_package_booking_details_response_entities.dart';
import '../repositories/holiday_repositories.dart';

@injectable
class TourPackageBookingDetailsUsecase {
  final HolidayRepositories _repository;

  TourPackageBookingDetailsUsecase(this._repository);

  Future<Either<Failure, TourPackageBookingDetailsResponseEntities>> call({required dynamic id}) async {
    return await _repository.getTourPackageBookingDetails(id: id);
  }
}
