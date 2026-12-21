import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/entities/flight_booking_response_entities.dart';
import '../../../domain/usecases/flight_booking_usecase.dart';

part 'flight_booking_event.dart';
part 'flight_booking_state.dart';

@injectable
class FlightBookingBloc extends Bloc<FlightBookingEvent, FlightBookingState> {
  final FlightBookingUseCase flightBookingUseCase;

  FlightBookingBloc(this.flightBookingUseCase) : super(FlightBookingInitial()) {
    on<SubmitFlightBookingEvent>((event, emit) async {
      emit(FlightBookingLoadingState());
      final result = await flightBookingUseCase(event.params);
      result.fold(
        (failure) => emit(FlightBookingFailureState(failure.message)), 
        (success) {
          if (success.success == true) {
            emit(FlightBookingSuccessState(success));
          } else {
            emit(FlightBookingFailureState(
              success.message?.toString() ?? 'Booking failed',
              response: success,
            ));
          }
        },
      );
    });
  }
}
