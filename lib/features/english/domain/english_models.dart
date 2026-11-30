import 'package:morpheusmath/features/english/domain/english_accuracy_grading.dart';

/// English learning models for passage-based activities.
/// Supports user input or OCR for 지문 (passages).
/// Types: sentence reorder, spot difference, content mismatch, word scramble + complete.

class EnglishPassage {
  const EnglishPassage({
    required this.id,
    required this.title,
    required this.text,
    this.translation,
    this.level = 'intermediate',
    this.koreanTranslations,
    this.aiProblemBanks,
    this.extractionAnswer,
    this.extractionExplanation,
  });

  final String id;
  final String title;
  final String text;
  final String? translation;
  final String level; // elementary, intermediate, advanced
  final List<String>? koreanTranslations; // per-sentence Korean translations (aligned with sentences)
  final Map<String, dynamic>? aiProblemBanks; // e.g. 'title': list or rich {'questions':.., 'good':.., 'bad':..}, 'grammar': list of items, etc. Flexible for per-type rich editing data (title sources).

  /// AI 지문축출 시 문제 유형이면 함께 저장되는 정답·해설.
  final String? extractionAnswer;
  final String? extractionExplanation;

  bool get hasExtractionSolution =>
      (extractionAnswer?.trim().isNotEmpty ?? false) ||
      (extractionExplanation?.trim().isNotEmpty ?? false);

  List<String> get sentences => splitSentences(text);

  /// 학습 화면에 보여줄 지문. AI가 넣은 문장 구분 `//` 는 보이지 않게 한다.
  String get displayText => toDisplayText(text);

  /// AI 지문축출이 문장 사이에 넣는 구분 기호. `http://` 는 제외.
  static final sentenceMarkerPattern = RegExp(r'(?<!:)//');

  static bool hasSentenceMarkers(String text) =>
      sentenceMarkerPattern.hasMatch(text);

