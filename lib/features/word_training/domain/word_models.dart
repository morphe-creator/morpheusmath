import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

class WordEntry {
  const WordEntry({required this.en, required this.ko});

  final String en;
  final String ko;
}

class WordTheme {
  const WordTheme({
    required this.id,
    required this.gradeBand,
    required this.nameKo,
    required this.nameEn,
    required this.words,
  });

  final String id;
  final GradeBand gradeBand;
  final String nameKo;
  final String nameEn;
  final List<WordEntry> words;

  String nameForLocale(String locale) =>
      locale == 'ko' ? nameKo : nameEn;
}

/// 오답 모아풀기 항목 — 연속 3회 정답 시 제거
class WordWrongRecord {
  const WordWrongRecord({
    required this.themeId,
    required this.en,
    required this.ko,
    this.correctStreak = 0,
  });

  final String themeId;
  final String en;
  final String ko;
  final int correctStreak;

  String get key => '$themeId::$en';

  WordWrongRecord copyWith({int? correctStreak}) => WordWrongRecord(
        themeId: themeId,
        en: en,
        ko: ko,
        correctStreak: correctStreak ?? this.correctStreak,
      );

  Map<String, dynamic> toJson() => {
        'themeId': themeId,
        'en': en,
        'ko': ko,
        'correctStreak': correctStreak,
      };

  static WordWrongRecord? fromJson(Map<String, dynamic> json) {
    final themeId = json['themeId'] as String?;
    final en = json['en'] as String?;
    final ko = json['ko'] as String?;
    if (themeId == null || en == null || ko == null) return null;
    return WordWrongRecord(
      themeId: themeId,
      en: en,
      ko: ko,
      correctStreak: (json['correctStreak'] as num?)?.toInt() ?? 0,
    );
  }
}

class WordQuizQuestion {
  const WordQuizQuestion({
    required this.themeId,
    required this.promptKo,
    required this.correctEn,
    required this.choices,
  });

  final String themeId;
  final String promptKo;
  final String correctEn;
  final List<String> choices;
}
