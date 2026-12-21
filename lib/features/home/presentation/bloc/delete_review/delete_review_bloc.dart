import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/entities/customer_review_response_entities.dart';
import '../../../domain/usecases/delete_review_usecase.dart';

part 'delete_review_event.dart';
part 'delete_review_state.dart';

@injectable
class DeleteReviewBloc extends Bloc<DeleteReviewEvent, DeleteReviewState> {
  final DeleteReviewUsecase deleteReviewUsecase;

  DeleteReviewBloc(this.deleteReviewUsecase) : super(DeleteReviewInitial()) {
    on<DeleteReviewSubmitEvent>(_onDeleteReviewSubmit);
  }

  Future<void> _onDeleteReviewSubmit(DeleteReviewSubmitEvent event, Emitter<DeleteReviewState> emit) async {
    emit(DeleteReviewLoadingState(id: event.id));
    final result = await deleteReviewUsecase(event.id);
    result.fold(
      (failure) => emit(DeleteReviewFailureState(message: failure.message)),
      (response) => emit(DeleteReviewSuccessState(response: response)),
    );
  }
}
