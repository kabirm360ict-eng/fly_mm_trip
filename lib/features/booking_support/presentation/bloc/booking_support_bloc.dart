import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/get_booking_support_list_entities.dart';
import '../../domain/usecases/get_booking_support_list_usecase.dart';

part 'booking_support_event.dart';
part 'booking_support_state.dart';

@injectable
class BookingSupportBloc extends Bloc<BookingSupportEvent, BookingSupportState> {
  final GetBookingSupportListUseCase _getBookingSupportListUseCase;

  BookingSupportBloc(this._getBookingSupportListUseCase) : super(BookingSupportInitialState()) {
    on<GetBookingSupportListEvent>(_onGetBookingSupportList);
  }

  Future<void> _onGetBookingSupportList(GetBookingSupportListEvent event, Emitter<BookingSupportState> emit) async {
    emit(BookingSupportLoadingState());
    final result = await _getBookingSupportListUseCase();
    result.fold(
      (failure) => emit(BookingSupportFailureState(message: failure.message)),
      (entities) => emit(BookingSupportSuccessState(bookingSupportListEntities: entities)),
    );
  }
}
