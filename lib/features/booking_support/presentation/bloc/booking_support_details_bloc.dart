import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/get_booking_support_details_entities.dart';
import '../../domain/usecases/get_booking_support_details_usecase.dart';

part 'booking_support_details_event.dart';
part 'booking_support_details_state.dart';

@injectable
class BookingSupportDetailsBloc extends Bloc<BookingSupportDetailsEvent, BookingSupportDetailsState> {
  final GetBookingSupportDetailsUseCase _getBookingSupportDetailsUseCase;

  BookingSupportDetailsBloc(this._getBookingSupportDetailsUseCase) : super(BookingSupportDetailsInitialState()) {
    on<GetBookingSupportDetailsEvent>(_onGetBookingSupportDetails);
  }

  Future<void> _onGetBookingSupportDetails(
    GetBookingSupportDetailsEvent event,
    Emitter<BookingSupportDetailsState> emit,
  ) async {
    emit(BookingSupportDetailsLoadingState());
    final result = await _getBookingSupportDetailsUseCase(event.id);
    result.fold(
      (failure) => emit(BookingSupportDetailsFailureState(message: failure.message)),
      (entities) => emit(BookingSupportDetailsSuccessState(bookingSupportDetailsEntities: entities)),
    );
  }
}
