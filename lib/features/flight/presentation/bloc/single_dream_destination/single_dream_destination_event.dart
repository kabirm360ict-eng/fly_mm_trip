import 'package:equatable/equatable.dart';

abstract class SingleDreamDestinationEvent extends Equatable {
  const SingleDreamDestinationEvent();

  @override
  List<Object> get props => [];
}

class GetSingleDreamDestinationEvent extends SingleDreamDestinationEvent {
  final dynamic id;

  const GetSingleDreamDestinationEvent({required this.id});

  @override
  List<Object> get props => [id];
}
