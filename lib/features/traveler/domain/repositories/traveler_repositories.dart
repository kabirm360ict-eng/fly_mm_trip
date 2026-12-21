import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/create_traveler_request_entities.dart';
import '../entities/create_traveler_response_entities.dart';
import '../entities/delete_traveler_entities.dart';
import '../entities/get_travelers_entities.dart';
import '../entities/update_traveler_request_entities.dart';
import '../entities/update_traveler_response_entities.dart';

abstract class TravelerRepositories {
  Future<Either<Failure, GetTravelersEntities>> getTravelers({int skip = 0, int limit = 10});
  Future<Either<Failure, CreateTravelerResponseEntities>> createTraveler(CreateTravelerRequestEntities request);
  Future<Either<Failure, DeleteTravelerEntities>> deleteTraveler(int id);
  Future<Either<Failure, UpdateTravelerResponseEntities>> updateTraveler(int id, UpdateTravelerRequestEntities request);
}
