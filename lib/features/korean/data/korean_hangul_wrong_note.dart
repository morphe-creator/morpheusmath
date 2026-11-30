import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';

/// 한글 놀이에서 틀린 문항이 어느 문에서 나왔는지.
abstract final class KoreanHangulWrongSource {
  static const concept = 'concept';
  static const dictation = 'dictation';
  static const word = 'word';
  static const pronounce = 'pronounce';
  static const speech = 'speech';

  /// 틀린문제 화면에 보이는 출처 이름. 지금 한글 길의 활동 이름에 맞춘다.
  /// 저장하는 값([concept], [pronounce] 등)은 바꾸지 않는다.
  /// 받아쓰기 낱말과 문장 받아쓰기는 같은 [dictation]으로 저장되어 「받아쓰기」로 묶는다.
  static String label(String source) => switch (source) {
    concept => '개념학습',
    dictation => '받아쓰기',
    word => '낱말찾기',
    pronounce => '소리 듣기',
    speech => '상황에 맞는 말',
    _ => '틀린문제',
  };
}

/// 한 레벨의 틀린문제 한 문항.
class KoreanHangulWrongItem {
  const KoreanHangulWrongItem({
    required this.ageId,
    required this.source,
    required this.questionId,
    required this.prompt,
    required this.choices,
    required this.correctIndex,
    required this.explanation,
    this.audioText,
    this.correctStreak = 0,
  });

  final String ageId;
  final String source;
  final String questionId;
  final String prompt;
  final List<String> choices;
  final int correctIndex;
  final String explanation;
  final String? audioText;
  final int correctStreak;

  String get key => '$ageId::$source::$questionId';

  bool get playable =>
      prompt.trim().isNotEmpty &&
      choices.length >= 2 &&
      correctIndex >= 0 &&
      correctIndex < choices.length;

  KoreanHangulWrongItem copyWith({int? correctStreak}) {
    return KoreanHangulWrongItem(
      ageId: ageId,
      source: source,
      questionId: questionId,
      prompt: prompt,
      choices: choices,
      correctIndex: correctIndex,
      explanation: explanation,
      audioText: audioText,
      correctStreak: correctStreak ?? this.correctStreak,
    );
  }

  Map<String, Object?> toJson() => {
    'ageId': ageId,
    'source': source,
    'questionId': questionId,
    'prompt': prompt,
    'choices': choices,
    'correctIndex': correctIndex,
    'explanation': explanation,
    'audioText': audioText,
    'correctStreak': correctStreak,
  };

  static KoreanHangulWrongItem? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final choices = raw['choices'];
    final correctIndex = raw['correctIndex'];
    final streak = raw['correctStreak'];
    if (choices is! List || correctIndex is! int) return null;
    final item = KoreanHangulWrongItem(
      ageId: raw['ageId'] as String? ?? '',
      source: raw['source'] as String? ?? '',
      questionId: raw['questionId'] as String? ?? '',
      prompt: raw['prompt'] as String? ?? '',
      choices: [for (final choice in choices) '$choice'],
      correctIndex: correctIndex,
      explanation: raw['explanation'] as String? ?? '',
      audioText: raw['audioText'] as String?,
      correctStreak: streak is int ? streak : 0,
    );
    if (item.ageId.isEmpty || item.questionId.isEmpty || !item.playable) {
      return null;
    }
    return item;
  }
}

/// 한글 놀이 레벨별 틀린문제 저장.
///
/// 수학 오답노트, 단어 오답 저장과 키를 나누어 둔다.
/// 틀린문제에서 같은 문항을 연속 3번 맞히면 그 레벨 목록에서 뺀다.
class KoreanHangulWrongNote {
  KoreanHangulWrongNote(this._prefs);

  static const streakToRemove = 3;

  final SharedPreferences _prefs;

  static Future<KoreanHangulWrongNote> load() async {
    return KoreanHangulWrongNote(await SharedPreferences.getInstance());
  }

  static Future<void> remember({
    required String ageId,
    required String source,
    required String questionId,
    required String prompt,
    required List<String> choices,
    required int correctIndex,
    required String explanation,
    String? audioText,
  }) async {
    final note = await load();
    await note.recordWrong(
      KoreanHangulWrongItem(
        ageId: ageId,
        source: source,
        questionId: questionId,
        prompt: prompt,
        choices: choices,
        correctIndex: correctIndex,
        explanation: explanation,
        audioText: audioText,
      ),
    );
  }

  List<KoreanHangulWrongItem> forAge(String ageId) => [
    for (final item in loadAll())
      if (item.ageId == ageId) item,
  ];

  List<KoreanHangulWrongItem> loadAll() {
    final raw = _prefs.getString(StorageKeys.hangulWrongPool);
    if (raw == null || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return [
      for (final row in decoded) ?KoreanHangulWrongItem.tryParse(row),
    ];
  }

  Future<void> recordWrong(KoreanHangulWrongItem item) async {
    if (!item.playable) return;
    final items = [...loadAll()];
    final index = items.indexWhere((saved) => saved.key == item.key);
    final next = item.copyWith(correctStreak: 0);
    if (index >= 0) {
      items[index] = next;
    } else {
      items.add(next);
    }
    await _save(items);
  }

  /// 틀린문제 풀이에서 맞힌 뒤. 연속 3번이면 목록에서 빼고 true.
  Future<bool> recordReviewCorrect({
    required String ageId,
    required String source,
    required String questionId,
  }) async {
    final items = [...loadAll()];
    final index = items.indexWhere(
      (item) =>
          item.ageId == ageId &&
          item.source == source &&
          item.questionId == questionId,
    );
    if (index < 0) return false;
    final next = items[index].correctStreak + 1;
    if (next >= streakToRemove) {
      items.removeAt(index);
    } else {
      items[index] = items[index].copyWith(correctStreak: next);
    }
    await _save(items);
    return next >= streakToRemove;
  }

  Future<void> recordReviewWrong({
    required String ageId,
    required String source,
    required String questionId,
  }) async {
    final items = [...loadAll()];
    final index = items.indexWhere(
      (item) =>
          item.ageId == ageId &&
          item.source == source &&
          item.questionId == questionId,
    );
    if (index < 0) return;
    items[index] = items[index].copyWith(correctStreak: 0);
    await _save(items);
  }

  Future<void> _save(List<KoreanHangulWrongItem> items) async {
    if (items.isEmpty) {
      await _prefs.remove(StorageKeys.hangulWrongPool);
      return;
    }
    await _prefs.setString(
      StorageKeys.hangulWrongPool,
      jsonEncode([for (final item in items) item.toJson()]),
    );
  }
}
