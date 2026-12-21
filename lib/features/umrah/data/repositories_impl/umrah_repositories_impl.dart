import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/book_umrah_package_request_entities.dart';
import '../../domain/entities/book_umrah_package_response_entities.dart';
import '../../domain/entities/get_umrah_package_response_entities.dart';
import '../../domain/entities/umrah_booking_details_response_entities.dart';
import '../../domain/entities/umrah_booking_list_response_entities.dart';
import '../../domain/entities/umrah_package_details_response_entities.dart';
import '../../domain/repositories/umrah_repositories.dart';
import '../data_source/umrah_remote_data_source.dart';
import '../models/book_umrah_package_request_model.dart';

@LazySingleton(as: UmrahRepositories)
class UmrahRepositoriesImpl implements UmrahRepositories {
  final UmrahRemoteDataSource _remoteDataSource;

  UmrahRepositoriesImpl(this._remoteDataSource);

  // for umrah packages
  @override
  Future<Either<Failure, GetUmrahPackageResponseEntities>> searchUmrahPackages({Map<String, dynamic>? queryParams}) async {
    try {
      final response = await _remoteDataSource.searchUmrahPackages(queryParams: queryParams);
      return Right(response.toEntity());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  // for umrah package details
  @override
  Future<Either<Failure, UmrahPackageDetailsResponseEntities>> getUmrahPackageDetails(String? slug) async {
    try {
      final response = await _remoteDataSource.getUmrahPackageDetails(slug);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  // for book umrah package
  @override
  Future<Either<Failure, BookUmrahPackageResponseEntities>> bookUmrahPackage(BookUmrahPackageRequestEntities params) async {
    try {
      final response = await _remoteDataSource.bookUmrahPackage(BookUmrahPackageRequestModel.fromEntity(params));
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  // for umrah booking list
  @override
  Future<Either<Failure, UmrahBookingListResponseEntities>> getUmrahBookingList() async {
    try {
      final response = await _remoteDataSource.getUmrahBookingList();
      return Right(response.toEntity());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  // for umrah booking details
  @override
  Future<Either<Failure, UmrahBookingDetailsResponseEntities>> getUmrahBookingDetails(String? id) async {
    try {
      final response = await _remoteDataSource.getUmrahBookingDetails(id);
      return Right(response.toEntity());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }
}
