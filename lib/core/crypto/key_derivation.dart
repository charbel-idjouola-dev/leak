import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

/// Password → key derivation (Argon2id) and shared-secret → message-key
/// derivation (HKDF), so no cryptographic key material is ever used
/// directly as it comes out of a lower-level primitive.
class KeyDerivationService {
  static final Argon2id _argon2id = Argon2id(
    parallelism: 1,
    memory: 19456, // ~19 MiB, OWASP baseline recommendation
    iterations: 2,
    hashLength: 32,
  );

  static final Hkdf _hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);

  /// Derives a key from [password] with a freshly generated salt.
  /// The salt is not secret and must be kept alongside the key if the
  /// same key needs to be re-derived later.
  Future<({SecretKey key, List<int> salt})> deriveKeyFromPassword(
    String password,
  ) async {
    final salt = _randomBytes(16);
    final key = await deriveKeyFromPasswordWithSalt(password, salt);
    return (key: key, salt: salt);
  }

  Future<SecretKey> deriveKeyFromPasswordWithSalt(
    String password,
    List<int> salt,
  ) {
    return _argon2id.deriveKeyFromPassword(password: password, nonce: salt);
  }

  /// Derives a ChaCha20-Poly1305 message key from a raw X25519 shared
  /// secret, so the ECDH output is never used directly as a cipher key.
  Future<SecretKey> deriveMessageKey(SecretKey sharedSecret) {
    return _hkdf.deriveKey(
      secretKey: sharedSecret,
      info: utf8.encode('leak-message-key-v1'),
    );
  }

  List<int> _randomBytes(int length) {
    final random = Random.secure();
    return List<int>.generate(length, (_) => random.nextInt(256));
  }
}
