part of 'my_review_bloc.dart';

sealed class MyReviewState extends Equatable {
  const MyReviewState();

  @override
  List<Object?> get props => [];
}

final class MyReviewInitial extends MyReviewState {}

final class MyReviewLoadingState extends MyReviewState {}

final class MyReviewSuccessState extends MyReviewState {
  final GetReviewResponseEntities getReviewResponseEntities;

  const MyReviewSuccessState({required this.getReviewResponseEntities});

  @override
  List<Object?> get props => [getReviewResponseEntities];
}

final class MyReviewFailureState extends MyReviewState {
  final String message;

  const MyReviewFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}
