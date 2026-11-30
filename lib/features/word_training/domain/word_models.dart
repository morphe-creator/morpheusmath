import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/domain/word_cloze_data.dart';
import 'package:morpheusmath/features/word_training/domain/word_quiz_mode.dart';

enum WordQuizType {
  meaningChoice,
  clozeHandwriting,
}

class WordEntry {
  const WordEntry({
    required this.en,
    required this.ko,
    this.pos,
    this.exampleEn,
    this.exampleKo,
    this.priority = 3,
  });

  final String en;
  final String ko;
  final String? pos; // e.g. "noun", "verb", "adjective", "adverb", "other"
  final String? exampleEn;
  final String? exampleKo;
  /// 3=중등 핵심, 2=고등 기초, 1=수능 어휘 (별 많을수록 우선)
  final int priority;
}

/// 형태소 분해 (접두어·어근·접미어)
class WordMorphemePart {
  const WordMorphemePart({
    required this.form,
    required this.role,
    required this.meaningKo,
  });

  final String form;
  final String role;
  final String meaningKo;

  factory WordMorphemePart.fromJson(Map<String, dynamic> json) =>
      WordMorphemePart(
        form: json['form'] as String,
        role: json['role'] as String? ?? 'root',
        meaningKo: json['meaning_ko'] as String? ?? '',
      );
}

class WordMorpheme {
  const WordMorpheme({
    required this.structureKo,
    required this.parts,
  });

  final String structureKo;
  final List<WordMorphemePart> parts;

  factory WordMorpheme.fromJson(Map<String, dynamic> json) => WordMorpheme(
        structureKo: json['structure_ko'] as String? ?? '',
        parts: (json['parts'] as List? ?? [])
            .map((p) => WordMorphemePart.fromJson(
                  (p as Map).cast<String, dynamic>(),
                ))
            .toList(),
      );
}

/// For high school rich vocab (syn/ant groups)
class SynAntEntry {
  const SynAntEntry({required this.en, required this.ko, required this.example});

  final String en;
  final String ko;
  final String example;
}

class WordGroup {
  const WordGroup({
    required this.essentialEn,
    required this.essentialKo,
    required this.synonyms,
    required this.antonyms,
    required this.mainExample,
    required this.difference,
    this.exampleKo,
    this.colloquialKo,
    this.cloze,
    this.morpheme,
    this.essentialPriority = 3,
  });

  final String essentialEn;
  final String essentialKo;
  final int essentialPriority;
  final List<SynAntEntry> synonyms;
  final List<SynAntEntry> antonyms;
  final String mainExample;
  final String difference;
  final String? exampleKo;

  /// 예문 속 구어 표현의 뜻. 문제를 푼 뒤 해석에만 붙인다.
  final String? colloquialKo;
  final WordClozeData? cloze;
  final WordMorpheme? morpheme;

  bool get hasMorpheme => morpheme != null;
  bool get hasSynOrAnt => synonyms.isNotEmpty || antonyms.isNotEmpty;

  /// Find the example for a specific surface word (essential or syn/ant)
  String? exampleFor(String surfaceEn) {
    final low = surfaceEn.toLowerCase();
    if (essentialEn.toLowerCase() == low) return mainExample;
    for (final s in synonyms) {
      if (s.en.toLowerCase() == low) return s.example;
    }
    for (final a in antonyms) {
      if (a.en.toLowerCase() == low) return a.example;
    }
    return mainExample;
  }
}

/// 초등 품사별 테마 정렬 순서
const kElementaryPosOrder = [
  'noun',
  'verb',
  'adjective',
  'adverb',
  'pronoun',
  'preposition',
  'conjunction',
];

/// 접두·접미 단어장 공통 도입 (JSON `prefix_intro` / `suffix_intro`)
class WordAffixIntro {
  const WordAffixIntro({
    required this.form,
    required this.meaningKo,
    this.noteKo,
  });

  final String form;
  final String meaningKo;
  final String? noteKo;

  factory WordAffixIntro.fromJson(Map<String, dynamic> json) => WordAffixIntro(
        form: json['form'] as String? ?? '',
        meaningKo: json['meaning_ko'] as String? ?? '',
        noteKo: json['note_ko'] as String?,
      );

