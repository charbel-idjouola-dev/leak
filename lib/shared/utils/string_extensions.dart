extension StringExtensions on String {
  /// True if the string is empty once surrounding whitespace is
  /// stripped — used to validate message input before sending.
  bool get isBlank => trim().isEmpty;
}
