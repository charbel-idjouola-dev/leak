/// App-wide, non-secret configuration. No API keys or secrets belong
/// here — those must never ship inside a mobile client (see the
/// relay's own `server/.env` for anything that does need to stay
/// secret).
class EnvConfig {
  const EnvConfig._();

  /// Base URL of the optional relay backend (Phase 4). Sending
  /// messages fails until this points at a real deployment.
  static const String relayBaseUrl = String.fromEnvironment(
    'RELAY_BASE_URL',
    defaultValue: 'http://localhost:3000',
  );
}
