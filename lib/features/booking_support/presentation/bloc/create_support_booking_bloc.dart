import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/create_support_booking_response_entities.dart';
import '../../domain/usecases/create_support_booking_usecase.dart';

part 'create_support_booking_event.dart';
part 'create_support_booking_state.dart';

@injectable
class CreateSupportBookingBloc extends Bloc<CreateSupportBookingEvent, CreateSupportBookingState> {
  final CreateSupportBookingUseCase _createSupportBookingUseCase;

  CreateSupportBookingBloc(this._createSupportBookingUseCase) : super(CreateSupportBookingInitialState()) {
    on<SubmitCreateSupportBookingEvent>(_onSubmitCreateSupportBooking);
  }

  Future<void> _onSubmitCreateSupportBooking(SubmitCreateSupportBookingEvent event, Emitter<CreateSupportBookingState> emit) async {
    emit(CreateSupportBookingLoadingState());
    final result = await _createSupportBookingUseCase(body: event.body, files: event.files);
    result.fold(
      (failure) => emit(CreateSupportBookingFailureState(message: failure.message)),
      (responseEntities) => emit(CreateSupportBookingSuccessState(responseEntities: responseEntities)),
    );
  }
}
