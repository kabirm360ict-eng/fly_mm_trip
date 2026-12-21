import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/entities/create_traveler_response_entities.dart';
import '../../../domain/usecases/create_traveler_usecase.dart';
import 'create_traveler_event.dart';
import 'create_traveler_state.dart';

@injectable
class CreateTravelerBloc extends Bloc<CreateTravelerEvent, CreateTravelerState> {
  final CreateTravelerUsecase _createTravelerUsecase;

  CreateTravelerBloc(this._createTravelerUsecase) : super(CreateTravelerInitialState()) {
    on<SubmitCreateTravelerEvent>(_onSubmitCreateTraveler);
  }

  Future<void> _onSubmitCreateTraveler(SubmitCreateTravelerEvent event, Emitter<CreateTravelerState> emit) async {
    emit(CreateTravelerLoadingState());

    CreateTravelerResponseEntities? lastSuccess;

    for (final request in event.requests) {
      final result = await _createTravelerUsecase(request);

      bool hasError = false;
      result.fold(
        (failure) {
          emit(CreateTravelerFailureState(message: failure.message));
          hasError = true;
        },
        (data) {
          lastSuccess = data;
        },
      );

      if (hasError) return;
    }

    if (lastSuccess != null) {
      emit(CreateTravelerSuccessState(createTravelerResponseEntities: lastSuccess!));
    } else {
      emit(const CreateTravelerFailureState(message: 'No travelers provided.'));
    }
  }
}
