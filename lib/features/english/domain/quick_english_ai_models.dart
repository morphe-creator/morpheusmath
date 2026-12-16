import 'package:morpheusmath/core/constants/star_economy.dart';

/// 빠른 AI 분석소: 생성 유형.
enum QuickAiOutputType {
  problemSet,
  workbook;

  String get labelKo => switch (this) {
        QuickAiOutputType.problemSet => '문제세트',
        QuickAiOutputType.workbook => '학원형 워크북',
      };

  String get descriptionKo => switch (this) {
        QuickAiOutputType.problemSet => '지문 분석 + 변형 문제 + 해설',
        QuickAiOutputType.workbook => '학원 배포용 7단계 암기·훈련 워크북 + 정답지',
      };
}

/// 빠른 AI 분석소: 난이도 3단계.
enum QuickAiLevel {
  low,
  mid,
  high;

  String get labelKo => switch (this) {
        QuickAiLevel.low => '하',
        QuickAiLevel.mid => '중',
        QuickAiLevel.high => '상',
      };

  String get badgeKo => switch (this) {
        QuickAiLevel.low => '난이도 하',
        QuickAiLevel.mid => '난이도 중',
        QuickAiLevel.high => '난이도 상',
      };

  /// 유형별 한 줄 설명.
  String styleKo(QuickAiOutputType type) => switch (type) {
        QuickAiOutputType.problemSet => switch (this) {
            QuickAiLevel.low => '왕기초·반복학습형',
            QuickAiLevel.mid => '내신 기본·실전형',
            QuickAiLevel.high => '내신 킬러·심화형',
          },
        QuickAiOutputType.workbook => switch (this) {
            QuickAiLevel.low => '기초 다지기 워크북',
            QuickAiLevel.mid => '내신 대비 워크북',
            QuickAiLevel.high => '고난도 심화 워크북',
          },
      };

  String detailKo(QuickAiOutputType type) => switch (type) {
        QuickAiOutputType.problemSet => switch (this) {
            QuickAiLevel.low =>
              '발음·연상 팁 단어장 + 끊어읽기 직독직해 + 4단계 반복학습 문제',
            QuickAiLevel.mid =>
              '주제·요지·흐름 + 구문·어법 포인트 + 2단 실전 변형 문제(객관식 6 + 서술형 2)',
            QuickAiLevel.high =>
              '핵심 분석 + 유의어·패러프레이징표 + 문법 함정 + 변형 지문·킬러 서술형 심화',
          },
        QuickAiOutputType.workbook => switch (this) {
            QuickAiLevel.low => 'STEP 1~7 · 첫 글자 힌트 빈칸 · 3~4덩어리 배열 · 내용 O/X',
            QuickAiLevel.mid => 'STEP 1~7 · 어휘·문법 빈칸 · 오류 수정 · 5~7덩어리 배열',
            QuickAiLevel.high => 'STEP 1~7 · 구문·절 단위 빈칸 · 깊은 함정 · 단어 단위·어형 변화 배열',
          },
      };

  /// Word 테마 색(배지·STEP 배너). 상은 보라.
  String get themeHex => switch (this) {
        QuickAiLevel.low => '2E8B57',
        QuickAiLevel.mid => '2A6F7F',
        QuickAiLevel.high => '6B3FA0',
      };
}

/// 비용·제한.
abstract final class QuickEnglishAiConfig {
  /// 1회 생성 노랑 별 (StarEconomy 에서 따로 조절).
  static const yellowCost = StarEconomy.quickEnglishAnalysis;

  static const minSentences = 2;
  static const maxSentences = StarEconomy.passageMaxSentences;

  /// 구문 분석을 몇 문장씩 나눠 병렬 요청할지 (서버 토큰 상한 8192 대비).
  static const readingChunkSize = 10;

  /// 앱 안 경로(모페스쿨 마무리 안내).
  static const appPath =
      '1층 로비 → 영어학습실 → 영어문제 제작소 → 빠른 AI 분석소';
}

/// 빠른 분석소 과목. 영어와 비문학이 같은 결과 모델·Word·PDF 빌더를 쓴다.
enum QuickAiSubject { english, nonfiction }

