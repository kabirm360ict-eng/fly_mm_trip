import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/airport_response_entities.dart';
import '../../domain/entities/airlines_response_entities.dart';
import '../../domain/entities/flight_search_sse_response_entities.dart';
import '../../domain/entities/flight_revalidate_entities.dart';
import '../../domain/entities/dream_destination_entities.dart';
import '../../domain/entities/fare_rules_entities.dart';
import '../../domain/entities/get_country_entities.dart';
import '../../domain/entities/flight_booking_response_entities.dart';
import '../../domain/entities/single_dream_destination_entities.dart';
import '../../domain/repositories/flight_repositories.dart';
import '../data_source/remote_data_source/flight_remote_data_source.dart';

@LazySingleton(as: FlightRepositories)
class FlightRepositoriesImpl implements FlightRepositories {
  final FlightRemoteDataSource _flightRemoteDataSource;

  FlightRepositoriesImpl(this._flightRemoteDataSource);

  @override
  Future<Either<Failure, AirlinesResponseEntities>> getAirlines({int skip = 0, int limit = 50, String? name, String? code}) async {
    try {
      final response = await _flightRemoteDataSource.getAirlines(skip: skip, limit: limit, name: name, code: code);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, AirportResponseEntities>> getAirports({int skip = 0, int limit = 20, String? name, String? countryId}) async {
    try {
      final response = await _flightRemoteDataSource.getAirports(skip: skip, limit: limit, name: name, countryId: countryId);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, FareRulesEntities>> getFareRules({required String searchId, required String flightId}) async {
    try {
      final response = await _flightRemoteDataSource.getFareRules(searchId: searchId, flightId: flightId);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, GetCountryEntities>> getCountry({int skip = 0, int limit = 20, String? name}) async {
    try {
      final response = await _flightRemoteDataSource.getCountries(skip: skip, limit: limit, name: name);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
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
  }) async {
    try {
      final responseList = await _flightRemoteDataSource.searchFlight(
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
      return Right(responseList.map((e) => e.toEntities()).toList());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, FlightRevalidateEntities>> revalidateFlight({required String searchId, required String flightId}) async {
    try {
      final response = await _flightRemoteDataSource.revalidateFlight(searchId: searchId, flightId: flightId);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, DreamDestinationEntities>> getDreamDestinations() async {
    try {
      final response = await _flightRemoteDataSource.getDreamDestinations();
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, SingleDreamDestinationEntities>> getSingleDreamDestination({required dynamic id}) async {
    try {
      final response = await _flightRemoteDataSource.getSingleDreamDestination(id: id);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, FlightBookingResponseEntity>> flightBooking({
    required String flightId,
    required String searchId,
    required String passengers,
    String? ssr,
    required String paymentMethod,
    String? emiOption,
    Map<String, String>? files,
  }) async {
    try {
      final response = await _flightRemoteDataSource.flightBooking(
        flightId: flightId,
        searchId: searchId,
        passengers: passengers,
        ssr: ssr,
        paymentMethod: paymentMethod,
        emiOption: emiOption,
        files: files,
      );
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }
}
