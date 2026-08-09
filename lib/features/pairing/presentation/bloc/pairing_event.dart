abstract class PairingEvent {
  const PairingEvent();
}

/// Generates this device's ephemeral identity and QR code.
class InitiatePairingEvent extends PairingEvent {
  const InitiatePairingEvent();
}

/// A peer's QR code was scanned; cryptographically validates it.
class ScanQrCodeEvent extends PairingEvent {
  const ScanQrCodeEvent(this.qrData);

  final String qrData;
}

/// The user visually confirmed both devices show the same fingerprint.
class ConfirmPairingEvent extends PairingEvent {
  const ConfirmPairingEvent();
}

class ResetPairingEvent extends PairingEvent {
  const ResetPairingEvent();
}