  static String toDisplayText(String text) {
    if (text.isEmpty) return text;
    if (!hasSentenceMarkers(text)) return text;
    return text
        .replaceAll(RegExp(r'[ \t]*(?<!:)//[ \t]*'), ' ')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r' *\n *'), '\n')
        .trim();
  }

  /// Basic sentence splitter.
  /// AI 축출 지문은 `//` 단위. OCR·직접 입력은 마침표(. ! ?) 단위이되
  /// Mr. / Miss. / U.S. / J. K. 같은 약어·이니셜에서는 나누지 않는다.
  static List<String> splitSentences(String text) {
    if (text.trim().isEmpty) return const [];
    if (hasSentenceMarkers(text)) {
      return text
          .split(sentenceMarkerPattern)
          .map((s) => s.replaceAll(RegExp(r'\s+'), ' ').trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }
    return _splitByTerminalPunctuation(text);
  }

  /// 문장 끝이 아닌 마침표. 긴 것부터 바꿔야 U.S.A. 가 U.S. 에 먹히지 않는다.
  static const _nonTerminalAbbrevs = <String>[
    'U.S.A.', 'Ph.D.', 'Messrs.', 'Miss.', 'Mrs.',
    'e.g.', 'i.e.', 'a.m.', 'p.m.', 'A.M.', 'P.M.',
    'U.S.', 'U.K.', 'E.U.', 'D.C.', 'M.D.', 'B.A.', 'M.A.',
    'Mr.', 'Ms.', 'Dr.', 'Prof.', 'Sr.', 'Jr.', 'St.',
    'Rev.', 'Hon.', 'Capt.', 'Col.', 'Gen.', 'Lt.', 'Sgt.',
    'Mt.', 'Ft.', 'Ave.', 'Blvd.', 'Inc.', 'Ltd.', 'Corp.',
    'Co.', 'No.', 'Fig.', 'Vol.', 'Ch.', 'Dept.',
    'vs.', 'etc.', 'cf.', 'viz.', 'al.',
  ];

  static const _protectedDot = '\uE000';

  // 단어 중간(professional. / problems. 의 al. / ms.)은 약어가 아니다: 앞 글자가 영문이면 매칭하지 않는다.
  static final _abbrevDotPattern = RegExp(
    r'(?<![A-Za-z])(?:' +
        ((List<String>.of(_nonTerminalAbbrevs)
          ..sort((a, b) => b.length.compareTo(a.length)))
        .map(RegExp.escape)
        .join('|')) +
    r')',
    caseSensitive: false,
  );

  /// J. K. Rowling, E. B. White 처럼 한 글자 이니셜 + 다음이 이니셜이거나 고유명사.
  static final _initialDotPattern = RegExp(
    r'\b([A-Za-z])\.(?=\s+(?:[A-Za-z]\.|[A-Z][a-z]))',
  );

  static String _protectNonTerminalDots(String text) {
    var out = text.replaceAllMapped(_abbrevDotPattern, (m) {
      final token = m[0]!;
      return token.substring(0, token.length - 1) + _protectedDot;
    });
    return out.replaceAllMapped(
      _initialDotPattern,
      (m) => '${m[1]}$_protectedDot',
    );
  }

  static List<String> _splitByTerminalPunctuation(String text) {
    final cleaned = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (cleaned.isEmpty) return const [];
    final protected = _protectNonTerminalDots(cleaned);
    return protected
        .split(RegExp(r'(?<=[.!?])\s+'))
        .map((s) => s.replaceAll(_protectedDot, '.').trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  List<String> get words {
    return text
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
  }

  /// Returns the Korean translation for a specific sentence index, or null if not available.
  String? koreanForSentence(int index) {
    if (koreanTranslations == null || index < 0 || index >= koreanTranslations!.length) {
      return null;
    }
    return koreanTranslations![index];
  }

  EnglishPassage copyWith({
    String? id,
    String? title,
    String? text,
    String? translation,
    String? level,
    List<String>? koreanTranslations,
    Map<String, dynamic>? aiProblemBanks,
    String? extractionAnswer,
    String? extractionExplanation,
    bool clearExtractionSolution = false,
  }) {
    return EnglishPassage(
      id: id ?? this.id,
      title: title ?? this.title,
      text: text ?? this.text,
      translation: translation ?? this.translation,
      level: level ?? this.level,
      koreanTranslations: koreanTranslations ?? this.koreanTranslations,
      aiProblemBanks: aiProblemBanks ?? this.aiProblemBanks,
      extractionAnswer: clearExtractionSolution
          ? null
          : (extractionAnswer ?? this.extractionAnswer),
      extractionExplanation: clearExtractionSolution
          ? null
          : (extractionExplanation ?? this.extractionExplanation),
    );
  }
}

enum EnglishActivityType {
  sentenceReorder,      // 문장 순서 재배열
  spotDifference,       // 원래 문장에서 달라진 부분 고르기 (문법 OK, 의미 차이)
  contentMismatch,      // 문단 내용과 다른 지문/요약 고르기
  wordScrambleComplete, // 단어 무작위 섞기 → 해석 제시 → 문장 완성
}

class EnglishActivity {
  const EnglishActivity({
    required this.passageId,
    required this.type,
    required this.instructionsKo,
    required this.instructionsEn,
    this.data, // type-specific: shuffled indices, options, etc.
  });

  final String passageId;
  final EnglishActivityType type;
  final String instructionsKo;
  final String instructionsEn;
  final Map<String, dynamic>? data;
}

/// Simple result for activities.
class EnglishActivityResult {
  const EnglishActivityResult({
    required this.activityType,
    required this.isCorrect,
    required this.score, // 0-100 or partial
    this.userOrder, // for reorder
    this.selectedIndex, // for MC types
    this.userSentence, // for scramble
  });

  final EnglishActivityType activityType;
  final bool isCorrect;
  final int score;
  final List<int>? userOrder;
  final int? selectedIndex;
  final String? userSentence;
}

/// ===== 영어문제 제작소 (지문 → 문장 순서 배열) 전용 모델 =====

/// 한 문제 아이템: 4개 문장 + 5지선다 순서 선택지.
class ReorderQuizItem {
  const ReorderQuizItem({
    required this.sentencesInCorrectOrder,
    this.displayPassage,
    this.question,
    this.options,
    this.correctIndex,
    this.explanation,
    this.correctSequence,
  });

  final List<String> sentencesInCorrectOrder;
  final String? displayPassage;
  final String? question;
  final List<String>? options;
  final int? correctIndex;
  final String? explanation;
  final String? correctSequence;

  bool get isMcFormat => options != null && options!.length >= 5 && correctIndex != null;

  bool isSelectedCorrect(int? selectedIndex) => selectedIndex != null && selectedIndex == correctIndex;
}

/// 문장삽입형 — 보기 문장 + (1)~(5) 삽입 위치 5지선다.
class InsertionQuizItem {
  const InsertionQuizItem({
    required this.insertSentence,
    required this.displayPassage,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.correctPositionLabel,
  });

  final String insertSentence;
  final String displayPassage;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String correctPositionLabel;

  bool isSelectedCorrect(int? selectedIndex) =>
      selectedIndex != null && selectedIndex == correctIndex;
}

/// 제작소 순서배열 세션 결과 (3단계 보고 + 오답노트 연결에 사용)
class EnglishReorderSessionResult {
  const EnglishReorderSessionResult({
    required this.passageId,
    required this.passageTitle,
    required this.totalCount,
    required this.correctCount,
    required this.attempts, // 각 문제별 상세 (틀린 것만 저장 추천)
    required this.totalElapsedMs,
  });

  final String passageId;
  final String passageTitle;
  final int totalCount;
  final int correctCount;
  final List<ReorderAttempt> attempts;
  final int totalElapsedMs;

  int get wrongCount => totalCount - correctCount;
  double get accuracy => totalCount == 0 ? 0 : correctCount / totalCount;

  String get gradeLabel {
    final acc = (accuracy * 100).round();
    if (acc >= 90) return 'S';
    if (acc >= 80) return 'A';
    if (acc >= 65) return 'B';
    return 'C';
  }
}

class ReorderAttempt {
  const ReorderAttempt({
    required this.item,
    required this.isCorrect,
    this.selectedIndex,
    this.selectedOption,
    this.userOrder = const [],
  });

  final ReorderQuizItem item;
  final int? selectedIndex;
  final String? selectedOption;
  final List<String> userOrder;
  final bool isCorrect;
}

/// 종합 유형 / 실전 시험 — 문항별 응답 기록.
class CompositeQuestionAttempt {
  const CompositeQuestionAttempt({
    required this.questionIndex,
    required this.question,
    required this.selectedIndex,
    required this.isCorrect,
    this.earnedPoints = 1,
    this.maxPoints = 1,
    this.descriptiveDetails,
  });

  final int questionIndex;
  final Map<String, dynamic> question;
  final int selectedIndex;
  final bool isCorrect;
  /// 서술형 부분 점수 (객관식은 0 또는 1).
  final double earnedPoints;
  final double maxPoints;
  final List<String>? descriptiveDetails;

  String get typeLabel =>
      (question['_typeLabel'] ?? question['_compositeType'] ?? '문제').toString();

  String get passageTitle =>
      (question['_passageTitle'] ?? '').toString();

  String optionText(int index) {
    final opts = question['options'] as List?;
    if (opts == null || index < 0 || index >= opts.length) return '-';
    return opts[index].toString();
  }

  int get correctIndex => (question['correctIndex'] as num?)?.toInt() ?? 0;
}

/// 종합 유형·실전 시험 세션 결과.
class EnglishCompositeSessionResult {
  const EnglishCompositeSessionResult({
    required this.sessionTitle,
    required this.sessionMode,
    required this.fallbackPassage,
    required this.attempts,
    required this.totalElapsedMs,
  });

  final String sessionTitle;
  /// `composite` | `practical_exam`
  final String sessionMode;
  final EnglishPassage fallbackPassage;
  final List<CompositeQuestionAttempt> attempts;
  final int totalElapsedMs;

  int get totalCount => attempts.length;
  int get correctCount => attempts.where((a) => a.isCorrect).length;
  int get wrongCount => totalCount - correctCount;
  double get accuracy => totalCount == 0 ? 0 : correctCount / totalCount;

  double get totalEarnedPoints =>
      attempts.fold(0.0, (sum, a) => sum + a.earnedPoints);
  double get totalMaxPoints =>
      attempts.fold(0.0, (sum, a) => sum + a.maxPoints);

  /// 실전 시험·서술형 부분점수 반영 100점 만점.
  double get scorePercent =>
      totalMaxPoints == 0 ? 0 : (totalEarnedPoints / totalMaxPoints) * 100;

  /// 서술형 부분점수가 있으면 점수 %, 아니면 정답 개수 비율 %.
  bool get usesPointScoring =>
      sessionMode == 'practical_exam' ||
      attempts.any((a) => a.maxPoints > 1);

  int get accuracyPercent => usesPointScoring
      ? scorePercent.round()
      : (accuracy * 100).round();

  bool get showsGrade => EnglishAccuracyGrading.showsGrade(totalCount);

  /// 정답률 기준 S/A/B/C. [minProblemsForGrade] 미만이면 null.
  String? get gradeLabel =>
      EnglishAccuracyGrading.gradeFromPercent(
        accuracyPercent,
        totalCount: totalCount,
      );

  List<CompositeQuestionAttempt> get wrongAttempts =>
      attempts.where((a) => a.earnedPoints < a.maxPoints).toList();

  List<Map<String, dynamic>> get wrongQuestions => [
        for (final a in wrongAttempts) Map<String, dynamic>.from(a.question),
      ];

  String get subtitle {
    if (sessionMode == 'practical_exam') return '실전 종합 연습';
    return '종합 유형';
  }
}

/// ===== 단어 학습모드 (지문 기반) =====

/// 유의어/반의어 범위 선택 (사용자 요청)
enum SynAntScope {
  basic,                    // 기본 (지문 단어 중심, syn/ant 최소)
  synonyms,                 // 유의어 중심
  synonymsAndAntonyms,      // 유의어 + 반의어
  full,                     // 고등 풀 (syn + ant + difference/example 풍부)
}

extension SynAntScopeX on SynAntScope {
  String get labelKo => switch (this) {
        SynAntScope.basic => '기본 (뜻 중심)',
        SynAntScope.synonyms => '유의어 중심',
        SynAntScope.synonymsAndAntonyms => '유의어 + 반의어',
        SynAntScope.full => '고등 풀 (syn + ant + 예시)',
      };

  bool get includeSynonyms => this != SynAntScope.basic;
  bool get includeAntonyms =>
      this == SynAntScope.synonymsAndAntonyms || this == SynAntScope.full;
  bool get useFullDetail => this == SynAntScope.full;
}

/// 지문에서 추출 + band + scope 로 enrich 된 단어 항목
class PassageWordEntry {
  const PassageWordEntry({
    required this.word,
    required this.contextSentence,
    this.synonyms = const [],
    this.antonyms = const [],
    this.example,
    this.difference,
  });

  final String word;                 // 원본 단어 (지문에서)
  final String contextSentence;      // 지문에서 사용된 예시 문장 (가능하면)
  final List<String> synonyms;
  final List<String> antonyms;
  final String? example;
  final String? difference;          // high group의 difference 설명

  bool get hasSynOrAnt => synonyms.isNotEmpty || antonyms.isNotEmpty;
}
