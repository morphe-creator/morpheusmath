import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';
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

final vibrationEnabledProvider =
    NotifierProvider<VibrationEnabledNotifier, bool>(
      VibrationEnabledNotifier.new,
    );

final backgroundMusicEnabledProvider =
    NotifierProvider<BackgroundMusicEnabledNotifier, bool>(
      BackgroundMusicEnabledNotifier.new,
    );

final backgroundMusicVolumeProvider =
    NotifierProvider<BackgroundMusicVolumeNotifier, double>(
      BackgroundMusicVolumeNotifier.new,
    );

final elemReadAloudEnabledProvider =
    NotifierProvider<ElemReadAloudEnabledNotifier, bool>(
      ElemReadAloudEnabledNotifier.new,
    );

final hollongTtsVolumeProvider =
    NotifierProvider<HollongTtsVolumeNotifier, double>(
      HollongTtsVolumeNotifier.new,
    );

final studentTtsVolumeProvider =
    NotifierProvider<StudentTtsVolumeNotifier, double>(
      StudentTtsVolumeNotifier.new,
    );

final narratorTtsVolumeProvider =
    NotifierProvider<NarratorTtsVolumeNotifier, double>(
      NarratorTtsVolumeNotifier.new,
    );

final hangulChoicePreviewEnabledProvider =
    NotifierProvider<HangulChoicePreviewEnabledNotifier, bool>(
      HangulChoicePreviewEnabledNotifier.new,
    );

final hangulSpeechRateProvider =
    NotifierProvider<HangulSpeechRateNotifier, double>(
      HangulSpeechRateNotifier.new,
    );

const double kHangulSpeechRateMin = 0.28;
const double kHangulSpeechRateMax = 0.58;
const double kHangulSpeechRateDefault = 0.38;
const double kHangulSpeechRateStep = 0.05;

const double kElemSoundVolumeMin = 0.0;
const double kElemSoundVolumeMax = 1.0;
const double kElemTtsVolumeDefault = 1.0;
const double kBackgroundMusicVolumeDefault = 0.35;
const double kSoundEffectsVolumeDefault = 1.0;

const double kContentFontScaleMin = 0.85;
const double kContentFontScaleMax = 1.45;
const double kContentFontScaleDefault = 1.0;
const double kContentFontScaleStep = 0.1;

const double kPassagePanelFontScaleMin = 0.5;
const double kPassagePanelFontScaleMax = 1.2;
const double kPassagePanelFontScaleDefault = 1.0;
const double kPassagePanelFontScaleStep = 0.1;

const double kOptionPanelFontScaleMin = 0.5;
const double kOptionPanelFontScaleMax = 1.2;
const double kOptionPanelFontScaleDefault = 1.0;
const double kOptionPanelFontScaleStep = 0.1;

const double kVocabReinforcementFontScaleMin = 0.5;
const double kVocabReinforcementFontScaleMax = 1.2;
const double kVocabReinforcementFontScaleDefault = 1.0;
const double kVocabReinforcementFontScaleStep = 0.1;

const double kAnalysisPanelFontScaleMin = 0.8;
const double kAnalysisPanelFontScaleMax = 1.5;
const double kAnalysisPanelFontScaleDefault = 1.0;
const double kAnalysisPanelFontScaleStep = 0.1;

const double kWordStudyFontScaleMin = 0.5;
const double kWordStudyFontScaleMax = 1.2;
const double kWordStudyFontScaleDefault = 1.0;
const double kWordStudyFontScaleStep = 0.1;

/// 연산 풀이 칠판 글자 배율 (50% ~ 150%)
const double kMathQuizFontScaleMin = 0.5;
const double kMathQuizFontScaleMax = 1.5;
const double kMathQuizFontScaleDefault = 1.0;
const double kMathQuizFontScaleStep = 0.1;

