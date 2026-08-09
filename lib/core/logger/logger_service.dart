/// Logging service that keeps every entry in memory only.
///
/// No file or platform log sink is ever attached: entries live in a
/// bounded in-memory ring buffer and disappear when the buffer is
/// flushed or the process exits. This is required by the project's
/// "zero persistence" rule — never route this through `print` or
/// `debugPrint` with sensitive content.
library;

enum LogLevel { debug, info, warning, error }

class LogEntry {
  LogEntry(this.timestamp, this.level, this.tag, this.message);

  final DateTime timestamp;
  final LogLevel level;
  final String tag;
  final String message;

  @override
  String toString() {
    final levelName = level.name.toUpperCase();
    return '[${timestamp.toIso8601String()}] [$levelName] [$tag]: $message';
  }
}

class LoggerService {
  LoggerService({int maxEntries = 500}) : _maxEntries = maxEntries;

  final int _maxEntries;
  final List<LogEntry> _entries = [];

  List<LogEntry> get entries => List.unmodifiable(_entries);

  void debug(String message, {String tag = 'app'}) =>
      _log(LogLevel.debug, tag, message);

  void info(String message, {String tag = 'app'}) =>
      _log(LogLevel.info, tag, message);

  void warning(String message, {String tag = 'app'}) =>
      _log(LogLevel.warning, tag, message);

  void error(String message, {String tag = 'app'}) =>
      _log(LogLevel.error, tag, message);

  void _log(LogLevel level, String tag, String message) {
    _entries.add(LogEntry(DateTime.now(), level, tag, message));
    if (_entries.length > _maxEntries) {
      _entries.removeAt(0);
    }
  }

  /// Wipes every entry currently held in memory.
  void flush() => _entries.clear();
}
