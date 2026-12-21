import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/entities/get_review_response_entities.dart';
import '../../../domain/usecases/get_review_usecase.dart';

part 'review_event.dart';
part 'review_state.dart';

@injectable
class ReviewBloc extends Bloc<ReviewEvent, ReviewState> {
  final GetReviewUsecase getReviewUsecase;

  ReviewBloc(this.getReviewUsecase) : super(ReviewInitial()) {
    on<GetReviewEvent>(_onGetReview);
  }

  Future<void> _onGetReview(GetReviewEvent event, Emitter<ReviewState> emit) async {
    emit(ReviewLoadingState());
    final result = await getReviewUsecase(skip: event.skip, limit: event.limit);
    result.fold(
      (failure) => emit(ReviewFailureState(message: failure.message)),
      (response) => emit(ReviewSuccessState(getReviewResponseEntities: response)),
    );
  }
}
