import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/usecases/get_hotel_recheck_usecase.dart';
import 'hotel_recheck_event.dart';
import 'hotel_recheck_state.dart';

@injectable
class HotelRecheckBloc extends Bloc<HotelRecheckEvent, HotelRecheckState> {
  final GetHotelRecheckUsecase _getHotelRecheckUsecase;

  HotelRecheckBloc(this._getHotelRecheckUsecase) : super(HotelRecheckInitialState()) {
    on<GetHotelRecheckEvent>((event, emit) async {
      emit(HotelRecheckLoadingState());
      final result = await _getHotelRecheckUsecase(event.params);
      result.fold(
        (failure) => emit(HotelRecheckFailureState(failure.message)),
        (response) => emit(HotelRecheckSuccessState(response)),
      );
    });
  }
}