/// 연산 스킬트리 글자 배율 (80% ~ 150%)
const double kMathSkillTreeFontScaleMin = 0.8;
const double kMathSkillTreeFontScaleMax = 1.5;
const double kMathSkillTreeFontScaleDefault = 1.0;
const double kMathSkillTreeFontScaleStep = 0.1;

/// 별관 놀이 보기 글자 배율 (70% ~ 200%). 영어 보기·연산 칠판 배율과 따로 둔다.
const double kAnnexChoiceFontScaleMin = 0.7;
const double kAnnexChoiceFontScaleMax = 2.0;
const double kAnnexChoiceFontScaleDefault = 1.0;
const double kAnnexChoiceFontScaleStep = 0.1;

final contentFontScaleProvider =
    NotifierProvider<ContentFontScaleNotifier, double>(
      ContentFontScaleNotifier.new,
    );

final mathQuizFontScaleProvider =
    NotifierProvider<MathQuizFontScaleNotifier, double>(
      MathQuizFontScaleNotifier.new,
    );

final mathSkillTreeFontScaleProvider =
    NotifierProvider<MathSkillTreeFontScaleNotifier, double>(
      MathSkillTreeFontScaleNotifier.new,
    );

final annexChoiceFontScaleProvider =
    NotifierProvider<AnnexChoiceFontScaleNotifier, double>(
      AnnexChoiceFontScaleNotifier.new,
    );

final soundEffectsEnabledProvider =
    NotifierProvider<SoundEffectsEnabledNotifier, bool>(
      SoundEffectsEnabledNotifier.new,
    );

final soundEffectsVolumeProvider =
    NotifierProvider<SoundEffectsVolumeNotifier, double>(
      SoundEffectsVolumeNotifier.new,
    );

final geminiApiKeyProvider = NotifierProvider<GeminiApiKeyNotifier, String?>(
  GeminiApiKeyNotifier.new,
);

final openaiApiKeyProvider = NotifierProvider<OpenAIKeyNotifier, String?>(
  OpenAIKeyNotifier.new,
);

final grokApiKeyProvider = NotifierProvider<GrokKeyNotifier, String?>(
  GrokKeyNotifier.new,
);

final preferredCloudAiProviderProvider =
    NotifierProvider<PreferredCloudAiProviderNotifier, CloudAIProvider?>(
      PreferredCloudAiProviderNotifier.new,
    );

class SettingsRepository {
  // Second-language layouts can read this even before a preference is set.
  bool getLeftHanded() => _prefs.getBool('left_handed') ?? false;

  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  String? get localeCode => _prefs.getString(StorageKeys.localeCode) ?? 'ko';

  bool get isLanguageSelected =>
      _prefs.getBool(StorageKeys.languageSelected) ?? false;

  bool get vibrationEnabled =>
      _prefs.getBool(StorageKeys.vibrationEnabled) ?? true;

  bool get backgroundMusicEnabled =>
      _prefs.getBool(StorageKeys.backgroundMusicEnabled) ?? true;

  double get backgroundMusicVolume =>
      (_prefs.getDouble(StorageKeys.backgroundMusicVolume) ??
              kBackgroundMusicVolumeDefault)
          .clamp(kElemSoundVolumeMin, kElemSoundVolumeMax);

  /// 초등 학습소 읽어주기. 키는 기존 `elem_course_v1:read_aloud` 그대로다.
  bool get elemReadAloudEnabled =>
      _prefs.getBool(StorageKeys.elemReadAloudEnabled) ?? false;

  double get hollongTtsVolume =>
      (_prefs.getDouble(StorageKeys.hollongTtsVolume) ?? kElemTtsVolumeDefault)
          .clamp(kElemSoundVolumeMin, kElemSoundVolumeMax);

  double get studentTtsVolume =>
      (_prefs.getDouble(StorageKeys.studentTtsVolume) ?? kElemTtsVolumeDefault)
          .clamp(kElemSoundVolumeMin, kElemSoundVolumeMax);

