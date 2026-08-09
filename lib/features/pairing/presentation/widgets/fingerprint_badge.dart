import 'package:flutter/material.dart';

class FingerprintBadge extends StatelessWidget {
  const FingerprintBadge({
    super.key,
    required this.label,
    required this.fingerprint,
  });

  final String label;
  final String fingerprint;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 4),
        Text(
          fingerprint,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            letterSpacing: 4,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
