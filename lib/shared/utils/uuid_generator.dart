import 'package:uuid/uuid.dart';

/// Thin wrapper around [Uuid] so call sites depend on this project's
/// own type rather than the `uuid` package directly.
class UuidGenerator {
  const UuidGenerator([this._uuid = const Uuid()]);

  final Uuid _uuid;

  String generate() => _uuid.v4();
}
