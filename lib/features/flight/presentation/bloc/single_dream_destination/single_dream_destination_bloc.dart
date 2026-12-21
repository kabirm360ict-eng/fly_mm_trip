import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/usecases/single_dream_destination_usecase.dart';
import 'single_dream_destination_event.dart';
import 'single_dream_destination_state.dart';

@injectable
class SingleDreamDestinationBloc extends Bloc<SingleDreamDestinationEvent, SingleDreamDestinationState> {
  final SingleDreamDestinationUseCase singleDreamDestinationUseCase;

  SingleDreamDestinationBloc(this.singleDreamDestinationUseCase) : super(SingleDreamDestinationInitialState()) {
    on<GetSingleDreamDestinationEvent>((event, emit) async {
      emit(SingleDreamDestinationLoadingState());
      final result = await singleDreamDestinationUseCase(event.id);
      result.fold(
        (failure) => emit(SingleDreamDestinationFailureState(message: failure.message)),
        (destination) => emit(SingleDreamDestinationSuccessState(destination: destination)),
      );
    });
  }
}
