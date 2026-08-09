import 'package:leak/features/pairing/domain/entities/paired_device.dart';
import 'package:leak/features/pairing/domain/repositories/pairing_repository.dart';

import '../datasources/pairing_local_datasource.dart';

class PairingRepositoryImpl implements PairingRepository {
  PairingRepositoryImpl(this._localDataSource);

  final PairingLocalDataSource _localDataSource;

  PairedDevice? _currentPairedDevice;

  @override
  Future<({String qrData, String fingerprint})> startPairing() {
    return _localDataSource.startPairing();
  }

  @override
  Future<PairedDevice> completePairing(String scannedQrData) async {
    final handshake = await _localDataSource.completePairing(scannedQrData);
    final sharedSecretBytes = await handshake.sharedSecret.extractBytes();

    final device = PairedDevice(
      deviceId: handshake.remoteDeviceId,
      fingerprint: handshake.remoteFingerprint,
      fcmToken: handshake.remoteFcmToken,
      sharedSecretBytes: sharedSecretBytes,
      pairedAt: DateTime.now(),
    );
    _currentPairedDevice = device;
    return device;
  }

  @override
  PairedDevice? get currentPairedDevice => _currentPairedDevice;
}
