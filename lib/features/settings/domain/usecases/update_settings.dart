/// In-memory application settings — RAM only, resets to defaults on
/// every launch. No settings file, no SharedPreferences: this project
/// never persists anything to disk.
class AppSettings {
  const AppSettings({
    this.autoDeleteDuration = const Duration(seconds: 60),
    this.screenshotBlockerEnabled = true,
  });

  final Duration autoDeleteDuration;
  final bool screenshotBlockerEnabled;

  AppSettings copyWith({
    Duration? autoDeleteDuration,
    bool? screenshotBlockerEnabled,
  }) {
    return AppSettings(
      autoDeleteDuration: autoDeleteDuration ?? this.autoDeleteDuration,
      screenshotBlockerEnabled:
          screenshotBlockerEnabled ?? this.screenshotBlockerEnabled,
    );
  }
}

/// Single in-memory holder for the current [AppSettings], shared
/// across the app via dependency injection.
class SettingsStore {
  AppSettings _current = const AppSettings();

  AppSettings get current => _current;

  void update(AppSettings settings) => _current = settings;
}

class UpdateSettings {
  UpdateSettings(this._store);

  final SettingsStore _store;

  void call(AppSettings settings) => _store.update(settings);
}
