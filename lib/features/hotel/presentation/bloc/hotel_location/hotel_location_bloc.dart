import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/entities/hotel_location_entities.dart';
import '../../../domain/usecases/get_hotel_location_usecase.dart';

part 'hotel_location_event.dart';
part 'hotel_location_state.dart';

@injectable
class HotelLocationBloc extends Bloc<HotelLocationEvent, HotelLocationState> {
  final GetHotelLocationUseCase _getHotelLocationUseCase;

  HotelLocationBloc(this._getHotelLocationUseCase) : super(HotelLocationInitialState()) {
    on<GetHotelLocationEvent>(_onGetHotelLocation);
  }

  Future<void> _onGetHotelLocation(GetHotelLocationEvent event, Emitter<HotelLocationState> emit) async {
    emit(HotelLocationLoadingState());
    
    final result = await _getHotelLocationUseCase(
      skip: event.skip, 
      limit: event.limit, 
      search: event.search
    );

    result.fold(
      (failure) => emit(HotelLocationFailureState(message: failure.message)),
      (responseEntities) => emit(HotelLocationSuccessState(hotelLocationEntities: responseEntities)),
    );
  }
}