/// 과목별 문서 문구(제목·표 머리글·안내 경로). 영어 값은 기존 Word 문구 그대로다.
class QuickAiLabels {
  const QuickAiLabels({
    required this.studioName,
    required this.appPath,
    required this.fileTag,
    required this.defaultTitle,
    required this.part1,
    required this.flowHeader,
    required this.vocabTitleLow,
    required this.vocabTitleMid,
    required this.vocabHeadLow,
    required this.vocabHeadMid,
    required this.part2,
    required this.analysisHeadNo,
    required this.analysisHead,
    required this.rowDirect,
    required this.rowKo,
    required this.rowTip,
    required this.pointsMid,
    required this.pointsHigh,
    required this.sheetLow,
    required this.sheetMid,
    required this.part4,
    required this.lexiconTitle,
    required this.lexiconHead,
    required this.trapsTitle,
    required this.trapsHead,
    required this.styleLow,
    required this.styleMid,
    required this.styleHigh,
    required this.detailLow,
    required this.detailMid,
    required this.detailHigh,
  });

  final String studioName;
  final String appPath;
  final String fileTag;
  final String defaultTitle;
  final String part1;
  final List<String> flowHeader;
  final String vocabTitleLow;
  final String vocabTitleMid;
  final List<String> vocabHeadLow;
  final List<String> vocabHeadMid;
  final String part2;
  final String analysisHeadNo;
  final String analysisHead;
  final String rowDirect;
  final String rowKo;
  final String rowTip;
  final String pointsMid;
  final String pointsHigh;
  final String sheetLow;
  final String sheetMid;
  final String part4;
  final String lexiconTitle;
  final List<String> lexiconHead;
  final String trapsTitle;
  final List<String> trapsHead;
  final String styleLow;
  final String styleMid;
  final String styleHigh;
  final String detailLow;
  final String detailMid;
  final String detailHigh;

  /// 문제세트 한 줄 유형 설명.
  String style(QuickAiLevel level) => switch (level) {
        QuickAiLevel.low => styleLow,
        QuickAiLevel.mid => styleMid,
        QuickAiLevel.high => styleHigh,
      };

  String detail(QuickAiLevel level) => switch (level) {
        QuickAiLevel.low => detailLow,
        QuickAiLevel.mid => detailMid,
        QuickAiLevel.high => detailHigh,
      };

  static const english = QuickAiLabels(
    studioName: '모페스쿨 빠른 AI 분석소',
    appPath: QuickEnglishAiConfig.appPath,
    fileTag: '빠른AI',
    defaultTitle: 'English Passage',
    part1: 'Part 1. 핵심 정리 & 단어장',
    flowHeader: ['흐름', '내용'],
    vocabTitleLow: '왕기초 친절 단어장',
    vocabTitleMid: '필수 어휘',
    vocabHeadLow: ['단어', '발음', '품사·기본형', '쉬운 뜻', '연상 팁 · 예문'],
    vocabHeadMid: ['어휘', '품사', '문맥상 뜻', '유의어', '반의어'],
    part2: 'Part 2. 전 문장 끊어 읽기 · 직독직해',
    analysisHeadNo: 'No',
    analysisHead: '끊어 읽기 / 직독직해 / 자연 해석',
    rowDirect: '직독',
    rowKo: '해석',
    rowTip: 'Tip',
    pointsMid: '핵심 어법 포인트',
    pointsHigh: '킬러 어법 포인트',
    sheetLow: '4단계 반복학습 문제지',
    sheetMid: '실전 변형 문제지',
    part4: 'Part 4. 심화 — 내신 킬러 대비',
    lexiconTitle: '유의어 · 반의어 · 패러프레이징 정리표',
    lexiconHead: ['핵심 어휘', '유의어', '반의어', '패러프레이징'],
    trapsTitle: '고난도 문법 함정 체크리스트',
    trapsHead: ['☐', '문법 포인트', '함정', '판별 방법'],
    styleLow: '왕기초·반복학습형',
    styleMid: '내신 기본·실전형',
    styleHigh: '내신 킬러·심화형',
    detailLow: '발음·연상 팁 단어장 + 끊어읽기 직독직해 + 4단계 반복학습 문제',
    detailMid: '주제·요지·흐름 + 구문·어법 포인트 + 2단 실전 변형 문제(객관식 6 + 서술형 2)',
    detailHigh: '핵심 분석 + 유의어·패러프레이징표 + 문법 함정 + 변형 지문·킬러 서술형 심화',
  );

