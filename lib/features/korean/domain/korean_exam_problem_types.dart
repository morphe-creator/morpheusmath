import 'package:flutter/material.dart';
import 'package:morpheusmath/features/korean/domain/korean_models.dart';

/// 국어 모의고사·내신 독해에서 자주 출제되는 문제 유형 정의.
enum KoreanProblemSource {
  analysis,
  ai,
  rule,
  session,
}

class KoreanExamProblemType {
  const KoreanExamProblemType({
    required this.id,
    required this.labelKo,
    required this.examStem,
    required this.icon,
    required this.source,
    required this.kinds,
    this.subtitle,
  });

  final String id;
  final String labelKo;
  /// 수능·내신에서 흔히 쓰이는 발문 예시
  final String examStem;
  final IconData icon;
  final KoreanProblemSource source;
  final Set<KoreanPassageKind> kinds;
  final String? subtitle;

  String get bankKey => id;

  bool appliesTo(KoreanPassageKind kind) => kinds.contains(kind);
}

abstract final class KoreanExamProblemCatalog {
  KoreanExamProblemCatalog._();

  static const analysis = KoreanExamProblemType(
    id: 'analysis',
    labelKo: '지문 분석',
    examStem: '지문·문장(시행) 해설',
    icon: Icons.analytics_outlined,
    source: KoreanProblemSource.analysis,
    kinds: {
      KoreanPassageKind.nonfiction,
      KoreanPassageKind.fiction,
      KoreanPassageKind.poetry,
    },
  );

  static const theme = KoreanExamProblemType(
    id: 'theme',
    labelKo: '주제·제목',
    examStem: '글의 주제로 가장 적절한 것은?',
    icon: Icons.title,
    source: KoreanProblemSource.ai,
    kinds: {
      KoreanPassageKind.nonfiction,
      KoreanPassageKind.fiction,
      KoreanPassageKind.poetry,
    },
  );

  static const contentMatch = KoreanExamProblemType(
    id: 'content_match',
    labelKo: '내용 일치·불일치',
    examStem: '윗글의 내용과 일치하거나 일치하지 않는 것은?',
    icon: Icons.fact_check_outlined,
    source: KoreanProblemSource.ai,
    kinds: {
      KoreanPassageKind.nonfiction,
      KoreanPassageKind.fiction,
      KoreanPassageKind.poetry,
    },
  );

  static const contentMismatch = KoreanExamProblemType(
    id: 'content_mismatch',
    labelKo: '내용 불일치',
    examStem: '윗글의 내용과 일치하지 않는 것은?',
    icon: Icons.highlight_off_outlined,
    source: KoreanProblemSource.ai,
    kinds: {
      KoreanPassageKind.nonfiction,
      KoreanPassageKind.fiction,
      KoreanPassageKind.poetry,
    },
  );

  static const blank = KoreanExamProblemType(
    id: 'blank',
    labelKo: '빈칸 추론',
    examStem: '다음 빈칸에 들어갈 말로 가장 적절한 것은?',
    icon: Icons.space_bar,
    source: KoreanProblemSource.ai,
    kinds: {
      KoreanPassageKind.nonfiction,
      KoreanPassageKind.fiction,
      KoreanPassageKind.poetry,
    },
  );

  static const viewpoint = KoreanExamProblemType(
    id: 'viewpoint',
    labelKo: '보기 적용',
    examStem: '〈보기〉를 바탕으로 윗글을 이해한 내용으로 적절하지 않은 것은?',
    icon: Icons.menu_book_outlined,
    source: KoreanProblemSource.ai,
    kinds: {
      KoreanPassageKind.nonfiction,
      KoreanPassageKind.fiction,
      KoreanPassageKind.poetry,
    },
  );

  static const gist = KoreanExamProblemType(
    id: 'gist',
    labelKo: '요지·주장',
    examStem: '필자가 말하고자 하는 바로 가장 적절한 것은?',
    icon: Icons.record_voice_over_outlined,
    source: KoreanProblemSource.ai,
    kinds: {KoreanPassageKind.nonfiction},
  );

