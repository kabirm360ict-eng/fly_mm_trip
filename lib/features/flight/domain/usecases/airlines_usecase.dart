import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/airlines_response_entities.dart';
import '../repositories/flight_repositories.dart';

@injectable
class AirlinesUsecase {
  final FlightRepositories repositories;

  AirlinesUsecase({required this.repositories});

  Future<Either<Failure, AirlinesResponseEntities>> call({int skip = 0, int limit = 50, String? name, String? code}) {
    return repositories.getAirlines(skip: skip, limit: limit, name: name, code: code);
  }
}
