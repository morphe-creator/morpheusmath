import 'dart:convert';

import 'package:flutter/services.dart';

/// 받아쓰기 훈련소의 고정된 진행 순서.
///
/// 1~7은 공식 어휘 목록에서 고르고, 8은 어휘를 사용해 만든 문장·OCR
/// 단계에서 사용한다. 따라서 단어장 전체를 한 번에 소진하지 않고,
/// 학습자의 숙련도에 따라 다음 단계로 이동할 수 있다.
enum KoreanDictationLevel {
  syllable,
  simpleTwoSyllable,
  vowelExpansion,
  basicFinal,
  finalAndComplex,
  longerWord,
  wordInPhrase,
  sentenceAndOcr,
}

extension KoreanDictationLevelInfo on KoreanDictationLevel {
  int get number => index + 1;

  String get title => switch (this) {
    KoreanDictationLevel.syllable => '1단계 · 기본 음절',
    KoreanDictationLevel.simpleTwoSyllable => '2단계 · 쉬운 두 음절 낱말',
    KoreanDictationLevel.vowelExpansion => '3단계 · 모음 넓히기',
    KoreanDictationLevel.basicFinal => '4단계 · 기본 받침',
    KoreanDictationLevel.finalAndComplex => '5단계 · 다양한 받침과 복합모음',
    KoreanDictationLevel.longerWord => '6단계 · 긴 생활 낱말',
    KoreanDictationLevel.wordInPhrase => '7단계 · 긴 낱말과 어절 준비',
    KoreanDictationLevel.sentenceAndOcr => '8단계 · 문장 받아쓰기와 OCR',
  };

  String get description => switch (this) {
    KoreanDictationLevel.syllable => '한 글자 낱말을 듣고 골라 봐요.',
    KoreanDictationLevel.simpleTwoSyllable => '나비, 바다처럼 받침 없는 낱말을 익혀요.',
    KoreanDictationLevel.vowelExpansion => 'ㅐ, ㅔ, ㅘ, ㅝ처럼 조금 다른 모음도 살펴봐요.',
    KoreanDictationLevel.basicFinal => '밥, 집, 공처럼 한 글자 받침이 있는 낱말을 익혀요.',
    KoreanDictationLevel.finalAndComplex => '받침과 복합모음이 함께 있는 낱말에 도전해요.',
    KoreanDictationLevel.longerWord => '세 음절 이상 생활 낱말을 천천히 들어 봐요.',
    KoreanDictationLevel.wordInPhrase => '긴 생활 낱말을 익히고 짧은 말로 연결해요.',
    KoreanDictationLevel.sentenceAndOcr => '짧은 문장부터 긴 문장까지 듣고 써 봐요.',
  };

  bool get isWordLevel => index < 7;
}

/// 국립국어원 기초 어휘를 받아쓰기·낱말 놀이에서 사용할 수 있도록
/// 정규화한 한 항목이다.
class KoreanFoundationVocabularyEntry {
  const KoreanFoundationVocabularyEntry({
    required this.id,
    required this.officialGrade,
    required this.word,
    required this.meaning,
    required this.partOfSpeech,
    this.homonymNumber = 0,
    required this.syllableCount,
    required this.hasFinalConsonant,
    required this.hasComplexVowel,
    required this.difficultyBand,
    this.field = '',
    this.origin = '',
    this.initialSound = '',
  });

  factory KoreanFoundationVocabularyEntry.fromJson(Map<String, dynamic> json) {
    return KoreanFoundationVocabularyEntry(
      id: json['id'] as String? ?? '',
      officialGrade: json['officialGrade'] as int? ?? 1,
      word: json['word'] as String? ?? '',
      meaning: json['meaning'] as String? ?? '',
      partOfSpeech: json['partOfSpeech'] as String? ?? '',
      homonymNumber:
          int.tryParse(json['homonymNumber']?.toString() ?? '') ?? 0,
      syllableCount: json['syllableCount'] as int? ?? 0,
      hasFinalConsonant: json['hasFinalConsonant'] as bool? ?? false,
      hasComplexVowel: json['hasComplexVowel'] as bool? ?? false,
      difficultyBand: json['difficultyBand'] as String? ?? 'L1',
      field: json['field'] as String? ?? '',
      origin: json['origin'] as String? ?? '',
      initialSound: json['initialSound'] as String? ?? '',
    );
  }

