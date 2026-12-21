import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/delete_traveler_entities.dart';
import '../repositories/traveler_repositories.dart';

@injectable
class DeleteTravelerUseCase {
  final TravelerRepositories _repositories;

  DeleteTravelerUseCase(this._repositories);

  Future<Either<Failure, DeleteTravelerEntities>> call(dynamic id) async {
    return await _repositories.deleteTraveler(id);
  }
}
