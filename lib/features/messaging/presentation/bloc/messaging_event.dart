import 'package:leak/features/messaging/domain/entities/message.dart';

abstract class MessagingEvent {
  const MessagingEvent();
}

class SendMessageRequested extends MessagingEvent {
  const SendMessageRequested({
    required this.recipientDeviceId,
    required this.recipientFcmToken,
    required this.sharedSecretBytes,
    required this.plainText,
  });

  final String recipientDeviceId;
  final String recipientFcmToken;
  final List<int> sharedSecretBytes;
  final String plainText;
}

class MessageReceivedInternal extends MessagingEvent {
  const MessageReceivedInternal(this.message);

  final Message message;
}

class MessageExpiredInternal extends MessagingEvent {
  const MessageExpiredInternal(this.messageId);

  final String messageId;
}

class DismissMessageRequested extends MessagingEvent {
  const DismissMessageRequested(this.messageId);

  final String messageId;
}
