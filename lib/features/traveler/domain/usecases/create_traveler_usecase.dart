import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:fly_mm_trip/core/errors/failures.dart';
import '../entities/create_traveler_request_entities.dart';
import '../entities/create_traveler_response_entities.dart';
import '../repositories/traveler_repositories.dart';

@LazySingleton()
class CreateTravelerUsecase {
  final TravelerRepositories repository;

  CreateTravelerUsecase(this.repository);
  Future<Either<Failure, CreateTravelerResponseEntities>> call(CreateTravelerRequestEntities params) async {
    return await repository.createTraveler(params);
  }
}
