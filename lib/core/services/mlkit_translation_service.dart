import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

/// Centralized service to manage on-device ML Kit translation models (EN ↔ KO).
/// Designed to be called early (app start or first entry to English features)
/// so that "ML 번역" in 어휘력 강화 works instantly, without per-button download delay.
///
/// Download progress: ML Kit's downloadModel() does not provide percentage callbacks.
/// We expose [isDownloading] / [downloadingNotifier] so UI can show clear "in progress"
/// indicators (spinner + reassuring text) while the one-time 30-50MB models are fetched.
/// This prevents users mistaking long buffering for an error or frozen app.
class MlKitTranslationService {
  static final MlKitTranslationService _instance = MlKitTranslationService._internal();
  factory MlKitTranslationService() => _instance;
  MlKitTranslationService._internal();

  final OnDeviceTranslatorModelManager _modelManager = OnDeviceTranslatorModelManager();
  bool _enReady = false;
  bool _koReady = false;

  /// Notifier that UIs can listen to (or poll via isDownloading) to show
  /// visible progress / "please wait" state during the (potentially long) first-time model download.
  final ValueNotifier<bool> downloadingNotifier = ValueNotifier<bool>(false);

  bool get modelsReady => _enReady && _koReady;

  /// True while ensureModelsDownloaded is actively fetching models (EN or KO).
  bool get isDownloading => downloadingNotifier.value;

  /// Call this early (e.g. in EnglishTrainingScreen init or on first vocab entry).
  /// Downloads the English and Korean on-device translation models if missing.
  /// Set wifiOnly = true if you want to only use Wi-Fi.
  ///
  /// While downloading we set [downloadingNotifier] to true so screens can show
  /// persistent visible progress (spinner + clear message) instead of appearing frozen.
  Future<bool> ensureModelsDownloaded({bool wifiOnly = false}) async {
    if (modelsReady) return true;

    downloadingNotifier.value = true;
    try {
      final en = TranslateLanguage.english.bcpCode;
      final ko = TranslateLanguage.korean.bcpCode;

      if (!await _modelManager.isModelDownloaded(en)) {
        if (!FamilyAccessPolicy.externalAiAndMediaAllowed) return false;
        await _modelManager.downloadModel(en, isWifiRequired: wifiOnly);
      }
      _enReady = true;

      if (!await _modelManager.isModelDownloaded(ko)) {
        if (!FamilyAccessPolicy.externalAiAndMediaAllowed) return false;
        await _modelManager.downloadModel(ko, isWifiRequired: wifiOnly);
      }
      _koReady = true;

      return true;
    } catch (e) {
      // In real app use proper logging
      print('ML Kit model download error: $e');
      return false;
    } finally {
      downloadingNotifier.value = false;
    }
  }

  /// Translate one English word to Korean using the on-device model.
  /// Caller is expected to have called ensureModelsDownloaded() beforehand (or it will try).
  Future<String> translateWord(String word) async {
    if (!await ensureModelsDownloaded()) throw StateError('Offline translation model is not installed');

    final translator = OnDeviceTranslator(
      sourceLanguage: TranslateLanguage.english,
      targetLanguage: TranslateLanguage.korean,
    );

    try {
      final result = await translator.translateText(word.trim());
      return result.trim();
    } finally {
      translator.close();
    }
  }

  /// Batch version (used by the memorization list builder).
  Future<Map<String, String>> translateWords(List<String> words) async {
    if (!await ensureModelsDownloaded()) throw StateError('Offline translation model is not installed');

    final translator = OnDeviceTranslator(
      sourceLanguage: TranslateLanguage.english,
      targetLanguage: TranslateLanguage.korean,
    );

    final Map<String, String> out = {};
    try {
      for (final w in words) {
        if (w.trim().isEmpty) continue;
        final r = await translator.translateText(w.trim());
        out[w] = r.trim();
      }
    } finally {
      translator.close();
    }
    return out;
  }
}

/// Riverpod provider so other parts of the app can easily access it.
final mlKitTranslationServiceProvider = Provider<MlKitTranslationService>((ref) {
  return MlKitTranslationService();
});
