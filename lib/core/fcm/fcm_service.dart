import 'package:firebase_messaging/firebase_messaging.dart';

import '../logger/logger_service.dart';

typedef IncomingMessageHandler = void Function(RemoteMessage message);

/// Thin wrapper around Firebase Cloud Messaging: requests permission,
/// exposes this device's token, and routes incoming messages to
/// [onMessage]. Requires `Firebase.initializeApp()` to have already
/// run — see PROGRESS.md for the pending Firebase project setup.
class FcmService {
  FcmService({FirebaseMessaging? messaging, LoggerService? logger})
    : _messaging = messaging ?? FirebaseMessaging.instance,
      _logger = logger ?? LoggerService();

  final FirebaseMessaging _messaging;
  final LoggerService _logger;

  IncomingMessageHandler? onMessage;

  Future<void> initialize() async {
    await _messaging.requestPermission();
    FirebaseMessaging.onMessage.listen(_handleIncomingMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleIncomingMessage);
    _logger.info('FCM initialized', tag: 'FcmService');
  }

  Future<String?> getDeviceToken() => _messaging.getToken();

  void _handleIncomingMessage(RemoteMessage message) {
    _logger.debug('Message received', tag: 'FcmService');
    onMessage?.call(message);
  }
}
