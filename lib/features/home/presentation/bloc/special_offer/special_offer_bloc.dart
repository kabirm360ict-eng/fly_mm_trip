import 'package:fly_mm_trip/features/home/domain/usecases/special_offer_details_usecase.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/entities/special_offer_details_response_entities.dart';
import '../../../domain/entities/special_offer_entities.dart';
import '../../../domain/usecases/get_special_offer_usecase.dart';

part 'special_offer_event.dart';
part 'special_offer_state.dart';

@injectable
class SpecialOfferBloc extends Bloc<SpecialOfferEvent, SpecialOfferState> {
  final GetSpecialOfferUsecase getSpecialOfferUsecase;
  final SpecialOfferDetailsUsecase _specialOfferDetailsUsecase;

  SpecialOfferBloc(this.getSpecialOfferUsecase, this._specialOfferDetailsUsecase) : super(SpecialOfferInitial()) {
    on<GetSpecialOfferEvent>(_onGetSpecialOffer);
    on<GetSpecialOfferDetailsEvent>(_onGetSpecialOfferDetails);
  }

  Future<void> _onGetSpecialOffer(GetSpecialOfferEvent event, Emitter<SpecialOfferState> emit) async {
    emit(SpecialOfferLoadingState());
    final result = await getSpecialOfferUsecase(skip: event.skip, limit: event.limit);
    result.fold(
      (failure) => emit(SpecialOfferFailureState(message: failure.message)),
      (response) => emit(SpecialOfferSuccessState(specialOfferEntities: response)),
    );
  }

  Future<void> _onGetSpecialOfferDetails(GetSpecialOfferDetailsEvent event, Emitter<SpecialOfferState> emit) async {
    emit(SpecialOfferDetailsLoadingState());
    final result = await _specialOfferDetailsUsecase(id: event.id);
    result.fold(
      (failure) => emit(SpecialOfferDetailsFailureState(message: failure.message)),
      (response) => emit(SpecialOfferDetailsSuccessState(specialOfferDetailsResponseEntities: response)),
    );
  }
}
