import 'package:flutter/material.dart';

class ScreenshotBlockerToggle extends StatelessWidget {
  const ScreenshotBlockerToggle({
    super.key,
    required this.enabled,
    required this.onChanged,
  });

  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: const Text("Bloquer les captures d'écran"),
      value: enabled,
      onChanged: onChanged,
    );
  }
}
