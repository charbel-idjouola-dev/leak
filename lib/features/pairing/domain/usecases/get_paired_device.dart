import '../entities/paired_device.dart';
import '../repositories/pairing_repository.dart';

class GetPairedDevice {
  GetPairedDevice(this._repository);

  final PairingRepository _repository;

  PairedDevice? call() => _repository.currentPairedDevice;
}
