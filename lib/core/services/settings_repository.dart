import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden in main()');
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(sharedPreferencesProvider));
});

final localeCodeProvider = NotifierProvider<LocaleCodeNotifier, String?>(
  LocaleCodeNotifier.new,
);

final vibrationEnabledProvider = NotifierProvider<VibrationEnabledNotifier, bool>(
  VibrationEnabledNotifier.new,
);

class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  String? get localeCode => _prefs.getString(StorageKeys.localeCode);

  bool get isLanguageSelected =>
      _prefs.getBool(StorageKeys.languageSelected) ?? false;

  bool get vibrationEnabled =>
      _prefs.getBool(StorageKeys.vibrationEnabled) ?? true;

  Future<void> saveLocale(String code) async {
    await _prefs.setString(StorageKeys.localeCode, code);
    await _prefs.setBool(StorageKeys.languageSelected, true);
  }

  Future<void> setVibrationEnabled(bool enabled) async {
    await _prefs.setBool(StorageKeys.vibrationEnabled, enabled);
  }
}

class LocaleCodeNotifier extends Notifier<String?> {
  @override
  String? build() => ref.read(settingsRepositoryProvider).localeCode;

  Future<void> setLocale(String code) async {
    await ref.read(settingsRepositoryProvider).saveLocale(code);
    state = code;
  }
}

class VibrationEnabledNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(settingsRepositoryProvider).vibrationEnabled;

  Future<void> setEnabled(bool enabled) async {
    await ref.read(settingsRepositoryProvider).setVibrationEnabled(enabled);
    state = enabled;
  }
}
