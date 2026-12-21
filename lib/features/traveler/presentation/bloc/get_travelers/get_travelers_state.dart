part of 'get_travelers_bloc.dart';

abstract class GetTravelersState extends Equatable {
  const GetTravelersState();

  @override
  List<Object?> get props => [];
}

class GetTravelersInitialState extends GetTravelersState {}

class GetTravelersLoadingState extends GetTravelersState {}

class GetTravelersSuccessState extends GetTravelersState {
  final GetTravelersEntities getTravelersEntities;

  const GetTravelersSuccessState({required this.getTravelersEntities});

  @override
  List<Object?> get props => [getTravelersEntities];
}

class GetTravelersFailureState extends GetTravelersState {
  final String message;

  const GetTravelersFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}
