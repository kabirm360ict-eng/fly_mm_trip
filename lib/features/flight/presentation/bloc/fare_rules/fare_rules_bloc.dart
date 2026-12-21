import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/usecases/get_fare_rules_usecase.dart';
import 'fare_rules_event.dart';
import 'fare_rules_state.dart';

@injectable
class FareRulesBloc extends Bloc<FareRulesEvent, FareRulesState> {
  final GetFareRulesUsecase getFareRulesUsecase;

  FareRulesBloc({required this.getFareRulesUsecase})
    : super(FareRulesInitialState()) {
    on<GetFareRulesEvent>((event, emit) async {
      emit(FareRulesLoadingState());
      final result = await getFareRulesUsecase(
        searchId: event.searchId,
        flightId: event.flightId,
      );
      result.fold(
        (failure) => emit(FareRulesFailureState(message: failure.message)),
        (success) => emit(FareRulesSuccessState(fareRules: success)),
      );
    });
  }
}
