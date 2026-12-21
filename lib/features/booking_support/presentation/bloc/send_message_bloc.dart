import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/send_message_response_entities.dart';
import '../../domain/usecases/send_message_usecase.dart';
part 'send_message_event.dart';
part 'send_message_state.dart';

@injectable
class SendMessageBloc extends Bloc<SendMessageEvent, SendMessageState> {
  final SendMessageUseCase _sendMessageUseCase;

  SendMessageBloc(this._sendMessageUseCase) : super(SendMessageInitialState()) {
    on<SubmitSendMessageEvent>(_onSubmitSendMessage);
  }

  Future<void> _onSubmitSendMessage(SubmitSendMessageEvent event, Emitter<SendMessageState> emit) async {
    emit(SendMessageLoadingState());
    final result = await _sendMessageUseCase(id: event.id, body: event.body, files: event.files);
    result.fold(
      (failure) => emit(SendMessageFailureState(message: failure.message)),
      (responseEntities) => emit(SendMessageSuccessState(responseEntities: responseEntities)),
    );
  }
}
