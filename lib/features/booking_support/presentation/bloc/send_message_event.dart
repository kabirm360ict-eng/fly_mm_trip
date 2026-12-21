part of 'send_message_bloc.dart';

sealed class SendMessageEvent extends Equatable {
  const SendMessageEvent();

  @override
  List<Object?> get props => [];
}

class SubmitSendMessageEvent extends SendMessageEvent {
  final dynamic id;
  final Map<String, dynamic>? body;
  final Map<String, String>? files;

  const SubmitSendMessageEvent({required this.id, this.body, this.files});

  @override
  List<Object?> get props => [id, body, files];
}
