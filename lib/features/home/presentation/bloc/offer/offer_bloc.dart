import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/entities/offer_response_entities.dart';
import '../../../domain/usecases/get_offer_usecase.dart';

part 'offer_event.dart';
part 'offer_state.dart';

@injectable
class OfferBloc extends Bloc<OfferEvent, OfferState> {
  final GetOfferUsecase getOfferUsecase;

  OfferBloc(this.getOfferUsecase) : super(OfferInitial()) {
    on<GetOfferEvent>(_onGetOffer);
  }

  Future<void> _onGetOffer(GetOfferEvent event, Emitter<OfferState> emit) async {
    emit(OfferLoadingState());
    final result = await getOfferUsecase(skip: event.skip, limit: event.limit);
    result.fold(
      (failure) => emit(OfferFailureState(message: failure.message)),
      (response) => emit(OfferSuccessState(offerResponseEntities: response)),
    );
  }
}
