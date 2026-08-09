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
/// trusting the pairing.
class WaitingValidation extends PairingState {
  const WaitingValidation({
    required this.localFingerprint,
    required this.pairedDevice,
  });

  final String localFingerprint;
  final PairedDevice pairedDevice;
}

class PairingSuccess extends PairingState {
  const PairingSuccess(this.pairedDevice);

  final PairedDevice pairedDevice;
}

class PairingError extends PairingState {
  const PairingError(this.message);

  final String message;
}
