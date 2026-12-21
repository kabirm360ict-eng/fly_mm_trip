import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/holiday_booking_request_entities.dart';
import '../entities/holiday_booking_response_entities.dart';
import '../entities/holiday_country_name_entities.dart';
import '../entities/list_of_tour_package_entities.dart';
import '../entities/single_tour_package_entities.dart';
import '../entities/tour_package_booking_details_response_entities.dart';
import '../entities/tour_package_booking_list_response_entities.dart';

abstract class HolidayRepositories {
  Future<Either<Failure, ListOfTourPackageEntities>> getTourPackages({Map<String, dynamic>? queryParams});
  Future<Either<Failure, HolidayCountryNameEntities>> getHolidayCountryNames({Map<String, dynamic>? queryParams});
  Future<Either<Failure, SingleTourPackageEntities>> getSingleTourPackage({required dynamic id});
  Future<Either<Failure, HolidayBookingResponseEntities>> createHolidayBooking({required HolidayBookingRequestEntities request});
  Future<Either<Failure, TourPackageBookingListResponseEntities>> getTourPackageBookingList({Map<String, dynamic>? queryParams});
  Future<Either<Failure, TourPackageBookingDetailsResponseEntities>> getTourPackageBookingDetails({required dynamic id});
}
