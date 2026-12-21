import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:fly_mm_trip/features/traveler/data/data_source/traveler_remote_data_source.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/create_traveler_request_entities.dart';
import '../../domain/entities/create_traveler_response_entities.dart';
import '../../domain/entities/delete_traveler_entities.dart';
import '../../domain/entities/get_travelers_entities.dart';
import '../../domain/entities/update_traveler_request_entities.dart';
import '../../domain/entities/update_traveler_response_entities.dart';
import '../../domain/repositories/traveler_repositories.dart';
import '../models/create_traveler_request_model.dart';
import '../models/update_traveler_request_model.dart';

@LazySingleton(as: TravelerRepositories)
class TravelerRepositoriesImpl implements TravelerRepositories {
  final TravelerRemoteDataSource _travelerRemoteDataSource;
  TravelerRepositoriesImpl(this._travelerRemoteDataSource);

  @override
  Future<Either<Failure, GetTravelersEntities>> getTravelers({int skip = 0, int limit = 20}) async {
    try {
      final response = await _travelerRemoteDataSource.getTravelers(skip: skip, limit: limit);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, CreateTravelerResponseEntities>> createTraveler(CreateTravelerRequestEntities request) async {
    try {
      final requestModel = CreateTravelerRequestModel.fromEntities(request);
      final response = await _travelerRemoteDataSource.createTraveler(requestModel.toJson());
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, DeleteTravelerEntities>> deleteTraveler(int id) async {
    try {
      final response = await _travelerRemoteDataSource.deleteTraveler(id);
      return Right(response);
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, UpdateTravelerResponseEntities>> updateTraveler(int id, UpdateTravelerRequestEntities request) async {
    try {
      final model = UpdateTravelerRequestModel.fromEntities(request);
      final response = await _travelerRemoteDataSource.updateTraveler(id, model);
      return Right(response);
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }
}