  double get narratorTtsVolume =>
      (_prefs.getDouble(StorageKeys.narratorTtsVolume) ?? kElemTtsVolumeDefault)
          .clamp(kElemSoundVolumeMin, kElemSoundVolumeMax);

  /// 발음 연습 보기를 처음 누를 때 소리를 낸다. 끄면 미리듣기가 없다.
  bool get hangulChoicePreviewEnabled =>
      _prefs.getBool(StorageKeys.hangulChoicePreview) ?? true;

  double get hangulSpeechRate =>
      (_prefs.getDouble(StorageKeys.hangulSpeechRate) ??
              kHangulSpeechRateDefault)
          .clamp(kHangulSpeechRateMin, kHangulSpeechRateMax);

  bool get soundEffectsEnabled =>
      _prefs.getBool(StorageKeys.soundEffectsEnabled) ?? true;

  double get soundEffectsVolume =>
      (_prefs.getDouble(StorageKeys.soundEffectsVolume) ??
              kSoundEffectsVolumeDefault)
          .clamp(kElemSoundVolumeMin, kElemSoundVolumeMax);

  double get contentFontScale =>
      (_prefs.getDouble(StorageKeys.contentFontScale) ??
              kContentFontScaleDefault)
          .clamp(kContentFontScaleMin, kContentFontScaleMax);

  double get passagePanelFontScale =>
      (_prefs.getDouble(StorageKeys.passagePanelFontScale) ??
              kPassagePanelFontScaleDefault)
          .clamp(kPassagePanelFontScaleMin, kPassagePanelFontScaleMax);

  double get optionPanelFontScale =>
      (_prefs.getDouble(StorageKeys.optionPanelFontScale) ??
              kOptionPanelFontScaleDefault)
          .clamp(kOptionPanelFontScaleMin, kOptionPanelFontScaleMax);

  double get vocabReinforcementFontScale =>
      (_prefs.getDouble(StorageKeys.vocabReinforcementFontScale) ??
              kVocabReinforcementFontScaleDefault)
          .clamp(
            kVocabReinforcementFontScaleMin,
            kVocabReinforcementFontScaleMax,
          );

  double get analysisPanelFontScale =>
      (_prefs.getDouble(StorageKeys.analysisPanelFontScale) ??
              kAnalysisPanelFontScaleDefault)
          .clamp(kAnalysisPanelFontScaleMin, kAnalysisPanelFontScaleMax);

  double get wordStudyFontScale =>
      (_prefs.getDouble(StorageKeys.wordStudyFontScale) ??
              kWordStudyFontScaleDefault)
          .clamp(kWordStudyFontScaleMin, kWordStudyFontScaleMax);

  double get mathQuizFontScale =>
      (_prefs.getDouble(StorageKeys.mathQuizFontScale) ??
              kMathQuizFontScaleDefault)
          .clamp(kMathQuizFontScaleMin, kMathQuizFontScaleMax);

  double get mathSkillTreeFontScale =>
      (_prefs.getDouble(StorageKeys.mathSkillTreeFontScale) ??
              kMathSkillTreeFontScaleDefault)
          .clamp(kMathSkillTreeFontScaleMin, kMathSkillTreeFontScaleMax);

  double get annexChoiceFontScale =>
      (_prefs.getDouble(StorageKeys.annexChoiceFontScale) ??
              kAnnexChoiceFontScaleDefault)
          .clamp(kAnnexChoiceFontScaleMin, kAnnexChoiceFontScaleMax)
          .toDouble();

  String? get geminiApiKey => _prefs.getString(StorageKeys.geminiApiKey);

  Future<void> setGeminiApiKey(String key) async {
    await _prefs.setString(StorageKeys.geminiApiKey, key.trim());
  }

  Future<void> clearGeminiApiKey() async {
    await _prefs.remove(StorageKeys.geminiApiKey);
  }

