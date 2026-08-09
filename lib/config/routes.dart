import 'package:flutter/material.dart';
import 'package:leak/features/pairing/presentation/pages/pairing_page.dart';
import 'package:leak/features/settings/presentation/pages/settings_page.dart';

import 'service_locator.dart';

class AppRoutes {
  const AppRoutes._();

  static const String pairing = '/';
  static const String settings = '/settings';

  static Map<String, WidgetBuilder> get routes => {
    pairing: (_) => const PairingPage(),
    settings: (_) => SettingsPage(settingsStore: sl(), updateSettings: sl()),
  };
}
