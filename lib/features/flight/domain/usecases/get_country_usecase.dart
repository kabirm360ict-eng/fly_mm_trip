import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/get_country_entities.dart';
import '../repositories/flight_repositories.dart';

@LazySingleton()
class GetCountryUseCase {
  final FlightRepositories _repository;

  GetCountryUseCase(this._repository);
  Future<Either<Failure, GetCountryEntities>> call({int skip = 0, int limit = 20, String? name}) async {
    return await _repository.getCountry(skip: skip, limit: limit, name: name);
  }
}
