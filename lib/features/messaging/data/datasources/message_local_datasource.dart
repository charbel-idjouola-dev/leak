import 'dart:async';

import 'package:cryptography/cryptography.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:leak/core/crypto/encryption_service.dart';
import 'package:leak/core/fcm/notification_handler.dart';
import 'package:leak/core/logger/logger_service.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/message.dart';

/// Ephemeral, RAM-only store of decrypted incoming messages. No entry
/// here is ever written to disk; [delete] and the auto-expire timer
/// (wired through [NotificationHandler]) are the only ways a message
/// leaves memory.
class MessageLocalDataSource {
  MessageLocalDataSource({
    required EncryptionService encryptionService,
    LoggerService? logger,
    Uuid? uuidGenerator,
    Duration autoDeleteDuration = const Duration(seconds: 60),
  }) : _logger = logger ?? LoggerService(),
       _uuidGenerator = uuidGenerator ?? const Uuid() {
    _notificationHandler = NotificationHandler(
      encryptionService: encryptionService,
      sharedSecretLookup: (senderId) async => _knownSecrets[senderId],
      logger: _logger,
      autoDeleteDuration: autoDeleteDuration,
    );
    _notificationHandler.onDecrypted = _handleDecrypted;
    _notificationHandler.onExpired = _handleExpired;
  }

  final LoggerService _logger;
  final Uuid _uuidGenerator;
  late final NotificationHandler _notificationHandler;

  final Map<String, SecretKey> _knownSecrets = {};
  final Map<String, Message> _messages = {};
  // Last received message id per sender — sufficient for this app's
  // one-shot-popup model where a peer has at most one live message at
  // a time; a multi-message inbox would need id-based expiry instead.
  final Map<String, String> _lastMessageIdBySender = {};

  final StreamController<Message> _incomingController =
      StreamController.broadcast();
  final StreamController<String> _expiredController =
      StreamController.broadcast();

  Stream<Message> get incomingMessages => _incomingController.stream;
  Stream<String> get expiredMessageIds => _expiredController.stream;

  /// Feed for `FcmService.onMessage` — routes every incoming push
  /// through decryption.
  Future<void> handleRemoteMessage(RemoteMessage message) =>
      _notificationHandler.handle(message);

  void registerSharedSecret(String peerDeviceId, List<int> sharedSecretBytes) {
    _knownSecrets[peerDeviceId] = SecretKeyData(sharedSecretBytes);
  }

  void _handleDecrypted(String senderDeviceId, String plainText) {
    final id = _uuidGenerator.v4();
    final message = Message(
      id: id,
      peerDeviceId: senderDeviceId,
      plainText: plainText,
      direction: MessageDirection.received,
      timestamp: DateTime.now(),
    );
    _messages[id] = message;
    _lastMessageIdBySender[senderDeviceId] = id;
    _incomingController.add(message);
    _logger.debug('Message decrypted', tag: 'MessageLocalDataSource');
  }

  void _handleExpired(String senderDeviceId) {
    final id = _lastMessageIdBySender.remove(senderDeviceId);
    if (id != null) {
      delete(id);
    }
  }

  void delete(String messageId) {
    if (_messages.remove(messageId) != null) {
      _expiredController.add(messageId);
      _logger.debug('Message wiped from memory', tag: 'MessageLocalDataSource');
    }
  }

  void dispose() {
    _incomingController.close();
    _expiredController.close();
  }
}
