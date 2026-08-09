import '../entities/paired_device.dart';

abstract class PairingRepository {
  /// Starts a pairing session: generates this device's ephemeral
  /// identity and the QR payload to display for the peer to scan.
  Future<({String qrData, String fingerprint})> startPairing();

  /// Validates a scanned QR payload against the session started by
  /// [startPairing] and returns the resulting paired device. Throws if
  /// [startPairing] hasn't been called, or if the fingerprint embedded
  /// in the QR payload doesn't match its public key.
  Future<PairedDevice> completePairing(String scannedQrData);

  /// The device paired with in the current session, if any.
  PairedDevice? get currentPairedDevice;
}