  String? get openaiApiKey => _prefs.getString(StorageKeys.openaiApiKey);

  Future<void> setOpenaiApiKey(String key) async {
    await _prefs.setString(StorageKeys.openaiApiKey, key.trim());
  }

  Future<void> clearOpenaiApiKey() async {
    await _prefs.remove(StorageKeys.openaiApiKey);
  }

  String? get grokApiKey => _prefs.getString(StorageKeys.grokApiKey);

  Future<void> setGrokApiKey(String key) async {
    await _prefs.setString(StorageKeys.grokApiKey, key.trim());
  }

  Future<void> clearGrokApiKey() async {
    await _prefs.remove(StorageKeys.grokApiKey);
  }

  CloudAIProvider? get preferredCloudAiProvider {
    final raw = _prefs.getString(StorageKeys.preferredCloudAiProvider);
    return switch (raw) {
      'gemini' => CloudAIProvider.gemini,
      'openai' => CloudAIProvider.openai,
      'grok' => CloudAIProvider.grok,
      _ => null,
    };
  }

  Future<void> setPreferredCloudAiProvider(CloudAIProvider provider) async {
    final raw = switch (provider) {
      CloudAIProvider.gemini => 'gemini',
      CloudAIProvider.openai => 'openai',
      CloudAIProvider.grok => 'grok',
    };
    await _prefs.setString(StorageKeys.preferredCloudAiProvider, raw);
  }

  Future<void> clearPreferredCloudAiProvider() async {
    await _prefs.remove(StorageKeys.preferredCloudAiProvider);
  }

  Future<void> saveLocale(String code) async {
    await _prefs.setString(StorageKeys.localeCode, code);
    await _prefs.setBool(StorageKeys.languageSelected, true);
  }

  /// 첫 실행은 한국어. 이미 고른 언어는 건드리지 않는다.
  Future<void> ensureDefaultLocale() async {
    if (isLanguageSelected) return;
    await saveLocale('ko');
  }

  Future<void> setVibrationEnabled(bool enabled) async {
    await _prefs.setBool(StorageKeys.vibrationEnabled, enabled);
  }

  Future<void> setBackgroundMusicEnabled(bool enabled) async {
    await _prefs.setBool(StorageKeys.backgroundMusicEnabled, enabled);
  }

  Future<void> setBackgroundMusicVolume(double volume) async {
    await _prefs.setDouble(
      StorageKeys.backgroundMusicVolume,
      volume.clamp(kElemSoundVolumeMin, kElemSoundVolumeMax),
    );
  }

  Future<void> setElemReadAloudEnabled(bool enabled) async {
    await _prefs.setBool(StorageKeys.elemReadAloudEnabled, enabled);
  }

  Future<void> setHollongTtsVolume(double volume) async {
    await _prefs.setDouble(
      StorageKeys.hollongTtsVolume,
      volume.clamp(kElemSoundVolumeMin, kElemSoundVolumeMax),
    );
  }

  Future<void> setStudentTtsVolume(double volume) async {
    await _prefs.setDouble(
      StorageKeys.studentTtsVolume,
      volume.clamp(kElemSoundVolumeMin, kElemSoundVolumeMax),
    );
  }

  Future<void> setNarratorTtsVolume(double volume) async {
    await _prefs.setDouble(
      StorageKeys.narratorTtsVolume,
      volume.clamp(kElemSoundVolumeMin, kElemSoundVolumeMax),
    );
  }

  Future<void> setHangulChoicePreviewEnabled(bool enabled) async {
    await _prefs.setBool(StorageKeys.hangulChoicePreview, enabled);
  }

  Future<void> setHangulSpeechRate(double rate) async {
    await _prefs.setDouble(
      StorageKeys.hangulSpeechRate,
      rate.clamp(kHangulSpeechRateMin, kHangulSpeechRateMax),
    );
  }

