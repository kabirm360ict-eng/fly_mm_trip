import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:fly_mm_trip/features/visa/data/data_source/visa_remote_data_source.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/create_visa_application_response_entities.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/get_visa_list_response_entities.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/single_visa_response_entities.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/visa_country_response_entities.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/visa_type_response_entities.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/get_city_response_entities.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/visa_application_details_response_entities.dart';
import '../../domain/entities/visa_application_list_response_entities.dart';
import '../../domain/repositories/visa_repositories.dart';

@LazySingleton(as: VisaRepositories)
class VisaRespositoriesImpl implements VisaRepositories {
  final VisaRemoteDataSource _remoteDataSource;

  VisaRespositoriesImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, VisaCountryResponseEntities>> getVisaCountries({int skip = 0, int limit = 50}) async {
    try {
      final response = await _remoteDataSource.getVisaCountries(skip: skip, limit: limit);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, VisaTypeResponseEntities>> getVisaTypes() async {
    try {
      final response = await _remoteDataSource.getVisaTypes();
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, GetVisaListResponseEntities>> getVisaList({required dynamic countryId, required dynamic visaType}) async {
    try {
      final response = await _remoteDataSource.getVisaList(countryId: countryId, visaType: visaType);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, SingleVisaListResponseEntities>> getSingleVisa({required String id}) async {
    try {
      final response = await _remoteDataSource.getSingleVisa(id: id);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, CreateVisaApplicationResponseEntities>> createVisaApplication({
    required Map<String, dynamic> body,
    required Map<String, String> files,
  }) async {
    try {
      final response = await _remoteDataSource.createVisaApplication(body: body, files: files);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, GetCityResponseEntities>> getCityList({String? countryId}) async {
    try {
      final response = await _remoteDataSource.getCityList(countryId: countryId);
      return Right(response.toEntity());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, VisaApplicationListResponseEntities>> getVisaApplicationList() async {
    try {
      final response = await _remoteDataSource.getVisaApplicationList();
      return Right(response.toEntity());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, VisaApplicationDetailsResponseEntities>> getVisaApplicationDetails({required String id}) async {
    try {
      final response = await _remoteDataSource.getVisaApplicationDetails(id: id);
      return Right(response.toEntity());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }
}