  static const vocabulary = KoreanExamProblemType(
    id: 'vocabulary',
    labelKo: '어휘·표현',
    examStem: '밑줄 친 부분의 의미로 가장 적절한 것은?',
    icon: Icons.format_underlined,
    source: KoreanProblemSource.ai,
    kinds: {KoreanPassageKind.nonfiction},
  );

  static const structure = KoreanExamProblemType(
    id: 'structure',
    labelKo: '구조·전개',
    examStem: '글의 전개 방식으로 가장 적절한 것은?',
    icon: Icons.account_tree_outlined,
    source: KoreanProblemSource.ai,
    kinds: {KoreanPassageKind.nonfiction},
  );

  static const character = KoreanExamProblemType(
    id: 'character',
    labelKo: '인물·심리',
    examStem: '인물의 심리·태도로 가장 적절한 것은?',
    icon: Icons.person_outline,
    source: KoreanProblemSource.ai,
    kinds: {KoreanPassageKind.fiction},
  );

  static const expressionFiction = KoreanExamProblemType(
    id: 'expression_fiction',
    labelKo: '표현상 특징',
    examStem: '표현상의 특징으로 가장 적절한 것은?',
    icon: Icons.auto_awesome_outlined,
    source: KoreanProblemSource.ai,
    kinds: {KoreanPassageKind.fiction},
  );

  static const narration = KoreanExamProblemType(
    id: 'narration',
    labelKo: '서술상 특징',
    examStem: '서술상의 특징으로 가장 적절한 것은?',
    icon: Icons.visibility_outlined,
    source: KoreanProblemSource.ai,
    kinds: {KoreanPassageKind.fiction},
  );

  static const reorder = KoreanExamProblemType(
    id: 'reorder',
    labelKo: '순서 배열',
    examStem: '주어진 문장을 바르게 배열한 것은?',
    icon: Icons.swap_vert,
    source: KoreanProblemSource.rule,
    kinds: {
      KoreanPassageKind.nonfiction,
      KoreanPassageKind.fiction,
    },
  );

  static const insertion = KoreanExamProblemType(
    id: 'insertion',
    labelKo: '문장 삽입',
    examStem: '주어진 문장이 들어가기에 가장 적절한 곳은?',
    icon: Icons.call_merge,
    source: KoreanProblemSource.rule,
    kinds: {
      KoreanPassageKind.nonfiction,
      KoreanPassageKind.fiction,
    },
  );

  static const speaker = KoreanExamProblemType(
    id: 'speaker',
    labelKo: '화자·정서',
    examStem: '화자의 정서·태도로 가장 적절한 것은?',
    icon: Icons.favorite_border,
    source: KoreanProblemSource.ai,
    kinds: {KoreanPassageKind.poetry},
  );

  static const expressionPoetry = KoreanExamProblemType(
    id: 'expression_poetry',
    labelKo: '표현상 특징',
    examStem: '이 시의 표현상 특징으로 가장 적절한 것은?',
    icon: Icons.auto_awesome_outlined,
    source: KoreanProblemSource.ai,
    kinds: {KoreanPassageKind.poetry},
  );

  static const lineMeaning = KoreanExamProblemType(
    id: 'line_meaning',
    labelKo: '시어·구절',
    examStem: '밑줄 친 시어(구절)의 의미로 가장 적절한 것은?',
    icon: Icons.format_quote_outlined,
    source: KoreanProblemSource.ai,
    kinds: {KoreanPassageKind.poetry},
  );

  static const lineRelation = KoreanExamProblemType(
    id: 'line_relation',
    labelKo: '연·행 관계',
    examStem: '시의 전개나 연(행) 간 관계로 가장 적절한 것은?',
    icon: Icons.linear_scale,
    source: KoreanProblemSource.ai,
    kinds: {KoreanPassageKind.poetry},
  );


