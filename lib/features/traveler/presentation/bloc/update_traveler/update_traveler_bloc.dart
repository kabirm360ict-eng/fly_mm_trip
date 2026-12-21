import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/usecases/update_traveler_usecase.dart';
import 'update_traveler_event.dart';
import 'update_traveler_state.dart';

@injectable
class UpdateTravelerBloc extends Bloc<UpdateTravelerEvent, UpdateTravelerState> {
  final UpdateTravelerUseCase _updateTravelerUseCase;

  UpdateTravelerBloc(this._updateTravelerUseCase) : super(UpdateTravelerInitialState()) {
    on<SubmitUpdateTravelerEvent>(_onSubmitUpdateTraveler);
  }

  Future<void> _onSubmitUpdateTraveler(SubmitUpdateTravelerEvent event, Emitter<UpdateTravelerState> emit) async {
    emit(UpdateTravelerLoadingState());

    final result = await _updateTravelerUseCase.call(event.id, event.request);

    result.fold(
      (failure) => emit(UpdateTravelerFailureState(message: failure.message)),
      (data) => emit(UpdateTravelerSuccessState(updateTravelerResponseEntities: data)),
    );
  }
}
