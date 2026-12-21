import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/usecases/get_country_usecase.dart';
import 'get_country_event.dart';
import 'get_country_state.dart';

@injectable
class GetCountryBloc extends Bloc<GetCountryEvent, GetCountryState> {
  final GetCountryUseCase _getCountryUseCase;

  GetCountryBloc(this._getCountryUseCase) : super(GetCountryInitialState()) {
    on<FetchGetCountryEvent>((event, emit) async {
      emit(GetCountryLoadingState());
      final result = await _getCountryUseCase(skip: event.skip, limit: event.limit, name: event.name);
      result.fold(
        (failure) => emit(GetCountryFailureState(message: failure.message)),
        (success) => emit(GetCountrySuccessState(getCountryResponse: success)),
      );
    });
  }
}
