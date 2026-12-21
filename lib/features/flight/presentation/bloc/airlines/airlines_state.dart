part of 'airlines_bloc.dart';

sealed class AirlinesState extends Equatable {
  const AirlinesState();

  @override
  List<Object?> get props => [];
}

final class AirlinesInitial extends AirlinesState {}

final class AirlinesLoadingState extends AirlinesState {}

final class AirlinesSuccessState extends AirlinesState {
  final AirlinesResponseEntities airlinesResponseEntities;

  const AirlinesSuccessState({required this.airlinesResponseEntities});

  @override
  List<Object?> get props => [airlinesResponseEntities];
}

final class AirlinesFailureState extends AirlinesState {
  final String message;

  const AirlinesFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}
