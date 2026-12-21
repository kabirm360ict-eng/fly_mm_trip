import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/single_dream_destination_entities.dart';
import '../repositories/flight_repositories.dart';

@injectable
class SingleDreamDestinationUseCase {
  final FlightRepositories repository;

  SingleDreamDestinationUseCase(this.repository);
  Future<Either<Failure, SingleDreamDestinationEntities>> call(dynamic id) async {
    return await repository.getSingleDreamDestination(id: id);
  }
}
