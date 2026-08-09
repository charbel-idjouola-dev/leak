/// Formats a countdown duration as `Ns` (e.g. "42s"), used by the
/// ephemeral message timer display.
String formatCountdown(Duration remaining) {
  final seconds = remaining.isNegative ? 0 : remaining.inSeconds;
  return '${seconds}s';
}
