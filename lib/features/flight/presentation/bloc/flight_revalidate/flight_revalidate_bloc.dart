import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/usecases/revalidate_flight_usecase.dart';
import 'flight_revalidate_event.dart';
import 'flight_revalidate_state.dart';

@injectable
class FlightRevalidateBloc
    extends Bloc<FlightRevalidateEvent, FlightRevalidateState> {
  final RevalidateFlightUsecase revalidateFlightUsecase;

  FlightRevalidateBloc(this.revalidateFlightUsecase)
    : super(FlightRevalidateInitialState()) {
    on<FetchFlightRevalidateEvent>((event, emit) async {
      emit(FlightRevalidateLoadingState());
      final result = await revalidateFlightUsecase.call(
        searchId: event.searchId,
        flightId: event.flightId,
      );
      result.fold(
        (failure) {
          emit(FlightRevalidateFailureState(message: failure.message));
        },
        (revalidateData) {
          emit(
            FlightRevalidateSuccessState(
              flightRevalidateResponse: revalidateData,
            ),
          );
        },
      );
    });
  }
}
