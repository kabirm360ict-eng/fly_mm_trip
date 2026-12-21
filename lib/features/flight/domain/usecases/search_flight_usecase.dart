import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/flight_search_sse_response_entities.dart';
import '../repositories/flight_repositories.dart';

@injectable
class SearchFlightUsecase {
  final FlightRepositories repositories;

  SearchFlightUsecase({required this.repositories});

  Future<Either<Failure, List<FlightSearchSseResponseEntities>>> call({
    required int tripType,
    required String fromCode,
    required String toCode,
    required DateTime departureDate,
    required DateTime? returnDate,
    required List<Map<String, dynamic>> multiCityLegs,
    required int adults,
    required int children,
    required int infants,
    required String seatClass,
    List<int?>? childAges,
    String? fareType,
  }) {
    return repositories.searchFlight(
      tripType: tripType,
      fromCode: fromCode,
      toCode: toCode,
      departureDate: departureDate,
      returnDate: returnDate,
      multiCityLegs: multiCityLegs,
      adults: adults,
      children: children,
      infants: infants,
      seatClass: seatClass,
      childAges: childAges,
      fareType: fareType,
    );
  }
}
