import 'dart:convert';

/// Data carried by a pairing QR code: the peer's ephemeral device id,
/// its X25519 public key (base64), and its fingerprint.
class PairingQrPayload {
  PairingQrPayload({
    required this.deviceId,
    required this.publicKey,
    required this.fingerprint,
  });

  final String deviceId;
  final String publicKey;
  final String fingerprint;

  factory PairingQrPayload.fromJson(String source) {
    final map = jsonDecode(source) as Map<String, dynamic>;
    return PairingQrPayload(
      deviceId: map['id'] as String,
      publicKey: map['pk'] as String,
      fingerprint: map['fp'] as String,
    );
  }

  String toQrData() =>
      jsonEncode({'id': deviceId, 'pk': publicKey, 'fp': fingerprint});
}

/// Encodes/decodes a [PairingQrPayload] to and from the raw string
/// rendered into (or scanned from) a QR code.
class QrCodeGenerator {
  String encode(PairingQrPayload payload) => payload.toQrData();

  PairingQrPayload decode(String qrData) => PairingQrPayload.fromJson(qrData);
}
