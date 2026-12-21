import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/get_flight_booking_list_entities.dart';
import '../../domain/usecase/get_flight_booking_list_usecase.dart';

part 'flight_booking_list_event.dart';
part 'flight_booking_list_state.dart';

@injectable
class FlightBookingListBloc extends Bloc<FlightBookingListEvent, FlightBookingListState> {
  final GetFlightBookingListUseCase getFlightBookingListUseCase;

  FlightBookingListBloc(this.getFlightBookingListUseCase) : super(FlightBookingListInitial()) {
    on<FetchFlightBookingListEvent>((event, emit) async {
      emit(FlightBookingListLoadingState());
      final result = await getFlightBookingListUseCase(
        GetFlightBookingListParams(skip: event.skip, limit: event.limit, status: event.status),
      );
      result.fold(
        (failure) => emit(FlightBookingListFailureState(failure.message)),
        (success) => emit(FlightBookingListSuccessState(success)),
      );
    });
  }
}
