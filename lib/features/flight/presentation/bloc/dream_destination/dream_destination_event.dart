part of 'dream_destination_bloc.dart';

abstract class DreamDestinationEvent extends Equatable {
  const DreamDestinationEvent();

  @override
  List<Object?> get props => [];
}

class GetDreamDestinationsEvent extends DreamDestinationEvent {}