  bool get isEmpty => form.trim().isEmpty && meaningKo.trim().isEmpty;
}

class WordTheme {
  const WordTheme({
    required this.id,
    required this.gradeBand,
    required this.nameKo,
    required this.nameEn,
    required this.words,
    this.groups = const [],
    this.quizType = WordQuizType.meaningChoice,
    this.subtitleKo,
    this.subtitleEn,
    this.themePos,
    this.affixIntro,
    this.conceptIntro,
  });

  final String id;
  final GradeBand gradeBand;
  final String nameKo;
  final String nameEn;
  final List<WordEntry> words;
  final List<WordGroup> groups;
  final WordQuizType quizType;
  /// 소주제 (예: 명사 1 → 사람·가족). Hub·Launch 모두 병기.
  final String? subtitleKo;
  final String? subtitleEn;
  /// 초등 품사별 테마 정렬용 (JSON `pos`)
  final String? themePos;
  /// 접두·접미 시리즈 도입 설명 (학습 화면 상단)
  final WordAffixIntro? affixIntro;
  /// 전치사·부사 등 품사 개념 안내 (학습 화면 상단, 진도 ID와 무관)
  final WordAffixIntro? conceptIntro;

  bool get isClozeHandwriting => quizType == WordQuizType.clozeHandwriting;
  bool get hasAffixIntro =>
      affixIntro != null && !affixIntro!.isEmpty;
  bool get hasConceptIntro =>
      conceptIntro != null && !conceptIntro!.isEmpty;

  List<WordGroup> get richGroups => groups;

  String nameForLocale(String locale) =>
      locale == 'ko' ? nameKo : nameEn;

  String? subtitleForLocale(String locale) =>
      locale == 'ko' ? subtitleKo : subtitleEn;

  /// 소주제에서 영문 예시 괄호 제거
  /// 예: `등위 접속사 (and/but/or등)` → `등위 접속사`
  static String stripWordExamplesFromSubtitle(String subtitle) {
    var s = subtitle.trim();
    // 라틴 문자가 들어 있는 괄호 구간 제거 (and/but 등)
    s = s.replaceAll(RegExp(r'\s*\([^)]*[A-Za-z][^)]*\)'), '');
    // 남은 빈 괄호
    s = s.replaceAll(RegExp(r'\s*\(\s*\)'), '');
    return s.trim();
  }

  /// Hub 카드용 소주제 (영문 단어 예시는 제외)
  String? hubSubtitleForLocale(String locale) {
    final raw = subtitleForLocale(locale);
    if (raw == null || raw.trim().isEmpty) return null;
    final cleaned = stripWordExamplesFromSubtitle(raw);
    return cleaned.isEmpty ? null : cleaned;
  }

  /// 명칭 + 소주제 병기 (한 줄 · Launch 등)
  String displayNameWithSubtitle(String locale) {
    final subtitle = hubSubtitleForLocale(locale) ?? subtitleForLocale(locale);
    if (subtitle == null || subtitle.trim().isEmpty) {
      return nameForLocale(locale);
    }
    final cleaned = stripWordExamplesFromSubtitle(subtitle);
    if (cleaned.isEmpty) return nameForLocale(locale);
    return '${nameForLocale(locale)} · $cleaned';
  }

  /// Launch 다이얼로그 등: 한 줄 병기
  String displayNameForLaunch(String locale) => displayNameWithSubtitle(locale);

  /// Hub 그리드: 이름만 (소주제는 별도 줄로 그림)
  String displayNameForHub(String locale) => nameForLocale(locale);

  static int compareElementary(WordTheme a, WordTheme b) {
    final topicA = a.id.startsWith('elementary_topic_');
    final topicB = b.id.startsWith('elementary_topic_');
    if (topicA != topicB) return topicA ? -1 : 1;
    if (topicA && topicB) return a.id.compareTo(b.id);

    final posA = a.themePos ?? '';
    final posB = b.themePos ?? '';
    final orderA = kElementaryPosOrder.indexOf(posA);
    final orderB = kElementaryPosOrder.indexOf(posB);
    final ia = orderA < 0 ? 99 : orderA;
    final ib = orderB < 0 ? 99 : orderB;
    if (ia != ib) return ia.compareTo(ib);
    return a.id.compareTo(b.id);
  }

