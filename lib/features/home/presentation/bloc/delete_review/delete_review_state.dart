part of 'delete_review_bloc.dart';

sealed class DeleteReviewState extends Equatable {
  const DeleteReviewState();

  @override
  List<Object?> get props => [];
}

final class DeleteReviewInitial extends DeleteReviewState {}

final class DeleteReviewLoadingState extends DeleteReviewState {
  final dynamic id;
  const DeleteReviewLoadingState({this.id});

  @override
  List<Object?> get props => [id];
}

final class DeleteReviewSuccessState extends DeleteReviewState {
  final CustomerReviewResponseEntities response;

  const DeleteReviewSuccessState({required this.response});

  @override
  List<Object?> get props => [response];
}

final class DeleteReviewFailureState extends DeleteReviewState {
  final String message;

  const DeleteReviewFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}
