part of 'send_message_bloc.dart';

sealed class SendMessageState extends Equatable {
  const SendMessageState();

  @override
  List<Object?> get props => [];
}

class SendMessageInitialState extends SendMessageState {}

class SendMessageLoadingState extends SendMessageState {}

class SendMessageSuccessState extends SendMessageState {
  final SendMessageResponseEntities responseEntities;

  const SendMessageSuccessState({required this.responseEntities});

  @override
  List<Object?> get props => [responseEntities];
}

class SendMessageFailureState extends SendMessageState {
  final String message;

  const SendMessageFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}
