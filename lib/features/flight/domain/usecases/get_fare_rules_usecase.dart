import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/fare_rules_entities.dart';
import '../repositories/flight_repositories.dart';

@injectable
class GetFareRulesUsecase {
  final FlightRepositories _flightRepositories;

  GetFareRulesUsecase(this._flightRepositories);

  Future<Either<Failure, FareRulesEntities>> call({required String searchId, required String flightId}) async {
    return await _flightRepositories.getFareRules(searchId: searchId, flightId: flightId);
  }
}
