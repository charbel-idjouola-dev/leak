import 'dart:convert';

import 'package:cryptography/cryptography.dart';

import '../crypto/encryption_service.dart';
import 'fingerprint_validator.dart';
import 'qr_code_generator.dart';

/// This device's own ephemeral identity for one pairing session: a
/// UUID and an X25519 keypair, generated fresh and never persisted to
/// disk.
class LocalPairingIdentity {
  LocalPairingIdentity({
    required this.deviceId,
    required this.keyPair,
    required this.fingerprint,
  });

  final String deviceId;
  final SimpleKeyPair keyPair;
  final String fingerprint;
}

/// Result of successfully validating a peer's scanned QR payload:
/// their identity plus the shared secret derived via X25519.
class PairingHandshakeResult {
  PairingHandshakeResult({
    required this.remoteDeviceId,
    required this.remoteFingerprint,
    required this.remoteFcmToken,
    required this.sharedSecret,
  });

  final String remoteDeviceId;
  final String remoteFingerprint;
  final String remoteFcmToken;
  final SecretKey sharedSecret;
}

class PairingValidationException implements Exception {
  PairingValidationException(this.message);

  final String message;

  @override
  String toString() => 'PairingValidationException: $message';
}

/// Orchestrates the pairing handshake: generating this device's
/// ephemeral identity, and validating a scanned peer payload to
/// produce a shared secret for message encryption.
class PairingManager {
  PairingManager({
    EncryptionService? encryptionService,
    FingerprintValidator? fingerprintValidator,
    QrCodeGenerator? qrCodeGenerator,
  }) : _encryptionService = encryptionService ?? EncryptionService(),
       _fingerprintValidator = fingerprintValidator ?? FingerprintValidator(),
       _qrCodeGenerator = qrCodeGenerator ?? QrCodeGenerator();

  final EncryptionService _encryptionService;
  final FingerprintValidator _fingerprintValidator;
  final QrCodeGenerator _qrCodeGenerator;

  /// Generates a fresh keypair and the QR payload to display for the
  /// peer to scan. [localDeviceId] must be the same stable id this
  /// device uses as the `senderId` on outgoing messages
  /// (`MessagingRepositoryImpl`'s `localDeviceId`) — otherwise the
  /// peer registers the shared secret under one id but sees messages
  /// arrive tagged with another, and silently drops them as unknown.
  /// [localFcmToken] is embedded in the payload so the peer can
  /// message this device without any backend relay.
  Future<({LocalPairingIdentity identity, String qrData})> startPairing({
    required String localDeviceId,
    required String localFcmToken,
  }) async {
    final keyPair = await _encryptionService.generateKeyPair();
    final publicKey = await keyPair.extractPublicKey();
    final fingerprint = await _fingerprintValidator.computeFingerprint(
      publicKey.bytes,
    );

    final identity = LocalPairingIdentity(
      deviceId: localDeviceId,
      keyPair: keyPair,
      fingerprint: fingerprint,
    );

    final qrData = _qrCodeGenerator.encode(
      PairingQrPayload(
        deviceId: localDeviceId,
        publicKey: base64Encode(publicKey.bytes),
        fingerprint: fingerprint,
        fcmToken: localFcmToken,
      ),
    );

    return (identity: identity, qrData: qrData);
  }

  /// Validates a scanned QR payload against the peer's public key and
  /// derives the shared secret. Throws [PairingValidationException] if
  /// the fingerprint doesn't match the public key it was scanned with.
  Future<PairingHandshakeResult> completePairing({
    required LocalPairingIdentity localIdentity,
    required String scannedQrData,
  }) async {
    final payload = _qrCodeGenerator.decode(scannedQrData);
    final remotePublicKeyBytes = base64Decode(payload.publicKey);

    final isValid = await _fingerprintValidator.verify(
      remotePublicKeyBytes,
      payload.fingerprint,
    );
    if (!isValid) {
      throw PairingValidationException(
        'Fingerprint does not match the scanned public key',
      );
    }

    final remotePublicKey = SimplePublicKey(
      remotePublicKeyBytes,
      type: KeyPairType.x25519,
    );

    final sharedSecret = await _encryptionService.computeSharedSecret(
      keyPair: localIdentity.keyPair,
      remotePublicKey: remotePublicKey,
    );

    return PairingHandshakeResult(
      remoteDeviceId: payload.deviceId,
      remoteFingerprint: payload.fingerprint,
      remoteFcmToken: payload.fcmToken,
      sharedSecret: sharedSecret,
    );
  }
}
