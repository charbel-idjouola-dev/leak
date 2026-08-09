import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak/core/fcm/fcm_service.dart';
import 'package:leak/core/logger/logger_service.dart';

class _FakeFirebaseMessaging implements FirebaseMessaging {
  _FakeFirebaseMessaging(this._token);

  final String? _token;

  @override
  Future<String?> getToken({
    String? vapidKey,
    String? serviceWorkerScriptPath,
  }) async => _token;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('FcmService', () {
    test('getDeviceToken delegates to FirebaseMessaging.getToken', () async {
      final service = FcmService(
        messaging: _FakeFirebaseMessaging('fake-token'),
        logger: LoggerService(),
      );

      final token = await service.getDeviceToken();

      expect(token, 'fake-token');
    });
  });
}
