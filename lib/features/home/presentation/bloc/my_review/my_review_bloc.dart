import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/entities/get_review_response_entities.dart';
import '../../../domain/usecases/get_my_reviews_usecase.dart';

part 'my_review_event.dart';
part 'my_review_state.dart';

@injectable
class MyReviewBloc extends Bloc<MyReviewEvent, MyReviewState> {
  final GetMyReviewsUseCase getMyReviewsUseCase;

  MyReviewBloc(this.getMyReviewsUseCase) : super(MyReviewInitial()) {
    on<GetMyReviewEvent>(_onGetMyReview);
  }

  Future<void> _onGetMyReview(GetMyReviewEvent event, Emitter<MyReviewState> emit) async {
    emit(MyReviewLoadingState());
    final result = await getMyReviewsUseCase(skip: event.skip, limit: event.limit);
    result.fold(
      (failure) => emit(MyReviewFailureState(message: failure.message)),
      (response) => emit(MyReviewSuccessState(getReviewResponseEntities: response)),
    );
  }
}
