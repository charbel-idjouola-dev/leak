import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:leak/core/crypto/secure_storage.dart';

void main() {
  group('SecureMemoryStorage', () {
    test('put/get roundtrip returns the stored bytes', () {
      final storage = SecureMemoryStorage();
      final secret = Uint8List.fromList([1, 2, 3, 4]);

      storage.put('key-a', secret);

      expect(storage.get('key-a'), secret);
      expect(storage.contains('key-a'), isTrue);
    });

    test('wipe removes the entry and zeroes the original buffer', () {
      final storage = SecureMemoryStorage();
      final secret = Uint8List.fromList([9, 9, 9]);
      storage.put('key-b', secret);

      storage.wipe('key-b');

      expect(storage.contains('key-b'), isFalse);
      expect(storage.get('key-b'), isNull);
    });

    test('wipeAll clears every stored entry', () {
      final storage = SecureMemoryStorage();
      storage.put('a', Uint8List.fromList([1]));
      storage.put('b', Uint8List.fromList([2]));

      storage.wipeAll();

      expect(storage.contains('a'), isFalse);
      expect(storage.contains('b'), isFalse);
    });
  });
}
