import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/entities/flight_search_sse_response_entities.dart';
import '../../../domain/usecases/search_flight_usecase.dart';

part 'flight_search_event.dart';
part 'flight_search_state.dart';

@injectable
class FlightSearchBloc extends Bloc<FlightSearchEvent, FlightSearchState> {
  final SearchFlightUsecase searchFlightUsecase;
  GetFlightSearchEvent? lastSearchEvent;

  FlightSearchBloc(this.searchFlightUsecase) : super(FlightSearchInitial()) {
    on<GetFlightSearchEvent>(_onSearchFlight);
  }

  Future<void> _onSearchFlight(
    GetFlightSearchEvent event,
    Emitter<FlightSearchState> emit,
  ) async {
    lastSearchEvent = event;
    emit(FlightSearchLoadingState());
    final result = await searchFlightUsecase(
      tripType: event.tripType,
      fromCode: event.fromCode,
      toCode: event.toCode,
      departureDate: event.departureDate,
      returnDate: event.returnDate,
      multiCityLegs: event.multiCityLegs,
      adults: event.adults,
      children: event.children,
      infants: event.infants,
      seatClass: event.seatClass,
      childAges: event.childAges,
      fareType: event.fareType,
    );

    result.fold(
      (failure) => emit(FlightSearchFailureState(message: failure.message)),
      (response) =>
          emit(FlightSearchSuccessState(flightSearchResponse: response)),
    );
  }
}
