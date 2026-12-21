import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/update_traveler_request_entities.dart';
import '../entities/update_traveler_response_entities.dart';
import '../repositories/traveler_repositories.dart';

@injectable
class UpdateTravelerUseCase {
  final TravelerRepositories _repositories;
  UpdateTravelerUseCase({required TravelerRepositories repositories}) : _repositories = repositories;

  Future<Either<Failure, UpdateTravelerResponseEntities>> call(int id, UpdateTravelerRequestEntities request) async {
    return await _repositories.updateTraveler(id, request);
  }
}
