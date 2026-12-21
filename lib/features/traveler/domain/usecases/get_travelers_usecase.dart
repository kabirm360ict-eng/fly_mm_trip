import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:fly_mm_trip/core/errors/failures.dart';
import '../entities/get_travelers_entities.dart';
import '../repositories/traveler_repositories.dart';

@injectable
class GetTravelersUsecase {
  final TravelerRepositories _flightRepositories;

  GetTravelersUsecase(this._flightRepositories);

  Future<Either<Failure, GetTravelersEntities>> call({int skip = 0, int limit = 10}) async {
    return await _flightRepositories.getTravelers(skip: skip, limit: limit);
  }
}
