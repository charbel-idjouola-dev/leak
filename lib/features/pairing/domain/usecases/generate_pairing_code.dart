import '../repositories/pairing_repository.dart';

class GeneratePairingCode {
  GeneratePairingCode(this._repository);

  final PairingRepository _repository;

  Future<({String qrData, String fingerprint})> call() {
    return _repository.startPairing();
  }
}
