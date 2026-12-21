part of 'review_bloc.dart';

sealed class ReviewState extends Equatable {
  const ReviewState();

  @override
  List<Object?> get props => [];
}

final class ReviewInitial extends ReviewState {}

final class ReviewLoadingState extends ReviewState {}

final class ReviewSuccessState extends ReviewState {
  final GetReviewResponseEntities getReviewResponseEntities;

  const ReviewSuccessState({required this.getReviewResponseEntities});

  @override
  List<Object?> get props => [getReviewResponseEntities];
}

final class ReviewFailureState extends ReviewState {
  final String message;

  const ReviewFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}
