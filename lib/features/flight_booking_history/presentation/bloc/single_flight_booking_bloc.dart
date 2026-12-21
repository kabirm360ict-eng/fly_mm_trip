import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/get_single_flight_booking_entities.dart';
import '../../domain/usecase/get_single_flight_booking_usecase.dart';

part 'single_flight_booking_event.dart';
part 'single_flight_booking_state.dart';

@injectable
class SingleFlightBookingBloc extends Bloc<SingleFlightBookingEvent, SingleFlightBookingState> {
  final GetSingleFlightBookingUseCase getSingleFlightBookingUseCase;

  SingleFlightBookingBloc(this.getSingleFlightBookingUseCase) : super(SingleFlightBookingInitial()) {
    on<FetchSingleFlightBookingEvent>((event, emit) async {
      emit(SingleFlightBookingLoadingState());
      final result = await getSingleFlightBookingUseCase(GetSingleFlightBookingParams(id: event.id));
      result.fold(
        (failure) => emit(SingleFlightBookingFailureState(failure.message)),
        (success) => emit(SingleFlightBookingSuccessState(success)),
      );
    });
  }
}
