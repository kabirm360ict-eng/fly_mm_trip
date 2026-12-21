import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/book_umrah_package_request_entities.dart';
import '../entities/book_umrah_package_response_entities.dart';
import '../entities/get_umrah_package_response_entities.dart';
import '../entities/umrah_booking_details_response_entities.dart';
import '../entities/umrah_booking_list_response_entities.dart';
import '../entities/umrah_package_details_response_entities.dart';

abstract class UmrahRepositories {
  // for umrah packages
  Future<Either<Failure, GetUmrahPackageResponseEntities>> searchUmrahPackages({Map<String, dynamic>? queryParams});

  // for umrah package details
  Future<Either<Failure, UmrahPackageDetailsResponseEntities>> getUmrahPackageDetails(String? slug);

  // for book umrah package
  Future<Either<Failure, BookUmrahPackageResponseEntities>> bookUmrahPackage(BookUmrahPackageRequestEntities params);

  // for umrah booking list
  Future<Either<Failure, UmrahBookingListResponseEntities>> getUmrahBookingList();

  // for umrah booking details
  Future<Either<Failure, UmrahBookingDetailsResponseEntities>> getUmrahBookingDetails(String? id);
}
