import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore {
  SettingsStore(this._prefs);
  final SharedPreferences _prefs;

  static const _kDarkMode = 'dark_mode';
  static const _kPageSize = 'page_size';
  static const _kNationalities = 'nationalities';
  static const _kSeed = 'seed';

  bool get darkMode => _prefs.getBool(_kDarkMode) ?? false;
  Future<void> setDarkMode(bool value) => _prefs.setBool(_kDarkMode, value);

  int get pageSize => _prefs.getInt(_kPageSize) ?? 20;
  Future<void> setPageSize(int value) => _prefs.setInt(_kPageSize, value);

  List<String> get nationalities => _prefs.getStringList(_kNationalities) ?? [];
  Future<void> setNationalities(List<String> value) =>
      _prefs.setStringList(_kNationalities, value);

  String get seed {
    final saved = _prefs.getString(_kSeed);
    if (saved != null && saved.isNotEmpty) return saved;
    final created = 'lab12_${DateTime.now().millisecondsSinceEpoch}';
    _prefs.setString(_kSeed, created);
    return created;
  }

  Future<void> setSeed(String value) => _prefs.setString(_kSeed, value);

  Future<void> reset() async {
    await _prefs.remove(_kDarkMode);
    await _prefs.remove(_kPageSize);
    await _prefs.remove(_kNationalities);
    await _prefs.remove(_kSeed);
  }
}

// Part 4 notes
// 1. theme and last seed belong in shared_preferences because they are single small settings, login token does not belong because shared_preferences is not encrypted, 500 favourite people do not belong because large lists that need search and sorting belong in sqlite
// 2. the compiler does not complain because keys are just strings, at runtime the getter gets null and shows the default value so the user thinks the setting was not saved
// 3. in Android Device Explorer it is an xml file at /data/data/<package>/shared_prefs/FlutterSharedPreferences.xml and keys have flutter. in front like flutter.dark_mode
// 4. uninstalling removes the app data folder so reinstalling resets all settings back to defaults
