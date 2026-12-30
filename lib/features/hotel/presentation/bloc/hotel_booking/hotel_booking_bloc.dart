import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/usecases/create_hotel_booking_usecase.dart';
import 'hotel_booking_event.dart';
import 'hotel_booking_state.dart';

@injectable
class HotelBookingBloc extends Bloc<HotelBookingEvent, HotelBookingState> {
  final CreateHotelBookingUsecase _createHotelBookingUsecase;

  HotelBookingBloc(this._createHotelBookingUsecase) : super(HotelBookingInitialState()) {
    on<CreateHotelBookingEvent>(_onCreateHotelBooking);
  }

  Future<void> _onCreateHotelBooking(
    CreateHotelBookingEvent event,
    Emitter<HotelBookingState> emit,
  ) async {
    emit(HotelBookingLoadingState());
    final result = await _createHotelBookingUsecase(event.params);
    result.fold(
      (failure) => emit(HotelBookingFailureState(failure.message)),
      (response) => emit(HotelBookingSuccessState(response)),
    );
  }
}
