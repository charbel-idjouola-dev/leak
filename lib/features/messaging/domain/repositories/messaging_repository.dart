import '../entities/message.dart';

abstract class MessagingRepository {
  /// Encrypts [plainText] for the recipient and delivers it through
  /// the relay (see server/, Phase 4 — a client can never call the FCM
  /// send API directly without embedding a privileged server key).
  Future<void> sendMessage({
    required String recipientDeviceId,
    required String recipientFcmToken,
    required List<int> sharedSecretBytes,
    required String plainText,
  });

  /// Messages decrypted from incoming FCM notifications.
  Stream<Message> get incomingMessages;

  /// Fires with a message id once its auto-delete timer has expired.
  Stream<String> get expiredMessageIds;

  /// Wipes a message from memory immediately (user closed it, or
  /// swiped away the notification).
  void deleteMessage(String messageId);

  /// Registers the shared secret needed to decrypt messages from
  /// [peerDeviceId]. Must be called once pairing completes, before any
  /// message from that peer can be decrypted.
  void registerSharedSecret(String peerDeviceId, List<int> sharedSecretBytes);
}
