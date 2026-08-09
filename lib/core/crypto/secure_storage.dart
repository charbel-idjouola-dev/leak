import 'dart:typed_data';

/// In-memory, RAM-only store for secret key material.
///
/// Deliberately does **not** use `flutter_secure_storage` (Keystore /
/// Keychain), because the project's non-negotiable rule is zero
/// persistence: pairing and message keys must never survive a process
/// restart. Every stored buffer can be explicitly overwritten with
/// zeros before removal so it doesn't linger in memory longer than
/// necessary.
class SecureMemoryStorage {
  final Map<String, Uint8List> _store = {};

  void put(String key, Uint8List secret) {
    _store[key] = Uint8List.fromList(secret);
  }

  Uint8List? get(String key) => _store[key];

  bool contains(String key) => _store.containsKey(key);

  /// Overwrites the buffer with zeros before removing it.
  void wipe(String key) {
    final existing = _store[key];
    if (existing != null) {
      existing.fillRange(0, existing.length, 0);
      _store.remove(key);
    }
  }

  /// Wipes every entry currently held.
  void wipeAll() {
    for (final key in _store.keys.toList()) {
      wipe(key);
    }
  }
}