  /// 중등 Hub 정렬:
  /// 품사·문법(감정동사/접속사/전치사 등) → 기타 → 접두어 → 접미사
  static int compareMiddle(WordTheme a, WordTheme b) {
    final ra = _middleHubRank(a);
    final rb = _middleHubRank(b);
    if (ra != rb) return ra.compareTo(rb);
    return a.id.compareTo(b.id);
  }

  /// 작을수록 앞. 10단위: 품사군 / 기타 / 접두 / 접미
  static int _middleHubRank(WordTheme t) {
    final id = t.id.toLowerCase();

    // 접두·접미 (맨 뒤)
    if (id.contains('prefix')) return 300;
    if (id.contains('suffix')) return 400;

    // 품사·문법 단어장 (앞)
    if (id.contains('emotion')) return 10;
    if (id.contains('verb_type') || id.contains('noun_type')) return 20;
    if (id.contains('conjunction') || id.contains('conjunctive')) return 30;
    if (id.contains('preposition')) return 40;
    // be + 과거분사 + 전치사 숙어 (전치사 직후)
    if (id.contains('passive')) return 45;
    // themePos 힌트 (JSON pos 필드)
    final pos = (t.themePos ?? '').toLowerCase();
    if (pos == 'verb' || pos == 'adjective' || pos == 'noun') return 50;
    if (pos == 'conjunction' || pos == 'adverb') return 30;
    if (pos == 'preposition') return 40;
    if (pos == 'phrase') return 45;

    // 그 외 중등 일반 목록
    return 100;
  }

  /// For high: lookup the group for a given surface word en (to show main diff + presented example)
  WordGroup? groupFor(String en) {
    final low = en.toLowerCase();
    for (final g in groups) {
      if (g.essentialEn.toLowerCase() == low) return g;
    }
    for (final g in groups) {
      if (g.synonyms.any((s) => s.en.toLowerCase() == low)) return g;
      if (g.antonyms.any((a) => a.en.toLowerCase() == low)) return g;
    }
    return null;
  }

  int vocabCountFor(WordVocabMode mode) {
    if (!isClozeHandwriting || groups.isEmpty) return words.length;
    var n = 0;
    for (final g in groups) {
      n++;
      if (mode == WordVocabMode.synonym || mode == WordVocabMode.all) {
        n += g.synonyms.length;
      }
      if (mode == WordVocabMode.antonym || mode == WordVocabMode.all) {
        n += g.antonyms.length;
      }
    }
    return n;
  }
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

  /// 오답노트 동일 문항. 대소문자와 연속 공백은 구분하지 않는다.
  static String normalizeToken(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  /// 영어와 뜻이 같으면 테마가 달라도 같은 문제로 본다.
  String get problemKey =>
      '${WordWrongRecord.normalizeToken(en)}|${WordWrongRecord.normalizeToken(ko)}';

  String get key => '$themeId::${WordWrongRecord.normalizeToken(en)}';

  bool isSameProblem(WordWrongRecord other) => problemKey == other.problemKey;

  bool isSameWord({required String themeId, required String en}) =>
      this.themeId == themeId &&
      WordWrongRecord.normalizeToken(this.en) ==
          WordWrongRecord.normalizeToken(en);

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
    this.quizType = WordQuizType.meaningChoice,
    this.clozeSentence,
    this.exampleKo,
    this.exampleEn,
    this.targetLemma,
    this.vocabMode,
    this.pos,
  });

  final String themeId;
  final String promptKo;
  final String correctEn;
  final List<String> choices;
  final WordQuizType quizType;
  final String? clozeSentence;
  final String? exampleKo;
  final String? exampleEn;
  final String? targetLemma;
  final WordVocabMode? vocabMode;
  /// 문항 품사 (전치사·부사 구분 안내용). 진도 키와 무관.
  final String? pos;

  bool get isClozeHandwriting => quizType == WordQuizType.clozeHandwriting;
}
