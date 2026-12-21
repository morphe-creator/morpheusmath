/// 제2외국어관(일본어·한자 학습소) 공용 데이터 모델.
///
/// 모든 획 좌표는 0.0 ~ 1.0 정규화 좌표계를 사용한다.
/// (0, 0)은 정사각형 필기 캔버스의 좌상단, (1, 1)은 우하단이다.
library;

import 'package:flutter/material.dart';

/// 한 획의 가이드 경로.
class StrokeGuide {
  const StrokeGuide({required this.points, this.hint});

  /// 0.0~1.0 정규화 좌표 목록(최소 2점).
  final List<Offset> points;

  /// 선택적 획 방향 힌트(예: "왼쪽에서 오른쪽으로 살짝 올려 긋기").
  final String? hint;

  factory StrokeGuide.fromJson(Map<String, dynamic> json) {
    final rawPoints = (json['points'] as List<dynamic>? ?? const []);
    final parsed = <Offset>[];
    for (final p in rawPoints) {
      if (p is List && p.length >= 2) {
        final x = (p[0] as num).toDouble().clamp(0.0, 1.0);
        final y = (p[1] as num).toDouble().clamp(0.0, 1.0);
        parsed.add(Offset(x, y));
      }
    }
    return StrokeGuide(points: parsed, hint: json['hint'] as String?);
  }
}

/// 기초 단어 예시(글자 학습 및 읽기 퀴즈에 함께 사용).
class LanguageExampleWord {
  const LanguageExampleWord({
    required this.word,
    required this.reading,
    required this.romaji,
    required this.meaningKo,
    this.horongTitle = '',
    this.horongText = '',
    this.kanjiIds = const [],
  });

  /// 일본어 표기(예: あめ, カメラ, 日本)
  final String word;

  /// 읽기(히라가나 또는 한글 발음 안내)
  final String reading;

  /// 로마자 표기
  final String romaji;

  /// 한국어 뜻
  final String meaningKo;

  /// Step 1 핵심 단어: 오른쪽 호롱이 설명(선택).
  final String horongTitle;
  final String horongText;

  /// Step 1 핵심 단어와 이어지는 연계 한자 entry id(선택).
  final List<String> kanjiIds;

  factory LanguageExampleWord.fromJson(Map<String, dynamic> json) {
    return LanguageExampleWord(
      word: json['word'] as String? ?? '',
      reading: json['reading'] as String? ?? '',
      romaji: json['romaji'] as String? ?? '',
      meaningKo: json['meaningKo'] as String? ?? '',
      horongTitle: json['horongTitle'] as String? ?? '',
      horongText: json['horongText'] as String? ?? '',
      kanjiIds: (json['kanjiIds'] as List<dynamic>? ?? const [])
          .map((e) => '$e')
          .toList(growable: false),
    );
  }
}

/// 가나 문자 종류.
enum KanaScript {
  hiragana('히라가나'),
  katakana('가타카나');

  const KanaScript(this.labelKo);
  final String labelKo;
}

/// 히라가나 · 가타카나 한 글자 데이터.
class KanaCharacter {
  const KanaCharacter({
    required this.id,
    required this.char,
    required this.script,
    required this.rowId,
    required this.romaji,
    required this.koreanPronunciation,
    required this.strokes,
    this.mnemonic,
    this.mnemonicImageAsset,
    this.examples = const [],
  });

  final String id;
  final String char;
  final KanaScript script;
  final String rowId;
  final String romaji;
  final String koreanPronunciation;
  final List<StrokeGuide> strokes;
  final String? mnemonic;
  final String? mnemonicImageAsset;
  final List<LanguageExampleWord> examples;

  int get strokeCount => strokes.length;

