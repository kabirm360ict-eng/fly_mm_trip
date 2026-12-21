part of 'review_bloc.dart';

sealed class ReviewEvent extends Equatable {
  const ReviewEvent();

  @override
  List<Object?> get props => [];
}

class GetReviewEvent extends ReviewEvent {
  final dynamic skip;
  final dynamic limit;

  const GetReviewEvent({this.skip, this.limit});

  @override
  List<Object?> get props => [skip, limit];
}
