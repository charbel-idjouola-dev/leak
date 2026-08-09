import '../entities/paired_device.dart';
import '../repositories/pairing_repository.dart';

class ValidatePairing {
  ValidatePairing(this._repository);

  final PairingRepository _repository;

  Future<PairedDevice> call(String scannedQrData) {
    return _repository.completePairing(scannedQrData);
  }
}