  Future<void> setSoundEffectsEnabled(bool enabled) async {
    await _prefs.setBool(StorageKeys.soundEffectsEnabled, enabled);
  }

  Future<void> setSoundEffectsVolume(double volume) async {
    await _prefs.setDouble(
      StorageKeys.soundEffectsVolume,
      volume.clamp(kElemSoundVolumeMin, kElemSoundVolumeMax),
    );
  }

  Future<void> setContentFontScale(double scale) async {
    final clamped = scale.clamp(kContentFontScaleMin, kContentFontScaleMax);
    await _prefs.setDouble(StorageKeys.contentFontScale, clamped);
  }

  Future<void> setPassagePanelFontScale(double scale) async {
    final clamped = scale.clamp(
      kPassagePanelFontScaleMin,
      kPassagePanelFontScaleMax,
    );
    await _prefs.setDouble(StorageKeys.passagePanelFontScale, clamped);
  }

  Future<void> setOptionPanelFontScale(double scale) async {
    final clamped = scale.clamp(
      kOptionPanelFontScaleMin,
      kOptionPanelFontScaleMax,
    );
    await _prefs.setDouble(StorageKeys.optionPanelFontScale, clamped);
  }

  Future<void> setVocabReinforcementFontScale(double scale) async {
    final clamped = scale.clamp(
      kVocabReinforcementFontScaleMin,
      kVocabReinforcementFontScaleMax,
    );
    await _prefs.setDouble(StorageKeys.vocabReinforcementFontScale, clamped);
  }

  Future<void> setAnalysisPanelFontScale(double scale) async {
    final clamped = scale.clamp(
      kAnalysisPanelFontScaleMin,
      kAnalysisPanelFontScaleMax,
    );
    await _prefs.setDouble(StorageKeys.analysisPanelFontScale, clamped);
  }

  Future<void> setWordStudyFontScale(double scale) async {
    final clamped = scale.clamp(kWordStudyFontScaleMin, kWordStudyFontScaleMax);
    await _prefs.setDouble(StorageKeys.wordStudyFontScale, clamped);
  }

  Future<void> setMathQuizFontScale(double scale) async {
    final clamped = scale.clamp(kMathQuizFontScaleMin, kMathQuizFontScaleMax);
    await _prefs.setDouble(StorageKeys.mathQuizFontScale, clamped);
  }

  Future<void> setMathSkillTreeFontScale(double scale) async {
    final clamped = scale.clamp(
      kMathSkillTreeFontScaleMin,
      kMathSkillTreeFontScaleMax,
    );
    await _prefs.setDouble(StorageKeys.mathSkillTreeFontScale, clamped);
  }

  Future<void> setAnnexChoiceFontScale(double scale) async {
    final clamped = scale
        .clamp(kAnnexChoiceFontScaleMin, kAnnexChoiceFontScaleMax)
        .toDouble();
    await _prefs.setDouble(StorageKeys.annexChoiceFontScale, clamped);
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

class BackgroundMusicEnabledNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(settingsRepositoryProvider).backgroundMusicEnabled;

  Future<void> setEnabled(bool enabled) async {
    await ref
        .read(settingsRepositoryProvider)
        .setBackgroundMusicEnabled(enabled);
    state = enabled;
  }
}

class BackgroundMusicVolumeNotifier extends Notifier<double> {
  @override
  double build() => ref.read(settingsRepositoryProvider).backgroundMusicVolume;

  Future<void> setVolume(double volume) async {
    final clamped = volume.clamp(kElemSoundVolumeMin, kElemSoundVolumeMax);
    await ref.read(settingsRepositoryProvider).setBackgroundMusicVolume(clamped);
    state = clamped;
  }
}

class ElemReadAloudEnabledNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(settingsRepositoryProvider).elemReadAloudEnabled;

  Future<void> setEnabled(bool enabled) async {
    await ref.read(settingsRepositoryProvider).setElemReadAloudEnabled(enabled);
    state = enabled;
  }
}

