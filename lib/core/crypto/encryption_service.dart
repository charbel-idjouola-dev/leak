import 'dart:convert';

import 'package:cryptography/cryptography.dart';

/// A ciphertext bundle ready to be transported over FCM as a JSON map.
class EncryptedPayload {
  EncryptedPayload({
    required this.cipherText,
    required this.nonce,
    required this.mac,
  });

  final List<int> cipherText;
  final List<int> nonce;
  final List<int> mac;

  Map<String, String> toJsonMap() => {
    'c': base64Encode(cipherText),
    'n': base64Encode(nonce),
    'm': base64Encode(mac),
  };

  factory EncryptedPayload.fromJsonMap(Map<String, dynamic> json) {
    return EncryptedPayload(
      cipherText: base64Decode(json['c'] as String),
      nonce: base64Decode(json['n'] as String),
      mac: base64Decode(json['m'] as String),
    );
  }
}

/// End-to-end encryption primitives: X25519 for key exchange and
/// ChaCha20-Poly1305 (AEAD) for symmetric encryption. A fresh random
/// nonce is generated for every call to [encrypt] — nonces are never
/// reused across messages.
class EncryptionService {
  final KeyExchangeAlgorithm _keyExchangeAlgorithm = X25519();
  final Cipher _cipher = Chacha20.poly1305Aead();

  Future<SimpleKeyPair> generateKeyPair() async {
    final keyPair = await _keyExchangeAlgorithm.newKeyPair();
    return keyPair as SimpleKeyPair;
  }

  Future<SecretKey> computeSharedSecret({
    required SimpleKeyPair keyPair,
    required SimplePublicKey remotePublicKey,
  }) {
    return _keyExchangeAlgorithm.sharedSecretKey(
      keyPair: keyPair,
      remotePublicKey: remotePublicKey,
    );
  }

  Future<EncryptedPayload> encrypt(String plainText, SecretKey key) async {
    final secretBox = await _cipher.encrypt(
      utf8.encode(plainText),
      secretKey: key,
    );
    return EncryptedPayload(
      cipherText: secretBox.cipherText,
      nonce: secretBox.nonce,
      mac: secretBox.mac.bytes,
    );
  }

  Future<String> decrypt(EncryptedPayload payload, SecretKey key) async {
    final secretBox = SecretBox(
      payload.cipherText,
      nonce: payload.nonce,
      mac: Mac(payload.mac),
    );
    final clearText = await _cipher.decrypt(secretBox, secretKey: key);
    return utf8.decode(clearText);
  }
}
