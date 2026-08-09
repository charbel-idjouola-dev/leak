import 'package:leak/features/pairing/domain/entities/paired_device.dart';

abstract class PairingState {
  const PairingState();
}

class PairingInitial extends PairingState {
  const PairingInitial();
}

class GeneratingCode extends PairingState {
  const GeneratingCode();
}

class QrCodeGenerated extends PairingState {
  const QrCodeGenerated({required this.qrData, required this.fingerprint});

  final String qrData;
  final String fingerprint;
}

/// The scanned peer payload passed cryptographic validation; waiting
/// for the human to visually confirm both fingerprints match before
/// trusting the pairing. Still carries this device's own QR/fingerprint
/// (unchanged from [QrCodeGenerated]) so it stays on screen — the peer
/// may not have scanned it back yet, and both sides scanning each
/// other is required for messages to decrypt in both directions.
class WaitingValidation extends PairingState {
  const WaitingValidation({
    required this.qrData,
    required this.localFingerprint,
    required this.pairedDevice,
  });

  final String qrData;
  final String localFingerprint;
  final PairedDevice pairedDevice;
}

/// Confirmed on this device. Still carries the QR/fingerprint so it
/// keeps displaying — the peer may need to scan it independently to
/// complete their own side of the handshake.
class PairingSuccess extends PairingState {
  const PairingSuccess({required this.qrData, required this.pairedDevice});

  final String qrData;
  final PairedDevice pairedDevice;
}

class PairingError extends PairingState {
  const PairingError(this.message);

  final String message;
}
