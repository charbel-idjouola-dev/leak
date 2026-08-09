import 'package:flutter/services.dart';

/// Best-effort anti-screenshot protection. Only Android exposes a real
/// OS-level flag (`FLAG_SECURE`, wired in `MainActivity.kt`) that
/// blocks screenshots and the recent-apps thumbnail; iOS has no API to
/// prevent a screenshot, only to detect one after the fact, so on iOS
/// [enable] and [disable] are no-ops.
class ScreenSecurityService {
  static const MethodChannel _channel = MethodChannel('leak/screen_security');

  Future<void> enable() => _channel.invokeMethod<void>('enable');

  Future<void> disable() => _channel.invokeMethod<void>('disable');
}
