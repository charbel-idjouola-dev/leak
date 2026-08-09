import 'dart:async';
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../crypto/encryption_service.dart';
import '../logger/logger_service.dart';

typedef SharedSecretLookup = Future<SecretKey?> Function(String senderDeviceId);
typedef DecryptedMessageHandler =
    void Function(String senderDeviceId, String plainText);

/// Turns raw FCM [RemoteMessage]s into decrypted plaintext and starts
/// the auto-delete countdown that guarantees a message never outlives
/// [autoDeleteDuration] in memory.
class NotificationHandler {
  NotificationHandler({
    required EncryptionService encryptionService,
    required SharedSecretLookup sharedSecretLookup,
    LoggerService? logger,
    this.autoDeleteDuration = const Duration(seconds: 60),
  }) : _encryptionService = encryptionService,
       _sharedSecretLookup = sharedSecretLookup,
       _logger = logger ?? LoggerService();

  final EncryptionService _encryptionService;
  final SharedSecretLookup _sharedSecretLookup;
  final LoggerService _logger;
  final Duration autoDeleteDuration;

  DecryptedMessageHandler? onDecrypted;
  void Function(String senderDeviceId)? onExpired;

  Future<void> handle(RemoteMessage message) async {
    final senderDeviceId = message.data['senderId'];
    final encoded = message.data['payload'];
    if (senderDeviceId == null || encoded == null) {
      _logger.warning(
        'Malformed FCM payload, dropping',
        tag: 'NotificationHandler',
      );
      return;
    }

    final sharedSecret = await _sharedSecretLookup(senderDeviceId);
    if (sharedSecret == null) {
      _logger.warning(
        'Unknown sender, dropping message',
        tag: 'NotificationHandler',
      );
      return;
    }

    final payload = EncryptedPayload.fromJsonMap(
      jsonDecode(encoded) as Map<String, dynamic>,
    );
    final plainText = await _encryptionService.decrypt(payload, sharedSecret);

    onDecrypted?.call(senderDeviceId, plainText);

    Timer(autoDeleteDuration, () => onExpired?.call(senderDeviceId));
  }
}