class HollongTtsVolumeNotifier extends Notifier<double> {
  @override
  double build() => ref.read(settingsRepositoryProvider).hollongTtsVolume;

  Future<void> setVolume(double volume) async {
    final clamped = volume.clamp(kElemSoundVolumeMin, kElemSoundVolumeMax);
    await ref.read(settingsRepositoryProvider).setHollongTtsVolume(clamped);
    state = clamped;
  }
}

class StudentTtsVolumeNotifier extends Notifier<double> {
  @override
  double build() => ref.read(settingsRepositoryProvider).studentTtsVolume;

  Future<void> setVolume(double volume) async {
    final clamped = volume.clamp(kElemSoundVolumeMin, kElemSoundVolumeMax);
    await ref.read(settingsRepositoryProvider).setStudentTtsVolume(clamped);
    state = clamped;
  }
}

class NarratorTtsVolumeNotifier extends Notifier<double> {
  @override
  double build() => ref.read(settingsRepositoryProvider).narratorTtsVolume;

  Future<void> setVolume(double volume) async {
    final clamped = volume.clamp(kElemSoundVolumeMin, kElemSoundVolumeMax);
    await ref.read(settingsRepositoryProvider).setNarratorTtsVolume(clamped);
    state = clamped;
  }
}

class HangulChoicePreviewEnabledNotifier extends Notifier<bool> {
  @override
  bool build() =>
      ref.read(settingsRepositoryProvider).hangulChoicePreviewEnabled;

  Future<void> setEnabled(bool enabled) async {
    await ref
        .read(settingsRepositoryProvider)
        .setHangulChoicePreviewEnabled(enabled);
    state = enabled;
  }
}

class HangulSpeechRateNotifier extends Notifier<double> {
  @override
  double build() => ref.read(settingsRepositoryProvider).hangulSpeechRate;

  Future<void> setRate(double rate) async {
    final clamped = rate.clamp(kHangulSpeechRateMin, kHangulSpeechRateMax);
    await ref.read(settingsRepositoryProvider).setHangulSpeechRate(clamped);
    state = clamped;
  }
}

class SoundEffectsEnabledNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(settingsRepositoryProvider).soundEffectsEnabled;

  Future<void> setEnabled(bool enabled) async {
    await ref.read(settingsRepositoryProvider).setSoundEffectsEnabled(enabled);
    state = enabled;
  }
}

class SoundEffectsVolumeNotifier extends Notifier<double> {
  @override
  double build() => ref.read(settingsRepositoryProvider).soundEffectsVolume;

  Future<void> setVolume(double volume) async {
    final clamped = volume.clamp(kElemSoundVolumeMin, kElemSoundVolumeMax);
    await ref.read(settingsRepositoryProvider).setSoundEffectsVolume(clamped);
    state = clamped;
  }
}

class ContentFontScaleNotifier extends Notifier<double> {
  @override
  double build() => ref.read(settingsRepositoryProvider).contentFontScale;

  Future<void> setScale(double scale) async {
    final clamped = scale.clamp(kContentFontScaleMin, kContentFontScaleMax);
    await ref.read(settingsRepositoryProvider).setContentFontScale(clamped);
    state = clamped;
  }

  Future<void> decrease() => setScale(state - kContentFontScaleStep);

  Future<void> increase() => setScale(state + kContentFontScaleStep);
}

class MathQuizFontScaleNotifier extends Notifier<double> {
  @override
  double build() => ref.read(settingsRepositoryProvider).mathQuizFontScale;

  Future<void> setScale(double scale) async {
    final clamped = scale.clamp(kMathQuizFontScaleMin, kMathQuizFontScaleMax);
    await ref.read(settingsRepositoryProvider).setMathQuizFontScale(clamped);
    state = clamped;
  }

  Future<void> decrease() => setScale(state - kMathQuizFontScaleStep);

