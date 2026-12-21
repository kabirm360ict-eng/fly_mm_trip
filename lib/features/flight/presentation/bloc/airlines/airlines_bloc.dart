import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/entities/airlines_response_entities.dart';
import '../../../domain/usecases/airlines_usecase.dart';

part 'airlines_event.dart';
part 'airlines_state.dart';

@injectable
class AirlinesBloc extends Bloc<AirlinesEvent, AirlinesState> {
  final AirlinesUsecase getAirlinesUsecase;

  AirlinesBloc(this.getAirlinesUsecase) : super(AirlinesInitial()) {
    on<GetAirlinesEvent>(_onGetAirlines);
  }

  Future<void> _onGetAirlines(GetAirlinesEvent event, Emitter<AirlinesState> emit) async {
    emit(AirlinesLoadingState());
    final result = await getAirlinesUsecase(skip: event.skip, limit: event.limit, name: event.name, code: event.code);
    result.fold(
      (failure) => emit(AirlinesFailureState(message: failure.message)),
      (response) => emit(AirlinesSuccessState(airlinesResponseEntities: response)),
    );
  }
}
