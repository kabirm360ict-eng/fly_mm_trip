import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/usecases/get_hotel_rooms_usecase.dart';
import 'hotel_rooms_event.dart';
import 'hotel_rooms_state.dart';

@injectable
class HotelRoomsBloc extends Bloc<HotelRoomsEvent, HotelRoomsState> {
  final GetHotelRoomsUsecase _getHotelRoomsUsecase;

  HotelRoomsBloc(this._getHotelRoomsUsecase) : super(HotelRoomsInitialState()) {
    on<GetHotelRoomsEvent>((event, emit) async {
      emit(HotelRoomsLoadingState());
      final result = await _getHotelRoomsUsecase(event.params);
      result.fold(
        (failure) => emit(HotelRoomsFailureState(failure.message)),
        (response) => emit(HotelRoomsSuccessState(response)),
      );
    });
  }
}