  final String id;
  final int officialGrade;
  final String word;
  final String meaning;
  final String partOfSpeech;
  final int homonymNumber;
  final int syllableCount;
  final bool hasFinalConsonant;
  final bool hasComplexVowel;
  final String difficultyBand;
  final String field;
  final String origin;
  final String initialSound;

  bool get isShortWord => syllableCount <= 2;
  bool get isBasicDictationCandidate =>
      isShortWord && officialGrade <= 2 && word.isNotEmpty;

  bool hasPartOfSpeech(String target) => partOfSpeech.contains(target);

  KoreanDictationLevel get recommendedLevel {
    final structuralLevel = _structuralLevel;
    // 공식 등급은 빈도·연령 기반의 출발점이므로, 구조가 쉬워 보여도
    // 3등급 어휘가 1단계에 갑자기 등장하지 않도록 최소 단계를 보장한다.
    final officialMinimum = officialGrade.clamp(1, 6) - 1;
    return KoreanDictationLevel.values[structuralLevel.index < officialMinimum
        ? officialMinimum
        : structuralLevel.index];
  }

  KoreanDictationLevel get _structuralLevel {
    if (syllableCount <= 1 && !hasFinalConsonant && !hasComplexVowel) {
      return KoreanDictationLevel.syllable;
    }
    if (syllableCount == 2 && !hasFinalConsonant && !hasComplexVowel) {
      return KoreanDictationLevel.simpleTwoSyllable;
    }
    if (syllableCount <= 3 && !hasFinalConsonant) {
      return KoreanDictationLevel.vowelExpansion;
    }
    if (syllableCount <= 2 && hasFinalConsonant && !hasComplexVowel) {
      return KoreanDictationLevel.basicFinal;
    }
    if (syllableCount <= 3 && (hasFinalConsonant || hasComplexVowel)) {
      return KoreanDictationLevel.finalAndComplex;
    }
    // 4음절까지의 생활어휘는 6단계에서 충분히 익히고,
    // 그보다 긴 단어와 공식 3등급 중심의 확장어휘는 7단계로 보낸다.
    if (syllableCount <= 4 && officialGrade <= 2) {
      return KoreanDictationLevel.longerWord;
    }
    return KoreanDictationLevel.wordInPhrase;
  }
}

/// 공식 목록을 한 번만 읽고, 학습 단계에 필요한 후보만 골라 주는 저장소.
///
/// 공식 등급은 교육용 원자료의 등급이고, 실제 출제 순서는
/// difficultyBand와 학습자의 정답 연속 기록으로 결정한다.
class KoreanFoundationVocabularyRepository {
  KoreanFoundationVocabularyRepository._();

  static const assetPath = 'assets/words/korean_basic_vocabulary_grade1_3.json';
  static List<KoreanFoundationVocabularyEntry>? _cache;

  static Future<List<KoreanFoundationVocabularyEntry>> load() async {
    final cached = _cache;
    if (cached != null) return cached;

    final raw = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final entries = (decoded['entries'] as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(KoreanFoundationVocabularyEntry.fromJson)
        .where((entry) => entry.word.isNotEmpty)
        .toList(growable: false);
    _cache = entries;
    return entries;
  }

  static Future<List<KoreanFoundationVocabularyEntry>> forBand(
    String band,
  ) async {
    final entries = await load();
    return entries
        .where((entry) => entry.difficultyBand == band)
        .toList(growable: false);
  }

  static Future<List<KoreanFoundationVocabularyEntry>> forLevel(
    KoreanDictationLevel level, {
    String? partOfSpeech,
    int? maxOfficialGrade,
    bool? requireFinalConsonant,
  }) async {
    final entries = await load();
    return entries
        .where((entry) => entry.recommendedLevel == level)
        .where(
          (entry) =>
              partOfSpeech == null || entry.hasPartOfSpeech(partOfSpeech),
        )
        .where(
          (entry) =>
              maxOfficialGrade == null ||
              entry.officialGrade <= maxOfficialGrade,
        )
        .where(
          (entry) =>
              requireFinalConsonant == null ||
              entry.hasFinalConsonant == requireFinalConsonant,
        )
        .toList(growable: false);
  }
}
