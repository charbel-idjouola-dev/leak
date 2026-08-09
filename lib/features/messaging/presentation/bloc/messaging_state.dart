import 'package:leak/features/messaging/domain/entities/message.dart';

abstract class MessagingState {
  const MessagingState();
}

class MessagingIdle extends MessagingState {
  const MessagingIdle();
}

class MessageSending extends MessagingState {
  const MessageSending();
}

class MessageSent extends MessagingState {
  const MessageSent();
}

class MessageSendFailed extends MessagingState {
  const MessageSendFailed(this.error);

  final String error;
}

/// A decrypted message is being shown as an ephemeral, full-screen
/// popup.
class MessagePopupVisible extends MessagingState {
  const MessagePopupVisible(this.message);

  final Message message;
}
