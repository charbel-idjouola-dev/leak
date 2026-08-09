import 'package:dio/dio.dart';

/// Talks to the optional relay backend's `/api/send-message` endpoint
/// (see server/, Phase 4). A client can never call the FCM send API
/// directly — that requires a privileged server key that must never
/// ship inside the app — so actual delivery still needs this relay
/// (or an equivalent serverless function) running somewhere, even
/// though writing and testing the rest of this app doesn't depend on
/// it being up.
class FcmRemoteDataSource {
  FcmRemoteDataSource({required Dio dio, required String relayBaseUrl})
    : _dio = dio,
      _relayBaseUrl = relayBaseUrl;

  final Dio _dio;
  final String _relayBaseUrl;

  Future<void> sendEncryptedMessage({
    required String toDeviceId,
    required Map<String, String> encryptedPayload,
  }) {
    return _dio.post(
      '$_relayBaseUrl/api/send-message',
      data: {'toDeviceId': toDeviceId, 'encryptedPayload': encryptedPayload},
    );
  }
}