  static const inference = KoreanExamProblemType(
    id: 'inference',
    labelKo: '추론(전제·함축)',
    examStem: '윗글에서 추론할 수 있는 내용으로 가장 적절한 것은?',
    icon: Icons.psychology_outlined,
    source: KoreanProblemSource.ai,
    kinds: {KoreanPassageKind.nonfiction},
    subtitle: '전제·함축·이끌어 낼 수 있는 내용',
  );

  static const contextVocab = KoreanExamProblemType(
    id: 'context_vocab',
    labelKo: '문맥상 어휘 의미',
    examStem: '밑줄 친 말이 문맥상 의미하는 바로 가장 적절한 것은?',
    icon: Icons.format_color_text,
    source: KoreanProblemSource.ai,
    kinds: {KoreanPassageKind.nonfiction},
    subtitle: '지문에 밑줄 친 말의 문맥상 의미',
  );

  static const viewpointCompare = KoreanExamProblemType(
    id: 'viewpoint_compare',
    labelKo: '관점 비교',
    examStem: '두 견해를 비교한 내용으로 가장 적절한 것은?',
    icon: Icons.compare_arrows,
    source: KoreanProblemSource.ai,
    kinds: {KoreanPassageKind.nonfiction},
    subtitle: '지문에 나타난 견해 2개 이상을 비교',
  );

  static const critique = KoreanExamProblemType(
    id: 'critique',
    labelKo: '비판·반론',
    examStem: '필자의 주장에 대한 비판으로 가장 적절한 것은?',
    icon: Icons.gavel_outlined,
    source: KoreanProblemSource.ai,
    kinds: {KoreanPassageKind.nonfiction},
    subtitle: '주장이 분명한 논증 글에서만 출제',
  );

  static const causeProcess = KoreanExamProblemType(
    id: 'cause_process',
    labelKo: '인과·과정',
    examStem: '일의 원인이나 과정으로 가장 적절한 것은?',
    icon: Icons.alt_route,
    source: KoreanProblemSource.ai,
    kinds: {KoreanPassageKind.nonfiction},
    subtitle: '원인·결과·단계·조건의 관계',
  );

  static const composite = KoreanExamProblemType(
    id: 'composite',
    labelKo: '종합 유형',
    examStem: '모의고사·내신형 혼합 풀이',
    icon: Icons.grid_view,
    source: KoreanProblemSource.session,
    kinds: {
      KoreanPassageKind.nonfiction,
      KoreanPassageKind.fiction,
      KoreanPassageKind.poetry,
    },
  );

  static const _all = [
    analysis,
    theme,
    contentMatch,
    blank,
    viewpoint,
    structure,
    inference,
    contextVocab,
    viewpointCompare,
    critique,
    causeProcess,
    gist,
    vocabulary,
    character,
    expressionFiction,
    narration,
    reorder,
    insertion,
    speaker,
    expressionPoetry,
    lineMeaning,
    lineRelation,
    composite,
  ];

  static List<KoreanExamProblemType> forPassage(KoreanPassageKind kind) =>
      _all.where((t) => t.appliesTo(kind)).toList();

  static List<KoreanExamProblemType> aiTypesFor(KoreanPassageKind kind) =>
      forPassage(kind).where((t) => t.source == KoreanProblemSource.ai).toList();

  static KoreanExamProblemType? byId(String id) {
    for (final t in _all) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// 비문학 수능에서 우선 만들어야 하는 유형.
  static const recommendedNonfictionTypeIds = {
    'content_match',
    'inference',
    'viewpoint',
    'context_vocab',
  };

  static bool isRecommendedNonfiction(KoreanExamProblemType type) =>
      recommendedNonfictionTypeIds.contains(type.id);

  /// 분석 구조를 보고 추가로 만드는 유형.
  static const analysisLinkedNonfictionTypeIds = {
    'inference',
    'context_vocab',
    'viewpoint_compare',
    'critique',
    'cause_process',
  };

  static bool isAnalysisLinkedNonfiction(KoreanExamProblemType type) =>
      analysisLinkedNonfictionTypeIds.contains(type.id);
}
