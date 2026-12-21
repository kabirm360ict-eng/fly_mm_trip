import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/flight_booking_response_entities.dart';
import '../repositories/flight_repositories.dart';

@injectable
class FlightBookingUseCase {
  final FlightRepositories repository;

  FlightBookingUseCase(this.repository);

  Future<Either<Failure, FlightBookingResponseEntity>> call(FlightBookingParams params) async {
    return await repository.flightBooking(
      flightId: params.flightId,
      searchId: params.searchId,
      passengers: params.passengers,
      ssr: params.ssr,
      paymentMethod: params.paymentMethod,
      emiOption: params.emiOption,
      files: params.files,
    );
  }
}

class FlightBookingParams extends Equatable {
  final String flightId;
  final String searchId;
  final String passengers;
  final String? ssr;
  final String paymentMethod;
  final String? emiOption;
  final Map<String, String>? files;

  const FlightBookingParams({
    required this.flightId,
    required this.searchId,
    required this.passengers,
    this.ssr,
    required this.paymentMethod,
    this.emiOption,
    this.files,
  });

  @override
  List<Object?> get props => [flightId, searchId, passengers, ssr, paymentMethod, emiOption, files];
}
