import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/entities/dream_destination_entities.dart';
import '../../../domain/usecases/dream_destination_usecase.dart';
part 'dream_destination_event.dart';
part 'dream_destination_state.dart';

@injectable
class DreamDestinationBloc
    extends Bloc<DreamDestinationEvent, DreamDestinationState> {
  final DreamDestinationUsecase dreamDestinationUsecase;

  DreamDestinationBloc(this.dreamDestinationUsecase)
    : super(DreamDestinationInitial()) {
    on<GetDreamDestinationsEvent>(_onGetDreamDestinations);
  }

  Future<void> _onGetDreamDestinations(
    GetDreamDestinationsEvent event,
    Emitter<DreamDestinationState> emit,
  ) async {
    emit(DreamDestinationLoadingState());
    final result = await dreamDestinationUsecase();
    result.fold(
      (failure) => emit(DreamDestinationFailureState(message: failure.message)),
      (response) => emit(
        DreamDestinationSuccessState(dreamDestinationEntities: response),
      ),
    );
  }
}
