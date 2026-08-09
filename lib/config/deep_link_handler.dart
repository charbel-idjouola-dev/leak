import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:leak/core/logger/logger_service.dart';

/// Listens for `ephemeral://` deep links — once the launcher icon is
/// hidden (stealth Android flavor, see PROGRESS.md Phase 5), this is
/// the only way to open the app.
class DeepLinkHandler {
  DeepLinkHandler({AppLinks? appLinks, LoggerService? logger})
    : _appLinks = appLinks ?? AppLinks(),
      _logger = logger ?? LoggerService();

  static const _scheme = 'ephemeral';

  final AppLinks _appLinks;
  final LoggerService _logger;
  StreamSubscription<Uri>? _subscription;

  /// Calls [onLinkOpened] for every `ephemeral://` link received while
  /// the app is running, and once more for the link that launched it
  /// cold, if any.
  Future<void> start(void Function(Uri uri) onLinkOpened) async {
    _subscription = _appLinks.uriLinkStream.listen((uri) {
      if (uri.scheme == _scheme) {
        _logger.debug('Deep link received', tag: 'DeepLinkHandler');
        onLinkOpened(uri);
      }
    });

    final initialUri = await _appLinks.getInitialLink();
    if (initialUri != null && initialUri.scheme == _scheme) {
      onLinkOpened(initialUri);
    }
  }

  void dispose() {
    _subscription?.cancel();
  }
}
