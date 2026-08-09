import 'package:flutter_test/flutter_test.dart';
import 'package:leak/core/pairing/fingerprint_validator.dart';
import 'package:leak/core/pairing/pairing_manager.dart';
import 'package:leak/core/pairing/qr_code_generator.dart';

void main() {
  group('PairingManager', () {
    late PairingManager alice;
    late PairingManager bob;

    setUp(() {
      alice = PairingManager();
      bob = PairingManager();
    });

    test(
      'startPairing carries the given device id and a 4-character fingerprint',
      () async {
        final result = await alice.startPairing(
          localDeviceId: 'alice-device-id',
          localFcmToken: 'alice-fcm-token',
        );

        expect(result.identity.deviceId, 'alice-device-id');
        expect(result.identity.fingerprint.length, 4);
      },
    );

    test('reuses the same device id across sessions (must match the id used '
        'as senderId on outgoing messages, or peers can never look up the '
        'shared secret to decrypt them)', () async {
      final first = await alice.startPairing(
        localDeviceId: 'alice-device-id',
        localFcmToken: 'alice-fcm-token',
      );
      final second = await alice.startPairing(
        localDeviceId: 'alice-device-id',
        localFcmToken: 'alice-fcm-token',
      );

      expect(first.identity.deviceId, second.identity.deviceId);
    });

    test(
      'completePairing succeeds with a valid scanned payload and yields a shared secret',
      () async {
        final aliceSession = await alice.startPairing(
          localDeviceId: 'alice-device-id',
          localFcmToken: 'alice-fcm-token',
        );
        final bobSession = await bob.startPairing(
          localDeviceId: 'bob-device-id',
          localFcmToken: 'bob-fcm-token',
        );

        final handshake = await alice.completePairing(
          localIdentity: aliceSession.identity,
          scannedQrData: bobSession.qrData,
        );

        expect(handshake.remoteDeviceId, bobSession.identity.deviceId);
        expect(handshake.remoteFingerprint, bobSession.identity.fingerprint);
        expect(handshake.remoteFcmToken, 'bob-fcm-token');
      },
    );

    test(
      'completePairing derives reciprocal shared secrets on both sides',
      () async {
        final aliceSession = await alice.startPairing(
          localDeviceId: 'alice-device-id',
          localFcmToken: 'alice-fcm-token',
        );
        final bobSession = await bob.startPairing(
          localDeviceId: 'bob-device-id',
          localFcmToken: 'bob-fcm-token',
        );

        final aliceHandshake = await alice.completePairing(
          localIdentity: aliceSession.identity,
          scannedQrData: bobSession.qrData,
        );
        final bobHandshake = await bob.completePairing(
          localIdentity: bobSession.identity,
          scannedQrData: aliceSession.qrData,
        );

        final aliceSecretBytes = await aliceHandshake.sharedSecret
            .extractBytes();
        final bobSecretBytes = await bobHandshake.sharedSecret.extractBytes();
        expect(aliceSecretBytes, bobSecretBytes);
      },
    );

    test(
      'completePairing rejects a payload whose fingerprint was tampered with',
      () async {
        final aliceSession = await alice.startPairing(
          localDeviceId: 'alice-device-id',
          localFcmToken: 'alice-fcm-token',
        );
        final bobSession = await bob.startPairing(
          localDeviceId: 'bob-device-id',
          localFcmToken: 'bob-fcm-token',
        );

        final generator = QrCodeGenerator();
        final original = generator.decode(bobSession.qrData);
        final wrongFirstChar = original.fingerprint[0] == 'A' ? 'B' : 'A';
        final tamperedQrData = generator.encode(
          PairingQrPayload(
            deviceId: original.deviceId,
            publicKey: original.publicKey,
            fingerprint: '$wrongFirstChar${original.fingerprint.substring(1)}',
            fcmToken: original.fcmToken,
          ),
        );

        expect(
          () => alice.completePairing(
            localIdentity: aliceSession.identity,
            scannedQrData: tamperedQrData,
          ),
          throwsA(isA<PairingValidationException>()),
        );
      },
    );
  });

  group('FingerprintValidator', () {
    final validator = FingerprintValidator();

    test('computeFingerprint is deterministic for the same key', () async {
      final key = List<int>.generate(32, (i) => i);

      final first = await validator.computeFingerprint(key);
      final second = await validator.computeFingerprint(key);

      expect(first, second);
      expect(first.length, 4);
    });

    test(
      'verify returns false for a fingerprint that does not match the key',
      () async {
        final key = List<int>.generate(32, (i) => i);
        final actual = await validator.computeFingerprint(key);
        final wrongFirstChar = actual[0] == 'A' ? 'B' : 'A';
        final tampered = '$wrongFirstChar${actual.substring(1)}';

        final isValid = await validator.verify(key, tampered);

        expect(isValid, isFalse);
      },
    );
  });
}
