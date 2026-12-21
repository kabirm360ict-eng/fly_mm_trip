import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/airport_response_entities.dart';
import '../entities/airlines_response_entities.dart';
import '../entities/flight_search_sse_response_entities.dart';
import '../entities/flight_revalidate_entities.dart';
import '../entities/dream_destination_entities.dart';
import '../entities/fare_rules_entities.dart';
import '../entities/get_country_entities.dart';
import '../entities/flight_booking_response_entities.dart';
import '../entities/single_dream_destination_entities.dart';

abstract class FlightRepositories {
  Future<Either<Failure, AirlinesResponseEntities>> getAirlines({int skip = 0, int limit = 50, String? name, String? code});

  Future<Either<Failure, AirportResponseEntities>> getAirports({int skip = 0, int limit = 20, String? name, String? countryId});

  Future<Either<Failure, FareRulesEntities>> getFareRules({required String searchId, required String flightId});

  Future<Either<Failure, GetCountryEntities>> getCountry({int skip = 0, int limit = 20, String? name});

  Future<Either<Failure, List<FlightSearchSseResponseEntities>>> searchFlight({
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
  });

  Future<Either<Failure, FlightRevalidateEntities>> revalidateFlight({required String searchId, required String flightId});

  Future<Either<Failure, DreamDestinationEntities>> getDreamDestinations();
  Future<Either<Failure, SingleDreamDestinationEntities>> getSingleDreamDestination({required dynamic id});

  Future<Either<Failure, FlightBookingResponseEntity>> flightBooking({
    required String flightId,
    required String searchId,
    required String passengers,
    String? ssr,
    required String paymentMethod,
    String? emiOption,
    Map<String, String>? files,
  });
}
