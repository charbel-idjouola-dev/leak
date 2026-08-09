import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/message.dart';
import '../../domain/usecases/auto_delete_message.dart';
import '../../domain/usecases/receive_message.dart';
import '../../domain/usecases/send_message.dart';
import 'messaging_event.dart';
import 'messaging_state.dart';

class MessagingBloc extends Bloc<MessagingEvent, MessagingState> {
  MessagingBloc({
    required SendMessage sendMessage,
    required ReceiveMessage receiveMessage,
    required AutoDeleteMessage autoDeleteMessage,
  }) : _sendMessage = sendMessage,
       _autoDeleteMessage = autoDeleteMessage,
       super(const MessagingIdle()) {
    on<SendMessageRequested>(_onSend);
    on<MessageReceivedInternal>(_onReceived);
    on<MessageExpiredInternal>(_onExpired);
    on<DismissMessageRequested>(_onDismiss);

    _incomingSubscription = receiveMessage().listen(
      (message) => add(MessageReceivedInternal(message)),
    );
    _expiredSubscription = autoDeleteMessage.expiredMessageIds.listen(
      (id) => add(MessageExpiredInternal(id)),
    );
  }

  final SendMessage _sendMessage;
  final AutoDeleteMessage _autoDeleteMessage;
  late final StreamSubscription<Message> _incomingSubscription;
  late final StreamSubscription<String> _expiredSubscription;

  Future<void> _onSend(
    SendMessageRequested event,
    Emitter<MessagingState> emit,
  ) async {
    emit(const MessageSending());
    try {
      await _sendMessage(
        recipientDeviceId: event.recipientDeviceId,
        recipientFcmToken: event.recipientFcmToken,
        sharedSecretBytes: event.sharedSecretBytes,
        plainText: event.plainText,
      );
      emit(const MessageSent());
    } catch (e) {
      emit(MessageSendFailed('Envoi impossible : $e'));
    }
  }

  void _onReceived(
    MessageReceivedInternal event,
    Emitter<MessagingState> emit,
  ) {
    emit(MessagePopupVisible(event.message));
  }

  void _onExpired(MessageExpiredInternal event, Emitter<MessagingState> emit) {
    final currentState = state;
    if (currentState is MessagePopupVisible &&
        currentState.message.id == event.messageId) {
      emit(const MessagingIdle());
    }
  }

  void _onDismiss(DismissMessageRequested event, Emitter<MessagingState> emit) {
    _autoDeleteMessage(event.messageId);
    emit(const MessagingIdle());
  }

  @override
  Future<void> close() {
    _incomingSubscription.cancel();
    _expiredSubscription.cancel();
    return super.close();
  }
}
