import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/entities/cancel_booking_entities.dart';
import '../../../domain/usecase/cancel_booking_usecase.dart';

part 'cancel_booking_event.dart';
part 'cancel_booking_state.dart';

@injectable
class CancelBookingBloc extends Bloc<CancelBookingEvent, CancelBookingState> {
  final CancelBookingUseCase cancelBookingUseCase;

  CancelBookingBloc(this.cancelBookingUseCase) : super(CancelBookingInitial()) {
    on<SubmitCancelBookingEvent>((event, emit) async {
      emit(CancelBookingLoadingState());
      final result = await cancelBookingUseCase(CancelBookingParams(id: event.id));
      result.fold((failure) => emit(CancelBookingFailureState(failure.message)), (success) => emit(CancelBookingSuccessState(success)));
    });
  }
}
