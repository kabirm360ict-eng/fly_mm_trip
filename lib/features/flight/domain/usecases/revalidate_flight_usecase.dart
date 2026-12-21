import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/flight_revalidate_entities.dart';
import '../repositories/flight_repositories.dart';

@injectable
class RevalidateFlightUsecase {
  final FlightRepositories repositories;

  RevalidateFlightUsecase({required this.repositories});

  Future<Either<Failure, FlightRevalidateEntities>> call({
    required String searchId,
    required String flightId,
  }) {
    return repositories.revalidateFlight(
      searchId: searchId,
      flightId: flightId,
    );
  }
}
