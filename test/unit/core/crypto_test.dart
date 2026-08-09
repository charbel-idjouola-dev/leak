import 'package:flutter_test/flutter_test.dart';
import 'package:leak/core/crypto/encryption_service.dart';
import 'package:leak/core/crypto/key_derivation.dart';

void main() {
  group('EncryptionService', () {
    late EncryptionService service;

    setUp(() {
      service = EncryptionService();
    });

    test('encrypt/decrypt round trip returns the original plaintext', () async {
      final aliceKeyPair = await service.generateKeyPair();
      final bobKeyPair = await service.generateKeyPair();

      final alicePublicKey = await aliceKeyPair.extractPublicKey();
      final bobPublicKey = await bobKeyPair.extractPublicKey();

      final aliceSharedSecret = await service.computeSharedSecret(
        keyPair: aliceKeyPair,
        remotePublicKey: bobPublicKey,
      );
      final bobSharedSecret = await service.computeSharedSecret(
        keyPair: bobKeyPair,
        remotePublicKey: alicePublicKey,
      );

      const message = 'Ceci est un message ephemere';
      final payload = await service.encrypt(message, aliceSharedSecret);
      final decrypted = await service.decrypt(payload, bobSharedSecret);

      expect(decrypted, message);
    });

    test(
      'two encryptions of the same plaintext use different nonces',
      () async {
        final keyPair = await service.generateKeyPair();
        final publicKey = await keyPair.extractPublicKey();
        final sharedSecret = await service.computeSharedSecret(
          keyPair: keyPair,
          remotePublicKey: publicKey,
        );

        final first = await service.encrypt('hello', sharedSecret);
        final second = await service.encrypt('hello', sharedSecret);

        expect(first.nonce, isNot(equals(second.nonce)));
      },
    );

    test('decrypting with the wrong key throws', () async {
      final aliceKeyPair = await service.generateKeyPair();
      final bobKeyPair = await service.generateKeyPair();
      final eveKeyPair = await service.generateKeyPair();

      final alicePublicKey = await aliceKeyPair.extractPublicKey();
      final bobPublicKey = await bobKeyPair.extractPublicKey();
      final evePublicKey = await eveKeyPair.extractPublicKey();

      final aliceSharedSecret = await service.computeSharedSecret(
        keyPair: aliceKeyPair,
        remotePublicKey: bobPublicKey,
      );
      final eveSharedSecret = await service.computeSharedSecret(
        keyPair: eveKeyPair,
        remotePublicKey: alicePublicKey,
      );
      // Sanity check: Eve's secret must differ from Bob's.
      expect(evePublicKey, isNot(equals(bobPublicKey)));

      final payload = await service.encrypt('secret', aliceSharedSecret);

      expect(
        () => service.decrypt(payload, eveSharedSecret),
        throwsA(anything),
      );
    });

    test('payload survives a toJsonMap/fromJsonMap round trip', () async {
      final keyPair = await service.generateKeyPair();
      final publicKey = await keyPair.extractPublicKey();
      final sharedSecret = await service.computeSharedSecret(
        keyPair: keyPair,
        remotePublicKey: publicKey,
      );

      final original = await service.encrypt('roundtrip', sharedSecret);
      final rebuilt = EncryptedPayload.fromJsonMap(original.toJsonMap());
      final decrypted = await service.decrypt(rebuilt, sharedSecret);

      expect(decrypted, 'roundtrip');
    });
  });

  group('KeyDerivationService', () {
    late KeyDerivationService kdf;

    setUp(() {
      kdf = KeyDerivationService();
    });

    test('deriving with the same password and salt is deterministic', () async {
      final first = await kdf.deriveKeyFromPassword('correct horse battery');
      final second = await kdf.deriveKeyFromPasswordWithSalt(
        'correct horse battery',
        first.salt,
      );

      final firstBytes = await first.key.extractBytes();
      final secondBytes = await second.extractBytes();
      expect(firstBytes, secondBytes);
    });

    test('different passwords derive different keys', () async {
      final salt = (await kdf.deriveKeyFromPassword('seed')).salt;
      final keyA = await kdf.deriveKeyFromPasswordWithSalt('password-a', salt);
      final keyB = await kdf.deriveKeyFromPasswordWithSalt('password-b', salt);

      expect(
        await keyA.extractBytes(),
        isNot(equals(await keyB.extractBytes())),
      );
    });
  });
}
