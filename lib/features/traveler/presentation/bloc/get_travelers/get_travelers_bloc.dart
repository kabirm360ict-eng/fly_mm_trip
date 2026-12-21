import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/entities/get_travelers_entities.dart';
import '../../../domain/usecases/get_travelers_usecase.dart';

part 'get_travelers_event.dart';
part 'get_travelers_state.dart';

@injectable
class GetTravelersBloc extends Bloc<GetTravelersEvent, GetTravelersState> {
  final GetTravelersUsecase getTravelersUsecase;

  GetTravelersBloc(this.getTravelersUsecase) : super(GetTravelersInitialState()) {
    on<FetchGetTravelersEvent>(_onFetchGetTravelers);
  }

  Future<void> _onFetchGetTravelers(FetchGetTravelersEvent event, Emitter<GetTravelersState> emit) async {
    emit(GetTravelersLoadingState());
    final result = await getTravelersUsecase(skip: event.skip, limit: event.limit);
    result.fold(
      (failure) => emit(GetTravelersFailureState(message: failure.message)),
      (response) => emit(GetTravelersSuccessState(getTravelersEntities: response)),
    );
  }
}
