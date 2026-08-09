import 'dart:async';

import 'package:flutter/material.dart';
import 'package:leak/shared/utils/timer_util.dart';

/// A visible countdown that calls [onExpired] exactly once, when it
/// reaches zero.
class EphemeralTimer extends StatefulWidget {
  const EphemeralTimer({
    super.key,
    required this.duration,
    required this.onExpired,
  });

  final Duration duration;
  final VoidCallback onExpired;

  @override
  State<EphemeralTimer> createState() => _EphemeralTimerState();
}

class _EphemeralTimerState extends State<EphemeralTimer> {
  late Duration _remaining = widget.duration;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), _tick);
  }

  void _tick(Timer timer) {
    final next = _remaining - const Duration(seconds: 1);
    if (next <= Duration.zero) {
      timer.cancel();
      widget.onExpired();
      return;
    }
    setState(() => _remaining = next);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      formatCountdown(_remaining),
      style: Theme.of(context).textTheme.labelLarge,
    );
  }
}
