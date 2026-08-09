/// A device this one has successfully paired with: enough to encrypt
/// messages to it and address it via FCM. Lives in memory only for
/// the duration of the app session — never persisted to disk.
class PairedDevice {
  const PairedDevice({
    required this.deviceId,
    required this.fingerprint,
    required this.fcmToken,
    required this.sharedSecretBytes,
    required this.pairedAt,
  });

  final String deviceId;
  final String fingerprint;
  final String fcmToken;
  final List<int> sharedSecretBytes;
  final DateTime pairedAt;
}
