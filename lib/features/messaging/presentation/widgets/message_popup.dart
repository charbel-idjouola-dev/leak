import 'package:flutter/material.dart';
import 'package:leak/shared/utils/screen_security_service.dart';

import 'ephemeral_timer.dart';

/// Full-screen ephemeral message display: FLAG_SECURE while visible
/// (see [ScreenSecurityService]), a visible countdown, and destruction
/// — of both the widget and the underlying message — on close, swipe,
/// or timeout.
class EphemeralMessagePopup extends StatefulWidget {
  const EphemeralMessagePopup({
    super.key,
    required this.plainText,
    required this.onClosed,
    this.timeoutDuration = const Duration(seconds: 60),
    this.screenSecurityService,
  });

  final String plainText;
  final VoidCallback onClosed;
  final Duration timeoutDuration;
  final ScreenSecurityService? screenSecurityService;

  @override
  State<EphemeralMessagePopup> createState() => _EphemeralMessagePopupState();
}

class _EphemeralMessagePopupState extends State<EphemeralMessagePopup> {
  late final ScreenSecurityService _screenSecurity =
      widget.screenSecurityService ?? ScreenSecurityService();
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _screenSecurity.enable();
  }

  @override
  void dispose() {
    _screenSecurity.disable();
    super.dispose();
  }

  void _close() {
    if (_closed) return;
    _closed = true;
    widget.onClosed();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Center(
                  child: Text(
                    widget.plainText,
                    style: const TextStyle(color: Colors.white, fontSize: 20),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              EphemeralTimer(
                duration: widget.timeoutDuration,
                onExpired: _close,
              ),
              const SizedBox(height: 16),
              OutlinedButton(onPressed: _close, child: const Text('Fermer')),
            ],
          ),
        ),
      ),
    );
  }
}