  Future<void> increase() => setScale(state + kMathQuizFontScaleStep);
}

class MathSkillTreeFontScaleNotifier extends Notifier<double> {
  @override
  double build() => ref.read(settingsRepositoryProvider).mathSkillTreeFontScale;

  Future<void> setScale(double scale) async {
    final clamped = scale.clamp(
      kMathSkillTreeFontScaleMin,
      kMathSkillTreeFontScaleMax,
    );
    await ref
        .read(settingsRepositoryProvider)
        .setMathSkillTreeFontScale(clamped);
    state = clamped;
  }

  Future<void> decrease() => setScale(state - kMathSkillTreeFontScaleStep);

  Future<void> increase() => setScale(state + kMathSkillTreeFontScaleStep);
}

class AnnexChoiceFontScaleNotifier extends Notifier<double> {
  @override
  double build() {
    try {
      return ref.read(settingsRepositoryProvider).annexChoiceFontScale;
    } catch (error) {
      if (_annexChoicePrefsMissing(error)) return kAnnexChoiceFontScaleDefault;
      rethrow;
    }
  }

  Future<void> setScale(double scale) async {
    final clamped = scale
        .clamp(kAnnexChoiceFontScaleMin, kAnnexChoiceFontScaleMax)
        .toDouble();
    state = clamped;
    try {
      await ref
          .read(settingsRepositoryProvider)
          .setAnnexChoiceFontScale(clamped);
    } catch (error) {
      if (_annexChoicePrefsMissing(error)) return;
      rethrow;
    }
  }

  Future<void> decrease() => setScale(state - kAnnexChoiceFontScaleStep);

  Future<void> increase() => setScale(state + kAnnexChoiceFontScaleStep);
}

bool _annexChoicePrefsMissing(Object error) {
  final text = error.toString();
  return text.contains('SharedPreferences must be overridden') ||
      text.contains('UnimplementedError');
}

class GeminiApiKeyNotifier extends Notifier<String?> {
  @override
  String? build() => ref.read(settingsRepositoryProvider).geminiApiKey;

  Future<void> setKey(String key) async {
    await ref.read(settingsRepositoryProvider).setGeminiApiKey(key);
    state = key.trim().isEmpty ? null : key.trim();
  }

  Future<void> clearKey() async {
    await ref.read(settingsRepositoryProvider).clearGeminiApiKey();
    state = null;
  }
}

class OpenAIKeyNotifier extends Notifier<String?> {
  @override
  String? build() => ref.read(settingsRepositoryProvider).openaiApiKey;

  Future<void> setKey(String key) async {
    await ref.read(settingsRepositoryProvider).setOpenaiApiKey(key);
    state = key.trim().isEmpty ? null : key.trim();
  }

  Future<void> clearKey() async {
    await ref.read(settingsRepositoryProvider).clearOpenaiApiKey();
    state = null;
  }
}

class GrokKeyNotifier extends Notifier<String?> {
  @override
  String? build() => ref.read(settingsRepositoryProvider).grokApiKey;

  Future<void> setKey(String key) async {
    await ref.read(settingsRepositoryProvider).setGrokApiKey(key);
    state = key.trim().isEmpty ? null : key.trim();
  }

  Future<void> clearKey() async {
    await ref.read(settingsRepositoryProvider).clearGrokApiKey();
    state = null;
  }
}

class PreferredCloudAiProviderNotifier extends Notifier<CloudAIProvider?> {
  @override
  CloudAIProvider? build() =>
      ref.read(settingsRepositoryProvider).preferredCloudAiProvider;

  Future<void> setProvider(CloudAIProvider provider) async {
    await ref
        .read(settingsRepositoryProvider)
        .setPreferredCloudAiProvider(provider);
    state = provider;
  }

  Future<void> clearProvider() async {
    await ref.read(settingsRepositoryProvider).clearPreferredCloudAiProvider();
    state = null;
  }
}
