part of 'my_review_bloc.dart';

sealed class MyReviewEvent extends Equatable {
  const MyReviewEvent();

  @override
  List<Object?> get props => [];
}

class GetMyReviewEvent extends MyReviewEvent {
  final dynamic skip;
  final dynamic limit;

  const GetMyReviewEvent({this.skip, this.limit});

  @override
  List<Object?> get props => [skip, limit];
}
