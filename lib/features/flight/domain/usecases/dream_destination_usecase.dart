import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/dream_destination_entities.dart';
import '../repositories/flight_repositories.dart';

@LazySingleton()
class DreamDestinationUsecase {
  final FlightRepositories _flightRepositories;

  DreamDestinationUsecase(this._flightRepositories);

  Future<Either<Failure, DreamDestinationEntities>> call() async {
    return await _flightRepositories.getDreamDestinations();
  }
}
