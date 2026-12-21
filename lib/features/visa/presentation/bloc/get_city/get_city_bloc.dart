import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/usecases/get_city_usecase.dart';
import 'get_city_event.dart';
import 'get_city_state.dart';

@injectable
class GetCityBloc extends Bloc<GetCityEvent, GetCityState> {
  final GetCityUsecase getCityUsecase;

  GetCityBloc({required this.getCityUsecase}) : super(GetCityInitialState()) {
    on<FetchCityEvent>((event, emit) async {
      emit(GetCityLoadingState());

      final result = await getCityUsecase.call(countryId: event.countryId);

      result.fold((failure) => emit(GetCityFailureState(failure.message)), (success) => emit(GetCitySuccessState(success)));
    });
  }
}
