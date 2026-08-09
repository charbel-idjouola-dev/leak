import 'package:flutter/material.dart';

import '../../domain/usecases/update_settings.dart';
import '../widgets/auto_delete_timer_slider.dart';
import '../widgets/screenshot_blocker_toggle.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.settingsStore,
    required this.updateSettings,
  });

  final SettingsStore settingsStore;
  final UpdateSettings updateSettings;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late AppSettings _settings = widget.settingsStore.current;

  void _apply(AppSettings settings) {
    setState(() => _settings = settings);
    widget.updateSettings(settings);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AutoDeleteTimerSlider(
            seconds: _settings.autoDeleteDuration.inSeconds,
            onChanged: (seconds) => _apply(
              _settings.copyWith(
                autoDeleteDuration: Duration(seconds: seconds),
              ),
            ),
          ),
          const Divider(),
          ScreenshotBlockerToggle(
            enabled: _settings.screenshotBlockerEnabled,
            onChanged: (enabled) =>
                _apply(_settings.copyWith(screenshotBlockerEnabled: enabled)),
          ),
        ],
      ),
    );
  }
}
