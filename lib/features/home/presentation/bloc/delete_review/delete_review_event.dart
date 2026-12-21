part of 'delete_review_bloc.dart';

sealed class DeleteReviewEvent extends Equatable {
  const DeleteReviewEvent();

  @override
  List<Object?> get props => [];
}

class DeleteReviewSubmitEvent extends DeleteReviewEvent {
  final dynamic id;

  const DeleteReviewSubmitEvent({required this.id});

  @override
  List<Object?> get props => [id];
}
