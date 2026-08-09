import 'package:leak/core/fcm/fcm_service.dart';
import 'package:leak/core/pairing/pairing_manager.dart';

/// Wraps the core pairing/FCM services behind the data layer, holding
/// the in-progress pairing session's local identity in memory (never
/// persisted to disk).
class PairingLocalDataSource {
  PairingLocalDataSource({
    required PairingManager pairingManager,
    required FcmService fcmService,
    required String localDeviceId,
  }) : _pairingManager = pairingManager,
       _fcmService = fcmService,
       _localDeviceId = localDeviceId;

  final PairingManager _pairingManager;
  final FcmService _fcmService;
  final String _localDeviceId;

  LocalPairingIdentity? _pendingIdentity;

  Future<({String qrData, String fingerprint})> startPairing() async {
    final token = await _fcmService.getDeviceToken();
    final session = await _pairingManager.startPairing(
      localDeviceId: _localDeviceId,
      localFcmToken: token ?? '',
    );
    _pendingIdentity = session.identity;
    return (qrData: session.qrData, fingerprint: session.identity.fingerprint);
  }

  Future<PairingHandshakeResult> completePairing(String scannedQrData) async {
    final identity = _pendingIdentity;
    if (identity == null) {
      throw StateError(
        'startPairing() must be called before completePairing()',
      );
    }
    final result = await _pairingManager.completePairing(
      localIdentity: identity,
      scannedQrData: scannedQrData,
    );
    _pendingIdentity = null;
    return result;
  }
}
