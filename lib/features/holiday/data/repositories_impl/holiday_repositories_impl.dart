import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/holiday_booking_request_entities.dart';
import '../../domain/entities/holiday_booking_response_entities.dart';
import '../../domain/entities/holiday_country_name_entities.dart';
import '../../domain/entities/list_of_tour_package_entities.dart';
import '../../domain/entities/single_tour_package_entities.dart';
import '../../domain/entities/tour_package_booking_details_response_entities.dart';
import '../../domain/entities/tour_package_booking_list_response_entities.dart';
import '../../domain/repositories/holiday_repositories.dart';
import '../data_source/holiday_remote_data_soureces.dart';
import '../model/holiday_booking_request_model.dart';

@LazySingleton(as: HolidayRepositories)
class HolidayRepositoriesImpl implements HolidayRepositories {
  final HolidayRemoteDataSource _remoteDataSource;

  HolidayRepositoriesImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, ListOfTourPackageEntities>> getTourPackages({Map<String, dynamic>? queryParams}) async {
    try {
      final response = await _remoteDataSource.getTourPackages(queryParams: queryParams);
      return Right(response.toEntity());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, HolidayCountryNameEntities>> getHolidayCountryNames({Map<String, dynamic>? queryParams}) async {
    try {
      final response = await _remoteDataSource.getHolidayCountryNames(queryParams: queryParams);
      return Right(response.toEntity());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, SingleTourPackageEntities>> getSingleTourPackage({required dynamic id}) async {
    try {
      final response = await _remoteDataSource.getSingleTourPackage(id: id);
      return Right(response.toEntity());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, HolidayBookingResponseEntities>> createHolidayBooking({required HolidayBookingRequestEntities request}) async {
    try {
      final requestModel = HolidayBookingRequestModel.fromEntities(request);
      final response = await _remoteDataSource.createHolidayBooking(requestModel);
      return Right(response.toEntity());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, TourPackageBookingListResponseEntities>> getTourPackageBookingList({Map<String, dynamic>? queryParams}) async {
    try {
      final response = await _remoteDataSource.getTourPackageBookingList(queryParams: queryParams);
      return Right(response.toEntity());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, TourPackageBookingDetailsResponseEntities>> getTourPackageBookingDetails({required dynamic id}) async {
    try {
      final response = await _remoteDataSource.getTourPackageBookingDetails(id: id);
      return Right(response.toEntity());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }
}