  factory KanaCharacter.fromJson(Map<String, dynamic> json) {
    final scriptRaw = json['script'] as String? ?? 'hiragana';
    final script = scriptRaw == 'katakana'
        ? KanaScript.katakana
        : KanaScript.hiragana;
    return KanaCharacter(
      id: json['id'] as String? ?? '',
      char: json['char'] as String? ?? '',
      script: script,
      rowId: json['rowId'] as String? ?? '',
      romaji: json['romaji'] as String? ?? '',
      koreanPronunciation: json['koreanPronunciation'] as String? ?? '',
      mnemonic: json['mnemonic'] as String?,
      mnemonicImageAsset: json['mnemonicImageAsset'] as String?,
      strokes: (json['strokes'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(StrokeGuide.fromJson)
          .toList(growable: false),
      examples: (json['examples'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(LanguageExampleWord.fromJson)
          .toList(growable: false),
    );
  }
}

/// 가나 행별 학습 단원(예: 히라가나 あ행).
class KanaUnit {
  const KanaUnit({
    required this.id,
    required this.number,
    required this.title,
    required this.script,
    required this.summary,
    required this.characters,
    this.isReady = true,
    this.reviewWords = const [],
    this.questions = const [],
    this.comparisonCards = const [],
  });

  final String id;
  final int number;
  final String title;
  final KanaScript script;
  final String summary;
  final List<KanaCharacter> characters;
  final List<LanguageExampleWord> reviewWords;
  final List<ReadingQuizItem> questions;
  final List<LanguageGuideCard> comparisonCards;
  final bool isReady;

  factory KanaUnit.fromJson(Map<String, dynamic> json) {
    final scriptRaw = json['script'] as String? ?? 'hiragana';
    return KanaUnit(
      id: json['id'] as String? ?? '',
      number: (json['number'] as num?)?.toInt() ?? 1,
      title: json['title'] as String? ?? '',
      script: scriptRaw == 'katakana'
          ? KanaScript.katakana
          : KanaScript.hiragana,
      summary: json['summary'] as String? ?? '',
      isReady: json['isReady'] as bool? ?? true,
      characters: (json['characters'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(KanaCharacter.fromJson)
          .toList(growable: false),
      reviewWords: _parseWords(json['reviewWords']),
      questions: _parseQuizItems(json['questions']),
      comparisonCards: _parseGuideCards(json['comparisonCards']),
    );
  }
}

/// 한자 한 글자(한국 한자 ↔ 일본 상용한자 비교 포함).
class KanjiEntry {
  const KanjiEntry({
    required this.id,
    required this.char,
    required this.koreanHunEum,
    required this.radical,
    required this.radicalMeaning,
    required this.onyomi,
    required this.kunyomi,
    required this.jlptLevel,
    required this.strokes,
    this.comparisonNote,
    this.koreanExamples = const [],
    this.japaneseExamples = const [],
  });

  final String id;
  final String char;

  /// 한국식 훈음(예: "날 일")
  final String koreanHunEum;

  /// 부수(예: "日")
  final String radical;
  final String radicalMeaning;

  /// 일본 음독 목록(예: ["ニチ", "ジツ"])
  final List<String> onyomi;

  /// 일본 훈독 목록(예: ["ひ", "か"])
  final List<String> kunyomi;

  /// JLPT 급수(예: "N5")
  final String jlptLevel;

  final List<StrokeGuide> strokes;

  /// 한국 한자와 일본 상용한자의 자형/용법 비교 메모.
  final String? comparisonNote;

  /// 한국어 한자어 예시(예: ["일요일(日曜日)", "일기(日記)"])
  final List<String> koreanExamples;

  /// 일본어 단어 예시
  final List<LanguageExampleWord> japaneseExamples;

  int get strokeCount => strokes.length;

  factory KanjiEntry.fromJson(Map<String, dynamic> json) {
    return KanjiEntry(
      id: json['id'] as String? ?? '',
      char: json['char'] as String? ?? '',
      koreanHunEum: json['koreanHunEum'] as String? ?? '',
      radical: json['radical'] as String? ?? '',
      radicalMeaning: json['radicalMeaning'] as String? ?? '',
      onyomi: (json['onyomi'] as List<dynamic>? ?? const [])
          .map((e) => '$e')
          .toList(growable: false),
      kunyomi: (json['kunyomi'] as List<dynamic>? ?? const [])
          .map((e) => '$e')
          .toList(growable: false),
      jlptLevel: json['jlptLevel'] as String? ?? 'N5',
      comparisonNote: json['comparisonNote'] as String?,
      strokes: (json['strokes'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(StrokeGuide.fromJson)
          .toList(growable: false),
      koreanExamples: (json['koreanExamples'] as List<dynamic>? ?? const [])
          .map((e) => '$e')
          .toList(growable: false),
      japaneseExamples: (json['japaneseExamples'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(LanguageExampleWord.fromJson)
          .toList(growable: false),
    );
  }
}

/// 한자 단원.
class KanjiUnit {
  const KanjiUnit({
    required this.id,
    required this.number,
    required this.title,
    required this.summary,
    required this.entries,
    this.isReady = true,
  });

  final String id;
  final int number;
  final String title;
  final String summary;
  final List<KanjiEntry> entries;
  final bool isReady;

  factory KanjiUnit.fromJson(Map<String, dynamic> json) {
    return KanjiUnit(
      id: json['id'] as String? ?? '',
      number: (json['number'] as num?)?.toInt() ?? 1,
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      isReady: json['isReady'] as bool? ?? true,
      entries: (json['entries'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(KanjiEntry.fromJson)
          .toList(growable: false),
    );
  }
}

/// 청해 문항의 화자별 대본 한 줄(풀이 후 복습 및 음원 생성용).
class ListeningTranscriptLine {
  const ListeningTranscriptLine({
    required this.speaker,
    required this.ja,
    required this.ko,
  });

  /// 화자 코드("M": 남자, "F": 여자, "N": 안내/질문)
  final String speaker;
  final String ja;
  final String ko;

  String get speakerLabel => switch (speaker.toUpperCase()) {
    'M' => '남자',
    'F' => '여자',
    _ => '안내',
  };

  factory ListeningTranscriptLine.fromJson(Map<String, dynamic> json) {
    return ListeningTranscriptLine(
      speaker: json['speaker'] as String? ?? 'N',
      ja: json['ja'] as String? ?? '',
      ko: json['ko'] as String? ?? '',
    );
  }
}

/// JLPT 영역별 호롱이의 체계적 공략 가이드.
class JlptHorongGuide {
  const JlptHorongGuide({
    required this.title,
    required this.greeting,
    required this.examPurpose,
    required this.solvingSteps,
    this.listeningPoints = const [],
    this.trapPatterns = const [],
  });

  final String title;
  final String greeting;
  final String examPurpose;
  final List<String> solvingSteps;
  final List<String> listeningPoints;
  final List<String> trapPatterns;

  factory JlptHorongGuide.fromJson(Map<String, dynamic> json) {
    List<String> strList(String key) => (json[key] as List<dynamic>? ?? const [])
        .whereType<String>()
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList(growable: false);

    return JlptHorongGuide(
      title: json['title'] as String? ?? '호롱이의 유형 공략',
      greeting: json['greeting'] as String? ?? '',
      examPurpose: json['examPurpose'] as String? ?? '',
      solvingSteps: strList('solvingSteps'),
      listeningPoints: strList('listeningPoints'),
      trapPatterns: strList('trapPatterns'),
    );
  }
}

/// 읽기·듣기·JLPT 공용 4지선다 퀴즈 문항.
class ReadingQuizItem {
  const ReadingQuizItem({
    required this.id,
    required this.prompt,
    required this.choices,
    required this.correctIndex,
    required this.explanation,
    this.badge,
    this.ttsText,
    this.subPrompt,
    this.isListening = false,
    this.listeningType,
    this.audioAsset,
    this.listeningLines = const [],
    this.listeningPoint,
    this.trapAnalysis,
  });

  final String id;

  /// 문제 본문(예: 글자 'あ' 또는 질문 문장)
  final String prompt;

  /// 부제(예: "알맞은 발음을 고르세요")
  final String? subPrompt;

  /// 상단 배지(예: "글자 → 발음", "JLPT N5 · 문자")
  final String? badge;

  /// 원어민 듣기 버튼에 연결할 일본어 텍스트(선택)
  final String? ttsText;
  final bool isListening;

  /// 청해 세부 유형(예: "과제 이해", "포인트 이해", "발화 표현", "즉시 응답")
  final String? listeningType;

  /// 내장 청해 음원 asset 경로(예: "assets/second_language/audio/jlpt/n5_listening_01.mp3")
  final String? audioAsset;

  /// 풀이 후 공개되는 화자별 일본어 대본 + 한국어 해석
  final List<ListeningTranscriptLine> listeningLines;

  /// 호롱이의 듣기·풀이 핵심 포인트
  final String? listeningPoint;

  /// 호롱이의 오답 함정 분석
  final String? trapAnalysis;

  /// 4개 보기
  final List<String> choices;

  /// 정답 인덱스(0-based)
  final int correctIndex;

  /// 정답 해설
  final String explanation;

  factory ReadingQuizItem.fromJson(Map<String, dynamic> json) {
    return ReadingQuizItem(
      id: json['id'] as String? ?? '',
      prompt: json['prompt'] as String? ?? '',
      subPrompt: json['subPrompt'] as String?,
      badge: json['badge'] as String?,
      ttsText: json['ttsText'] as String?,
      isListening: json['isListening'] as bool? ?? false,
      listeningType: json['listeningType'] as String?,
      audioAsset: json['audioAsset'] as String?,
      listeningLines: (json['listeningLines'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ListeningTranscriptLine.fromJson)
          .toList(growable: false),
      listeningPoint: json['listeningPoint'] as String?,
      trapAnalysis: json['trapAnalysis'] as String?,
      choices: (json['choices'] as List<dynamic>? ?? const [])
          .map((e) => '$e')
          .toList(growable: false),
      correctIndex: (json['correctIndex'] as num?)?.toInt() ?? 0,
      explanation: json['explanation'] as String? ?? '',
    );
  }
}

/// JLPT 급수 트랙(N5~N1).
class JlptLevelTrack {
  const JlptLevelTrack({
    required this.id,
    required this.level,
    required this.number,
    required this.title,
    required this.summary,
    required this.questions,
    this.isReady = false,
    this.horongGuide,
  });

  final String id;
  final String level;
  final int number;
  final String title;
  final String summary;
  final List<ReadingQuizItem> questions;
  final bool isReady;
  final JlptHorongGuide? horongGuide;

  factory JlptLevelTrack.fromJson(Map<String, dynamic> json) {
    final rawGuide = json['horongGuide'];
    return JlptLevelTrack(
      id: json['id'] as String? ?? '',
      level: json['level'] as String? ?? 'N5',
      number: (json['number'] as num?)?.toInt() ?? 1,
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      isReady: json['isReady'] as bool? ?? false,
      horongGuide: rawGuide is Map<String, dynamic>
          ? JlptHorongGuide.fromJson(rawGuide)
          : null,
      questions: (json['questions'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ReadingQuizItem.fromJson)
          .toList(growable: false),
    );
  }
}

/// 기초 어휘·회화 단원 슬롯(도토 확장용).
class VocabConversationUnit {
  const VocabConversationUnit({
    required this.id,
    required this.number,
    required this.title,
    required this.summary,
    required this.words,
    this.isReady = false,
    this.questions = const [],
    this.conceptCards = const [],
    this.lesson = const SchoolLessonSteps(),
  });

  final String id;
  final int number;
  final String title;
  final String summary;
  final List<LanguageExampleWord> words;
  final bool isReady;
  final List<ReadingQuizItem> questions;
  final List<LanguageGuideCard> conceptCards;

  /// 교과서 기초 코스 Step 학습용 선택 데이터(없으면 기존 화면을 그대로 쓴다).
  final SchoolLessonSteps lesson;

  /// 새 문장·대화 Step 템플릿으로 열 수 있는 단원인지.
  bool get hasStepLesson => lesson.hasContent;

  factory VocabConversationUnit.fromJson(Map<String, dynamic> json) {
    return VocabConversationUnit(
      id: json['id'] as String? ?? '',
      number: (json['number'] as num?)?.toInt() ?? 1,
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      isReady: json['isReady'] as bool? ?? false,
      words: _parseWords(json['words']),
      questions: _parseQuizItems(json['questions']),
      conceptCards: _parseGuideCards(json['conceptCards']),
      lesson: SchoolLessonSteps.fromJson(json),
    );
  }
}

List<LanguageExampleWord> _parseWords(Object? raw) =>
    (raw as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(LanguageExampleWord.fromJson)
        .toList(growable: false);

List<ReadingQuizItem> _parseQuizItems(Object? raw) =>
    (raw as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(ReadingQuizItem.fromJson)
        .toList(growable: false);

class LanguageGuideCard {
  const LanguageGuideCard({
    required this.title,
    required this.text,
    this.glyphs = const [],
  });

  final String title;
  final String text;
  final List<String> glyphs;

  factory LanguageGuideCard.fromJson(Map<String, dynamic> json) =>
      LanguageGuideCard(
        title: json['title'] as String? ?? '',
        text: json['text'] as String? ?? '',
        glyphs: (json['glyphs'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .toList(growable: false),
      );
}

List<LanguageGuideCard> _parseGuideCards(Object? raw) =>
    (raw as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(LanguageGuideCard.fromJson)
        .where((card) => card.title.isNotEmpty && card.text.isNotEmpty)
        .toList(growable: false);

/// 교과서 기초 코스 단원의 Step 학습 데이터(모두 선택 필드).
///
/// JSON 단원 객체에 `dialogue`, `patternExamples`, `vocabulary`, `linkedKanji`,
/// `sentenceBuilds`, `stepGuides`를 선택적으로 추가한다. 없는 단원은 빈 값이다.
class SchoolLessonSteps {
  const SchoolLessonSteps({
    this.dialogue = const [],
    this.patternExamples = const [],
    this.vocabulary = const [],
    this.linkedKanji = const [],
    this.sentenceBuilds = const [],
    this.stepGuides = const {},
    this.commonMistakes = const [],
  });

  /// Step 1 상황 대화 턴.
  final List<DialogueTurn> dialogue;

  /// Step 2 대표 예문.
  final List<LanguageExampleWord> patternExamples;

  /// Step 3 단원 핵심 어휘 카드(비어 있으면 단원 `words`를 쓴다).
  final List<LanguageExampleWord> vocabulary;

  /// Step 3 연계 한자.
  final List<LinkedKanjiRef> linkedKanji;

  /// Step 4 문장 조합 문항.
  final List<SentenceBuildItem> sentenceBuilds;

  /// Step별 호롱이 해설. 키: dialogue, pattern, vocab, build, quiz.
  final Map<String, List<LanguageGuideCard>> stepGuides;

  /// Step 3 한국인 흔한 실수 교정 카드(선택).
  final List<CommonMistake> commonMistakes;

  bool get hasContent =>
      dialogue.isNotEmpty ||
      sentenceBuilds.isNotEmpty ||
      linkedKanji.isNotEmpty ||
      vocabulary.isNotEmpty;

  factory SchoolLessonSteps.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> maps(Object? raw) =>
        (raw as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .toList(growable: false);
    final guides = <String, List<LanguageGuideCard>>{};
    final rawGuides = json['stepGuides'];
    if (rawGuides is Map<String, dynamic>) {
      for (final entry in rawGuides.entries) {
        guides[entry.key] = _parseGuideCards(entry.value);
      }
    }
    return SchoolLessonSteps(
      dialogue: maps(json['dialogue'])
          .map(DialogueTurn.fromJson)
          .where((t) => t.japanese.isNotEmpty)
          .toList(growable: false),
      patternExamples: _parseWords(json['patternExamples']),
      vocabulary: _parseWords(json['vocabulary']),
      linkedKanji: maps(json['linkedKanji'])
          .map(LinkedKanjiRef.fromJson)
          .where((k) => k.kanjiId.isNotEmpty)
          .toList(growable: false),
      sentenceBuilds: maps(json['sentenceBuilds'])
          .map(SentenceBuildItem.fromJson)
          .where((b) => b.tokens.isNotEmpty && b.answer.isNotEmpty)
          .toList(growable: false),
      stepGuides: guides,
      commonMistakes: maps(json['commonMistakes'])
          .map(CommonMistake.fromJson)
          .where((m) => m.wrong.isNotEmpty && m.natural.isNotEmpty)
          .toList(growable: false),
    );
  }
}

/// Step 1 상황 대화의 한 턴.
class DialogueTurn {
  const DialogueTurn({
    required this.speaker,
    required this.japanese,
    required this.reading,
    required this.meaningKo,
    this.speakerKo = '',
    this.horongTitle = '',
    this.horongText = '',
    this.alternativeResponses = const [],
  });

  final String speaker;
  final String speakerKo;
  final String japanese;

  /// 후리가나·읽기.
  final String reading;
  final String meaningKo;

  /// 이 턴이 열릴 때 오른쪽 호롱이가 설명하는 내용(선택).
  final String horongTitle;
  final String horongText;

  /// 같은 상황에서 할 수 있는 다른 대답과 인상 비교(선택).
  final List<AlternativeResponse> alternativeResponses;

  factory DialogueTurn.fromJson(Map<String, dynamic> json) => DialogueTurn(
    speaker: json['speaker'] as String? ?? '',
    speakerKo: json['speakerKo'] as String? ?? '',
    japanese: json['japanese'] as String? ?? '',
    reading: json['reading'] as String? ?? '',
    meaningKo: json['meaningKo'] as String? ?? '',
    horongTitle: json['horongTitle'] as String? ?? '',
    horongText: json['horongText'] as String? ?? '',
    alternativeResponses:
        (json['alternativeResponses'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(AlternativeResponse.fromJson)
            .where((a) => a.japanese.isNotEmpty)
            .toList(growable: false),
  );
}

/// 같은 상황의 다른 대답 하나와 상대에게 주는 인상.
class AlternativeResponse {
  const AlternativeResponse({
    required this.japanese,
    required this.meaningKo,
    required this.impression,
    this.reading = '',
    this.impressionNote = '',
  });

  final String japanese;
  final String reading;
  final String meaningKo;

  /// 인상 이름(예: 정중함, 친근함, 다소 거리감).
  final String impression;
  final String impressionNote;

  factory AlternativeResponse.fromJson(Map<String, dynamic> json) =>
      AlternativeResponse(
        japanese: json['japanese'] as String? ?? '',
        reading: json['reading'] as String? ?? '',
        meaningKo: json['meaningKo'] as String? ?? '',
        impression: json['impression'] as String? ?? '',
        impressionNote: json['impressionNote'] as String? ?? '',
      );
}

/// 한국인이 흔히 틀리는 표현과 자연스러운 표현의 대비 카드.
class CommonMistake {
  const CommonMistake({
    required this.wrong,
    required this.natural,
    this.title = '',
    this.wrongNote = '',
    this.naturalNote = '',
    this.explanation = '',
  });

  final String title;

  /// ❌ 흔한 실수.
  final String wrong;
  final String wrongNote;

  /// ⭕ 자연스러운 표현.
  final String natural;
  final String naturalNote;
  final String explanation;

  factory CommonMistake.fromJson(Map<String, dynamic> json) => CommonMistake(
    title: json['title'] as String? ?? '',
    wrong: json['wrong'] as String? ?? '',
    wrongNote: json['wrongNote'] as String? ?? '',
    natural: json['natural'] as String? ?? '',
    naturalNote: json['naturalNote'] as String? ?? '',
    explanation: json['explanation'] as String? ?? '',
  );
}

/// Step 3 연계 한자 참조(기존 한자 자산의 entry id와 소속 단원 id).
class LinkedKanjiRef {
  const LinkedKanjiRef({
    required this.kanjiId,
    required this.unitId,
    this.note = '',
  });

  final String kanjiId;
  final String unitId;
  final String note;

  factory LinkedKanjiRef.fromJson(Map<String, dynamic> json) => LinkedKanjiRef(
    kanjiId: json['kanjiId'] as String? ?? '',
    unitId: json['unitId'] as String? ?? '',
    note: json['note'] as String? ?? '',
  );
}

/// Step 4 어순 토큰 카드로 문장을 완성하는 문항.
class SentenceBuildItem {
  const SentenceBuildItem({
    required this.id,
    required this.promptKo,
    required this.tokens,
    required this.answer,
    required this.meaningKo,
    this.hint = '',
    this.explanation = '',
  });

  final String id;

  /// 한국어 과제(예: '「이것은 공책입니다.」를 일본어로 만들어요.')
  final String promptKo;

  /// 섞어서 보여 줄 토큰 카드(방해 카드 포함 가능).
  final List<String> tokens;

  /// 정답 순서의 토큰.
  final List<String> answer;
  final String meaningKo;
  final String hint;
  final String explanation;

  /// 완성 문장(TTS용).
  String get sentence => answer.join();

  factory SentenceBuildItem.fromJson(Map<String, dynamic> json) {
    List<String> strings(Object? raw) => (raw as List<dynamic>? ?? const [])
        .map((e) => '$e')
        .toList(growable: false);
    return SentenceBuildItem(
      id: json['id'] as String? ?? '',
      promptKo: json['promptKo'] as String? ?? '',
      tokens: strings(json['tokens']),
      answer: strings(json['answer']),
      meaningKo: json['meaningKo'] as String? ?? '',
      hint: json['hint'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
    );
  }
}
