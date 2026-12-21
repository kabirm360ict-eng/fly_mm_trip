import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/usecases/delete_traveler_usecase.dart';
import 'delete_traveler_event.dart';
import 'delete_traveler_state.dart';

@injectable
class DeleteTravelerBloc extends Bloc<DeleteTravelerEvent, DeleteTravelerState> {
  final DeleteTravelerUseCase _deleteTravelerUseCase;

  DeleteTravelerBloc(this._deleteTravelerUseCase) : super(DeleteTravelerInitialState()) {
    on<SubmitDeleteTravelerEvent>(_onSubmitDeleteTraveler);
  }

  Future<void> _onSubmitDeleteTraveler(SubmitDeleteTravelerEvent event, Emitter<DeleteTravelerState> emit) async {
    emit(DeleteTravelerLoadingState());

    final result = await _deleteTravelerUseCase(event.id);

    result.fold(
      (failure) => emit(DeleteTravelerFailureState(message: failure.message)),
      (data) => emit(DeleteTravelerSuccessState(deleteTravelerEntities: data)),
    );
  }
}