  static const nonfiction = QuickAiLabels(
    studioName: '모페스쿨 빠른 비문학 분석',
    appPath: QuickNonfictionAiConfig.appPath,
    fileTag: '빠른비문학',
    defaultTitle: '비문학 지문',
    part1: 'Part 1. 핵심 정리 & 어휘',
    flowHeader: ['글의 구조', '내용'],
    vocabTitleLow: '쉬운 어휘 풀이',
    vocabTitleMid: '필수 어휘',
    vocabHeadLow: ['어휘', '한자·어원', '품사', '쉬운 뜻', '연상 팁 · 예문'],
    vocabHeadMid: ['어휘', '품사', '문맥상 뜻', '유의어', '반의어'],
    part2: 'Part 2. 문단별 핵심 문장 · 요약 분석',
    analysisHeadNo: '문단',
    analysisHead: '핵심 문장 / 핵심어 / 요약',
    rowDirect: '핵심어',
    rowKo: '요약',
    rowTip: '독해 팁',
    pointsMid: '핵심 독해 포인트',
    pointsHigh: '킬러 독해 포인트',
    sheetLow: '기초 확인 문제지',
    sheetMid: '실전 변형 문제지',
    part4: 'Part 4. 심화 — 내신·수능 킬러 대비',
    lexiconTitle: '유의어 · 반의어 · 바꿔 쓰기 정리표',
    lexiconHead: ['핵심 어휘', '유의어', '반의어', '바꿔 쓰기'],
    trapsTitle: '고난도 독해 함정 체크리스트',
    trapsHead: ['☐', '독해 포인트', '함정', '판별 방법'],
    styleLow: '독해 기초·반복학습형',
    styleMid: '내신 기본·실전형',
    styleHigh: '내신·수능 킬러·심화형',
    detailLow: '쉬운 어휘 풀이 + 문단별 요약 + 기초 확인 문제(어휘·O/X·객관식)',
    detailMid: '주제·요지·구조 + 문단별 독해 포인트 + 2단 실전 변형 문제(객관식 6 + 서술형 2)',
    detailHigh: '핵심 분석 + 유의어·바꿔 쓰기표 + 독해 함정 + 변형 지문·킬러 서술형 심화',
  );

  static QuickAiLabels of(QuickAiSubject s) =>
      s == QuickAiSubject.english ? english : nonfiction;
}

/// 빠른 비문학 분석 비용·제한. 영어 빠른 분석과 같은 값을 쓴다.
abstract final class QuickNonfictionAiConfig {
  /// 1회 생성 노랑 별 (StarEconomy 에서 따로 조절).
  static const yellowCost = StarEconomy.quickNonfictionAnalysis;

  /// 문단 수 하한 · 상한, 문장 수 상한(영어 지문과 같은 상한).
  static const minParagraphs = 2;
  static const maxParagraphs = 15;
  static const maxSentences = QuickEnglishAiConfig.maxSentences;

  /// 문단 분석을 몇 문단씩 나눠 병렬 요청할지.
  static const paragraphChunkSize = 6;

  /// 앱 안 경로(모페스쿨 마무리 안내).
  static const appPath =
      '1층 로비 → 국어학습실 → 비문학 분석실 → 빠른 비문학 분석';
}

/// 생성 단계 하나(진행 표시용).
enum QuickAiStageStatus { pending, running, done, failed }

class QaSentence {
  QaSentence({
    required this.no,
    required this.en,
    this.chunked = '',
    this.direct = '',
    this.ko = '',
    this.tip = '',
  });

  final int no;
  final String en;
  String chunked;
  String direct;
  String ko;
  String tip;
}

class QaVocab {
  QaVocab({
    required this.word,
    this.pron = '',
    this.pos = '',
    this.meaning = '',
    this.tip = '',
    this.example = '',
    this.synonyms = '',
    this.antonyms = '',
  });

