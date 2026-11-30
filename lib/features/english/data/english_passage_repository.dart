import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/passage_text_normalize.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/english/domain/ai_problem_bank_utils.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/domain/sentence_db.dart';
import 'package:morpheusmath/features/english/domain/passage_append_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 사용자 제작 지문 저장소 (디바이스 local, SharedPreferences)
/// 1단계: 지문 입력/OCR → 문장 분리 → 저장
final englishPassageRepositoryProvider = Provider<EnglishPassageRepository>(
  (ref) => EnglishPassageRepository(ref.watch(sharedPreferencesProvider)),
);

class EnglishPassageRepository {
  EnglishPassageRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _maxSaved = 30; // 과도한 저장 방지

  Future<void> _pendingWrite = Future<void>.value();

  List<EnglishPassage> loadSaved() {
    final raw = _prefs.getString(StorageKeys.englishSavedPassages);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return [];
      return list
          .map((e) => _passageFromJson(e as Map<String, dynamic>))
          .whereType<EnglishPassage>()
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveAll(
    List<EnglishPassage> items, {
    String? expectId,
  }) async {
    _pendingWrite = _pendingWrite.then(
      (_) => _saveAllNow(items, expectId: expectId),
    );
    await _pendingWrite;
  }

  Future<void> _saveAllNow(
    List<EnglishPassage> items, {
    String? expectId,
  }) async {
    final encoded = jsonEncode(items.map(_passageToJson).toList());
    final ok = await _prefs.setString(StorageKeys.englishSavedPassages, encoded);
    if (!ok) {
      throw Exception('기기 저장소에 지문을 쓸 수 없습니다. 저장 공간을 확인해 주세요.');
    }

    if (expectId != null) {
      final saved = loadSaved();
      if (!saved.any((p) => p.id == expectId)) {
        throw Exception('저장이 완료되지 않았습니다. 다시 시도해 주세요.');
      }
    }
  }

  Future<void> _promoteToFront(EnglishPassage passage) async {
    final current = loadSaved();
    final next = [
      passage,
      ...current.where((p) => p.id != passage.id),
    ];
    if (next.length > _maxSaved) {
      next.removeRange(_maxSaved, next.length);
    }
    await _saveAll(next, expectId: passage.id);
  }

  Future<EnglishPassage> savePassage({
    required String text,
    String? title,
    String? extractionAnswer,
    String? extractionExplanation,
  }) async {
    final trimmedText = PassageTextNormalize.normalize(text).trim();
    if (trimmedText.isEmpty) {
      throw Exception('지문 내용이 비어 있습니다.');
    }
    _ensureSentenceLimit(trimmedText);

    final current = loadSaved();
    final duplicate = current.cast<EnglishPassage?>().firstWhere(
          (p) => p!.text.trim() == trimmedText,
          orElse: () => null,
        );

    final trimmedAnswer = extractionAnswer?.trim();
    final trimmedExplanation = extractionExplanation?.trim();
    final hasSolution = (trimmedAnswer?.isNotEmpty ?? false) ||
        (trimmedExplanation?.isNotEmpty ?? false);

    if (duplicate != null) {
      var result = duplicate;
      if (title != null && title.isNotEmpty && duplicate.title != title) {
        result = result.copyWith(title: title);
      }
      if (hasSolution) {
        result = result.copyWith(
          extractionAnswer: trimmedAnswer,
          extractionExplanation: trimmedExplanation,
        );
      }
      await _promoteToFront(result);
      return result;
    }

    final now = DateTime.now();
    final id = 'user_${now.millisecondsSinceEpoch}';
    final autoTitle = title ??
        (trimmedText.length > 28
            ? '${trimmedText.substring(0, 25)}...'
            : trimmedText);

    final passage = EnglishPassage(
      id: id,
      title: autoTitle,
      text: trimmedText,
      level: 'user',
      extractionAnswer:
          hasSolution && (trimmedAnswer?.isNotEmpty ?? false) ? trimmedAnswer : null,
      extractionExplanation: hasSolution && (trimmedExplanation?.isNotEmpty ?? false)
          ? trimmedExplanation
          : null,
    );

    final next = [passage, ...current];
    if (next.length > _maxSaved) {
      next.removeRange(_maxSaved, next.length);
    }
    await _saveAll(next, expectId: passage.id);
    return passage;
  }

  Future<void> deletePassage(String id) async {
    final current = loadSaved();
    current.removeWhere((p) => p.id == id);
    await _saveAll(current);
  }

  void _ensureSentenceLimit(String text) {
    final count = EnglishPassage.splitSentences(text).length;
    if (count > PassageAppendUtils.maxSentences) {
      throw Exception(
        '지문은 최대 ${PassageAppendUtils.maxSentences}문장까지 저장할 수 있습니다. '
        '(현재 $count문장)',
      );
    }
  }

  /// 기존 지문을 업데이트 (번역 등 수정 시 사용)
  Future<void> updatePassage(EnglishPassage updated) async {
    final current = loadSaved();
    final idx = current.indexWhere((p) => p.id == updated.id);
    final previousCount = idx >= 0 ? current[idx].sentences.length : 0;
    final nextCount = updated.sentences.length;
    if (nextCount > PassageAppendUtils.maxSentences &&
        nextCount > previousCount) {
      _ensureSentenceLimit(updated.text);
    }
    if (idx >= 0) {
      // 편집 화면이 뱅크를 스탬프 없이 다시 쓰더라도, 이전에 신버전이던 뱅크는 신버전 표시를 유지한다.
      // (그렇지 않으면 편집만 해도 「낡음」으로 보여 다시 생성하며 별을 쓰게 된다.)
      final merged = SentenceDb.keepStamps(
        current[idx].aiProblemBanks,
        updated.aiProblemBanks,
      );
      current[idx] = identical(merged, updated.aiProblemBanks)
          ? updated
          : updated.copyWith(aiProblemBanks: merged);
      await _saveAll(current, expectId: updated.id);
    } else {
      await savePassage(text: updated.text, title: updated.title);
    }
  }

  Future<void> clearAll() async {
    await _prefs.remove(StorageKeys.englishSavedPassages);
  }

  Map<String, dynamic> _passageToJson(EnglishPassage p) => {
        'id': p.id,
        'title': p.title,
        'text': p.text,
        'translation': p.translation,
        'level': p.level,
        'koreanTranslations': p.koreanTranslations,
        'aiProblemBanks': p.aiProblemBanks,
        if (p.extractionAnswer != null) 'extractionAnswer': p.extractionAnswer,
        if (p.extractionExplanation != null)
          'extractionExplanation': p.extractionExplanation,
      };

  EnglishPassage? _passageFromJson(Map<String, dynamic> json) {
    final id = json['id'] as String?;
    final title = json['title'] as String?;
    final text = json['text'] as String?;
    if (id == null || title == null || text == null) return null;
    final aiBanks = AiProblemBankUtils.parseBanksFromJson(json['aiProblemBanks']);

    return EnglishPassage(
      id: id,
      title: title,
      text: text,
      translation: json['translation'] as String?,
      level: json['level'] as String? ?? 'user',
      koreanTranslations: (json['koreanTranslations'] as List?)?.cast<String>(),
      aiProblemBanks: aiBanks,
      extractionAnswer: json['extractionAnswer'] as String?,
      extractionExplanation: json['extractionExplanation'] as String?,
    );
  }
}