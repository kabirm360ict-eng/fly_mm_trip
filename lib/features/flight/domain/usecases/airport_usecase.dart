import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/airport_response_entities.dart';
import '../repositories/flight_repositories.dart';

@injectable
class AirportUsecase {
  final FlightRepositories repositories;

  AirportUsecase({required this.repositories});

  Future<Either<Failure, AirportResponseEntities>> call({int skip = 0, int limit = 20, String? name, String? countryId}) {
    return repositories.getAirports(skip: skip, limit: limit, name: name, countryId: countryId);
  }
}