  final String word;
  final String pron;
  final String pos;
  final String meaning;
  final String tip;
  final String example;
  final String synonyms;
  final String antonyms;
}

/// 문제세트 문항. [kind]: mc / short / ox / order / writing.
class QaQuestion {
  QaQuestion({
    required this.section,
    required this.kind,
    required this.stem,
    this.passage = '',
    List<String>? options,
    this.answerIndex = -1,
    this.answer = '',
    this.explanation = '',
    this.advanced = false,
  }) : options = options ?? <String>[];

  int number = 0;
  final String section;
  final String kind;
  String stem;

  /// 문항 지문. 영어 객관식은 앱이 원문 사본으로 다시 짓는다(밑줄 ①~⑤ · 빈칸 · ( ① ) · (A)(B)(C)).
  String passage;

  /// 객관식 유형(title · gist · match · mismatch · grammar · vocab · blank · insert · order · summary · other). 모르면 빈 값.
  String type = '';

  /// 지문 위 상자(문장 삽입의 주어진 문장 · 순서 배열의 주어진 글).
  String given = '';

  /// 지문 아래 상자(요약문 (A)(B)).
  String after = '';
  List<String> options;

  /// 객관식 정답 0~4. 그 밖은 -1.
  int answerIndex;
  String answer;
  String explanation;
  final bool advanced;

  bool get isMc => kind == 'mc';

  static const markers = ['①', '②', '③', '④', '⑤'];

  String get answerLabel {
    if (isMc && answerIndex >= 0 && answerIndex < markers.length) {
      return markers[answerIndex];
    }
    return answer;
  }
}

class QaLexicon {
  QaLexicon({
    required this.word,
    this.synonyms = '',
    this.antonyms = '',
    this.paraphrase = '',
  });

  final String word;
  final String synonyms;
  final String antonyms;
  final String paraphrase;
}

class QaTrap {
  QaTrap({required this.point, this.trap = '', this.tip = ''});

  final String point;
  final String trap;
  final String tip;
}

class QaWorkbookItem {
  QaWorkbookItem({
    required this.prompt,
    this.sub = '',
    List<String>? chunks,
    this.answer = '',
    this.explanation = '',
  }) : chunks = chunks ?? <String>[];

  int number = 0;
  final String prompt;

  /// 보조 문구(한글 뜻·조건 등).
  final String sub;
  List<String> chunks;
  final String answer;
  final String explanation;
}

class QaWorkbookStep {
  QaWorkbookStep({
    required this.step,
    required this.title,
    required this.instruction,
    List<QaWorkbookItem>? items,
  }) : items = items ?? <QaWorkbookItem>[];

  final int step;
  final String title;
  final String instruction;
  final List<QaWorkbookItem> items;
}

/// 한 번 생성한 결과 묶음.
class QuickAiResult {
  QuickAiResult({
    required this.type,
    required this.level,
    required this.title,
    required this.sentences,
    this.subject = QuickAiSubject.english,
  });

  /// 영어 / 비문학. 문서 문구와 마무리 안내 경로가 달라진다.
  final QuickAiSubject subject;
  QuickAiLabels get labels => QuickAiLabels.of(subject);

  final QuickAiOutputType type;
  final QuickAiLevel level;
  final String title;
  final List<QaSentence> sentences;

  String topic = '';
  String gist = '';
  String suggestedTitle = '';
  final List<MapEntry<String, String>> flow = [];
  final List<QaVocab> vocab = [];
  final List<String> grammarPoints = [];

  /// 기본 문제(문제세트).
  final List<QaQuestion> questions = [];

  /// 상 난이도 심화.
  final List<QaLexicon> lexicon = [];
  final List<QaTrap> traps = [];
  final List<QaQuestion> advancedQuestions = [];

  /// 학원형 워크북 STEP 1~7 (STEP 1·2는 [sentences]·[vocab]에서 만든다).
  final List<QaWorkbookStep> workbookSteps = [];

  /// 자동 검수 중 고친 내용(개발·미리보기용).
  final List<String> notes = [];

  bool get hasAdvanced =>
      level == QuickAiLevel.high && type == QuickAiOutputType.problemSet;

  List<QaQuestion> get allQuestions => [...questions, ...advancedQuestions];
}
