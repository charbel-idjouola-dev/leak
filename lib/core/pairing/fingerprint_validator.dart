import 'package:cryptography/cryptography.dart';

/// Derives a short, human-comparable fingerprint from a public key and
/// verifies a claimed fingerprint actually matches its key, so a QR
/// payload can't have its fingerprint field tampered with
/// independently of its key field.
class FingerprintValidator {
  // Excludes visually ambiguous characters (0/O, 1/I).
  static const _alphabet = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';

  Future<String> computeFingerprint(List<int> publicKeyBytes) async {
    final hash = await Sha256().hash(publicKeyBytes);
    final bytes = hash.bytes;
    final buffer = StringBuffer();
    for (var i = 0; i < 4; i++) {
      buffer.write(_alphabet[bytes[i] % _alphabet.length]);
    }
    return buffer.toString();
  }

  Future<bool> verify(
    List<int> publicKeyBytes,
    String claimedFingerprint,
  ) async {
    final computed = await computeFingerprint(publicKeyBytes);
    return computed == claimedFingerprint;
  }
}
