import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/tour_package_booking_list_response_entities.dart';
import '../repositories/holiday_repositories.dart';

@injectable
class GetTourPackageBookingListUseCase {
  final HolidayRepositories holidayRepositories;

  GetTourPackageBookingListUseCase(this.holidayRepositories);

  Future<Either<Failure, TourPackageBookingListResponseEntities>> call({Map<String, dynamic>? queryParams}) {
    return holidayRepositories.getTourPackageBookingList(queryParams: queryParams);
  }
}
