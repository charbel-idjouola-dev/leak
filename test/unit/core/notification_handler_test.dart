import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak/core/crypto/encryption_service.dart';
import 'package:leak/core/fcm/notification_handler.dart';

void main() {
  group('NotificationHandler', () {
    late EncryptionService encryptionService;

    setUp(() {
      encryptionService = EncryptionService();
    });

    test(
      'decrypts a well-formed message, forwards plaintext, then expires it',
      () async {
        final aliceKeyPair = await encryptionService.generateKeyPair();
        final bobKeyPair = await encryptionService.generateKeyPair();
        final alicePublicKey = await aliceKeyPair.extractPublicKey();
        final bobPublicKey = await bobKeyPair.extractPublicKey();

        final senderSecret = await encryptionService.computeSharedSecret(
          keyPair: aliceKeyPair,
          remotePublicKey: bobPublicKey,
        );
        final receiverSecret = await encryptionService.computeSharedSecret(
          keyPair: bobKeyPair,
          remotePublicKey: alicePublicKey,
        );

        final payload = await encryptionService.encrypt(
          'hello bob',
          senderSecret,
        );

        final handler = NotificationHandler(
          encryptionService: encryptionService,
          sharedSecretLookup: (senderId) async =>
              senderId == 'alice-id' ? receiverSecret : null,
          autoDeleteDuration: const Duration(milliseconds: 20),
        );

        String? receivedFrom;
        String? receivedText;
        handler.onDecrypted = (senderId, text) {
          receivedFrom = senderId;
          receivedText = text;
        };

        String? expiredFor;
        handler.onExpired = (senderId) => expiredFor = senderId;

        final message = RemoteMessage(
          data: {
            'senderId': 'alice-id',
            'payload': jsonEncode(payload.toJsonMap()),
          },
        );

        await handler.handle(message);

        expect(receivedFrom, 'alice-id');
        expect(receivedText, 'hello bob');

        await Future<void>.delayed(const Duration(milliseconds: 50));
        expect(expiredFor, 'alice-id');
      },
    );

    test('drops a message from an unknown sender', () async {
      final handler = NotificationHandler(
        encryptionService: encryptionService,
        sharedSecretLookup: (_) async => null,
      );

      var called = false;
      handler.onDecrypted = (_, _) => called = true;

      final message = RemoteMessage(
        data: {'senderId': 'stranger', 'payload': '{}'},
      );

      await handler.handle(message);

      expect(called, isFalse);
    });

    test('drops a malformed message missing required fields', () async {
      final handler = NotificationHandler(
        encryptionService: encryptionService,
        sharedSecretLookup: (_) async =>
            throw StateError('should not be called'),
      );

      final message = RemoteMessage(data: {'senderId': 'alice-id'});

      await handler.handle(message);
    });
  });
}
