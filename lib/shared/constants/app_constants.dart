class AppConstants {
  const AppConstants._();

  static const Duration defaultAutoDeleteDuration = Duration(seconds: 60);
  static const Duration minAutoDeleteDuration = Duration(seconds: 30);
  static const Duration maxAutoDeleteDuration = Duration(seconds: 120);
  static const int fingerprintLength = 4;
}
