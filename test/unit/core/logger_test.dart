import 'package:flutter_test/flutter_test.dart';
import 'package:leak/core/logger/logger_service.dart';

void main() {
  group('LoggerService', () {
    test('captures entries with their level and tag', () {
      final logger = LoggerService();

      logger.info('device paired', tag: 'PairingManager');

      expect(logger.entries, hasLength(1));
      expect(logger.entries.first.level, LogLevel.info);
      expect(logger.entries.first.tag, 'PairingManager');
      expect(logger.entries.first.message, 'device paired');
    });

    test('flush wipes every entry from memory', () {
      final logger = LoggerService();
      logger.debug('one');
      logger.error('two');

      logger.flush();

      expect(logger.entries, isEmpty);
    });

    test('drops the oldest entry once maxEntries is exceeded', () {
      final logger = LoggerService(maxEntries: 2);

      logger.info('first');
      logger.info('second');
      logger.info('third');

      expect(logger.entries, hasLength(2));
      expect(logger.entries.first.message, 'second');
      expect(logger.entries.last.message, 'third');
    });

    test('toString formats as [timestamp] [LEVEL] [tag]: message', () {
      final logger = LoggerService();
      logger.warning('low battery', tag: 'System');

      final rendered = logger.entries.first.toString();

      expect(rendered, contains('[WARNING]'));
      expect(rendered, contains('[System]'));
      expect(rendered, contains('low battery'));
    });
  });
}
