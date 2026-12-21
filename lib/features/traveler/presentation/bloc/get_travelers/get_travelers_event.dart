part of 'get_travelers_bloc.dart';

abstract class GetTravelersEvent extends Equatable {
  const GetTravelersEvent();

  @override
  List<Object?> get props => [];
}

class FetchGetTravelersEvent extends GetTravelersEvent {
  final int skip;
  final int limit;

  const FetchGetTravelersEvent({this.skip = 0, this.limit = 10});

  @override
  List<Object?> get props => [skip, limit];
}
