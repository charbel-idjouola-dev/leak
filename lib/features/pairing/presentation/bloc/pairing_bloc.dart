import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/generate_pairing_code.dart';
import '../../domain/usecases/validate_pairing.dart';
import 'pairing_event.dart';
import 'pairing_state.dart';

/// Called once pairing is confirmed, so the messaging feature can
/// register the shared secret needed to decrypt this peer's incoming
/// messages. Kept as a plain function type (rather than importing
/// MessagingRepository) so the pairing feature stays decoupled from
/// messaging — the composition root (service_locator.dart) supplies
/// the real implementation.
typedef RegisterPeerSecret =
    void Function(String peerDeviceId, List<int> sharedSecretBytes);

class PairingBloc extends Bloc<PairingEvent, PairingState> {
  PairingBloc({
    required GeneratePairingCode generatePairingCode,
    required ValidatePairing validatePairing,
    required RegisterPeerSecret registerPeerSecret,
  }) : _generatePairingCode = generatePairingCode,
       _validatePairing = validatePairing,
       _registerPeerSecret = registerPeerSecret,
       super(const PairingInitial()) {
    on<InitiatePairingEvent>(_onInitiate);
    on<ScanQrCodeEvent>(_onScan);
    on<ConfirmPairingEvent>(_onConfirm);
    on<ResetPairingEvent>(_onReset);
  }

  final GeneratePairingCode _generatePairingCode;
  final ValidatePairing _validatePairing;
  final RegisterPeerSecret _registerPeerSecret;

  Future<void> _onInitiate(
    InitiatePairingEvent event,
    Emitter<PairingState> emit,
  ) async {
    emit(const GeneratingCode());
    try {
      final session = await _generatePairingCode();
      emit(
        QrCodeGenerated(
          qrData: session.qrData,
          fingerprint: session.fingerprint,
        ),
      );
    } catch (e) {
      emit(PairingError('Impossible de générer le code : $e'));
    }
  }

  Future<void> _onScan(
    ScanQrCodeEvent event,
    Emitter<PairingState> emit,
  ) async {
    final currentState = state;
    final qrData = switch (currentState) {
      QrCodeGenerated(:final qrData) => qrData,
      WaitingValidation(:final qrData) => qrData,
      PairingSuccess(:final qrData) => qrData,
      _ => '',
    };
    final localFingerprint = switch (currentState) {
      QrCodeGenerated(:final fingerprint) => fingerprint,
      _ => '',
    };
    try {
      final device = await _validatePairing(event.qrData);
      emit(
        WaitingValidation(
          qrData: qrData,
          localFingerprint: localFingerprint,
          pairedDevice: device,
        ),
      );
    } catch (e) {
      emit(PairingError('Appairage invalide : $e'));
    }
  }

  void _onConfirm(ConfirmPairingEvent event, Emitter<PairingState> emit) {
    final currentState = state;
    if (currentState is WaitingValidation) {
      final device = currentState.pairedDevice;
      _registerPeerSecret(device.deviceId, device.sharedSecretBytes);
      emit(PairingSuccess(qrData: currentState.qrData, pairedDevice: device));
    }
  }

  void _onReset(ResetPairingEvent event, Emitter<PairingState> emit) {
    emit(const PairingInitial());
  }
}
