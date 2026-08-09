import 'dart:convert';

/// Data carried by a pairing QR code: the peer's ephemeral device id,
/// its X25519 public key (base64), its fingerprint, and its FCM
/// token. The token travels alongside the key exchange — already
/// authenticated by the fingerprint check — so messaging works with
/// no backend at all (Phase 4's relay stays optional).
class PairingQrPayload {
  PairingQrPayload({
    required this.deviceId,
    required this.publicKey,
    required this.fingerprint,
    required this.fcmToken,
  });

  final String deviceId;
  final String publicKey;
  final String fingerprint;
  final String fcmToken;

  factory PairingQrPayload.fromJson(String source) {
    final map = jsonDecode(source) as Map<String, dynamic>;
    return PairingQrPayload(
      deviceId: map['id'] as String,
      publicKey: map['pk'] as String,
      fingerprint: map['fp'] as String,
      fcmToken: map['tk'] as String,
    );
  }

  String toQrData() => jsonEncode({
    'id': deviceId,
    'pk': publicKey,
    'fp': fingerprint,
    'tk': fcmToken,
  });
}

/// Encodes/decodes a [PairingQrPayload] to and from the raw string
/// rendered into (or scanned from) a QR code.
class QrCodeGenerator {
  String encode(PairingQrPayload payload) => payload.toQrData();

  PairingQrPayload decode(String qrData) => PairingQrPayload.fromJson(qrData);
}
