import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/entities/airport_response_entities.dart';
import '../../../domain/usecases/airport_usecase.dart';

part 'airport_event.dart';
part 'airport_state.dart';

@injectable
class AirportBloc extends Bloc<AirportEvent, AirportState> {
  final AirportUsecase getAirportsUsecase;

  AirportBloc(this.getAirportsUsecase) : super(AirportInitial()) {
    on<GetAirportsEvent>(_onGetAirports);
  }

  Future<void> _onGetAirports(
    GetAirportsEvent event,
    Emitter<AirportState> emit,
  ) async {
    emit(AirportLoadingState());
    final result = await getAirportsUsecase(
      skip: event.skip,
      limit: event.limit,
      name: event.name,
      countryId: event.countryId,
    );
    result.fold(
      (failure) => emit(AirportFailureState(message: failure.message)),
      (response) =>
          emit(AirportSuccessState(airportResponseEntities: response)),
    );
  }
}
