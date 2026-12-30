import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/hotel_search_request_entities.dart';
import '../../../domain/entities/hotel_search_response_entities.dart';
import '../../../domain/usecases/hotel_search_usecase.dart';

part 'hotel_search_event.dart';
part 'hotel_search_state.dart';

@injectable
class HotelSearchBloc extends Bloc<HotelSearchEvent, HotelSearchState> {
  final HotelSearchUsecase _usecase;
  HotelSearchRequestEntities? lastRequest;

  HotelSearchBloc(this._usecase) : super(HotelSearchInitialState()) {
    on<SearchHotelsEvent>(_onSearchHotels);
  }

  Future<void> _onSearchHotels(SearchHotelsEvent event, Emitter<HotelSearchState> emit) async {
    lastRequest = event.request;
    emit(HotelSearchLoadingState());
    final result = await _usecase(event.request);
    result.fold((failure) => emit(HotelSearchFailureState(failure.message)), (response) => emit(HotelSearchSuccessState(response)));
  }
}
