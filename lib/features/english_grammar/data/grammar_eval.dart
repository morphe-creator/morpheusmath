import 'dart:math';

import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 총괄평가 한 영역. 총괄평가2도 같은 뼈대를 쓴다.
class GrammarEvalArea {
  const GrammarEvalArea({
    required this.id,
    required this.titleKo,
    required this.reviewHint,
  });

  final String id;
  final String titleKo;
  final String reviewHint;
}

class GrammarEvalSpec {
  const GrammarEvalSpec({
    required this.levelId,
    required this.areas,
    this.sessionCount = 10,
  });

  final String levelId;
  final List<GrammarEvalArea> areas;
  final int sessionCount;
}

class GrammarAreaScore {
  const GrammarAreaScore({
    required this.area,
    required this.correct,
    required this.total,
  });

  final GrammarEvalArea area;
  final int correct;
  final int total;

  bool get attempted => total > 0;
  bool get allCorrect => total > 0 && correct == total;
  bool get hasWrong => total > 0 && correct < total;
}

class GrammarItemResult {
  const GrammarItemResult({required this.areaId, required this.correct});

  final String areaId;
  final bool correct;
}

const grammarEvalDiagnosisTitle = '영역 진단';

const eval1Areas = <GrammarEvalArea>[
  GrammarEvalArea(
    id: 'core',
    titleKo: '문장 뼈대',
    reviewHint: '주어의 중심어·핵심 동사·수식어구를 가른다.',
  ),
  GrammarEvalArea(
    id: 'oc',
    titleKo: '목적어·보어',
    reviewHint: '행동의 대상인지, S = C / O = C인지 확인한다.',
  ),
  GrammarEvalArea(
    id: 'pattern',
    titleKo: '1~5형식',
    reviewHint: '동사 이름보다 실제로 채워진 자리를 본다.',
  ),
  GrammarEvalArea(
    id: 'tense',
    titleKo: '시제·조동사·태',
    reviewHint: '시제·태도·수동 정보가 어디에 표시되는지 확인한다.',
  ),
  GrammarEvalArea(
    id: 'error',
    titleKo: '오류 수정',
    reviewHint: '형태의 이유를 구조로 설명한다.',
  ),
  GrammarEvalArea(
    id: 'apply',
    titleKo: '구조 적용',
    reviewHint: '분석한 구조를 직접 문장으로 세운다.',
  ),
];

const eval1Spec = GrammarEvalSpec(levelId: 'E-GR-D-50-P', areas: eval1Areas);

const eval1TheorySpec = GrammarEvalSpec(
  levelId: 'E-GR-D-50-T',
  areas: eval1Areas,
);

const eval2Areas = <GrammarEvalArea>[
  GrammarEvalArea(
    id: 'role',
    titleKo: '형태와 역할',
    reviewHint: '형태보다 자리: 동명사 / 분사 / 목적격보어를 가른다.',
  ),
  GrammarEvalArea(
    id: 'chunk',
    titleKo: '준동사 관계',
    reviewHint: '바깥 자리와 안쪽 동사·목적어·부사 관계를 읽는다.',
  ),
  GrammarEvalArea(
    id: 'ocdir',
    titleKo: 'O-C 관계',
    reviewHint: 'O가 행동하는가 / 진행 중인가 / 행동을 받는가 / 상태인가.',
  ),
  GrammarEvalArea(
    id: 'sense',
    titleKo: '사역·지각·감각',
    reviewHint: '앞동사의 의미와 2형식·5형식 관계를 본다.',
  ),
  GrammarEvalArea(
    id: 'passive',
    titleKo: '수동 관계',
    reviewHint: 'O+p.p.와 문장 전체 be+p.p.를 가리고, 수동의 to V를 본다.',
  ),
  GrammarEvalArea(
    id: 'apply',
    titleKo: '종합 적용',
    reviewHint: '복합 문장을 바깥·안쪽으로 나누고 필요한 형태를 고른다.',
  ),
];

const eval2Spec = GrammarEvalSpec(levelId: 'E-GR-D-51-P', areas: eval2Areas);

const eval2TheorySpec = GrammarEvalSpec(
  levelId: 'E-GR-D-51-T',
  areas: eval2Areas,
);

GrammarEvalSpec? grammarEvalSpecFor(String levelId) {
  return switch (levelId) {
    'E-GR-D-50-T' => eval1TheorySpec,
    'E-GR-D-50-P' => eval1Spec,
    'E-GR-D-51-T' => eval2TheorySpec,
    'E-GR-D-51-P' => eval2Spec,
    _ => null,
  };
}

bool grammarLevelHasAreaEval(String levelId) =>
    grammarEvalSpecFor(levelId) != null;

List<GrammarAreaScore> scoreGrammarAreas({
  required List<GrammarEvalArea> areas,
  required List<GrammarItemResult> results,
}) {
  return [
    for (final area in areas)
      GrammarAreaScore(
        area: area,
        correct: results.where((r) => r.areaId == area.id && r.correct).length,
        total: results.where((r) => r.areaId == area.id).length,
      ),
  ];
}

/// 영역마다 골고루 뽑은 뒤 순서를 섞는다. 파일 번호 순서로 나오지 않는다.
List<GrammarPracticeItem> sampleEvalPractice({
  required List<GrammarPracticeItem> bank,
  required List<GrammarEvalArea> areas,
  required int n,
  required Random rng,
}) {
  final byArea = <String, List<GrammarPracticeItem>>{
    for (final area in areas)
      area.id: bank.where((item) => item.areaId == area.id).toList()
        ..shuffle(rng),
  };
  final picked = <GrammarPracticeItem>[];
  var guard = 0;
  while (picked.length < n && guard < 80) {
    var added = false;
    for (final area in areas) {
      if (picked.length >= n) break;
      final pool = byArea[area.id]!;
      if (pool.isEmpty) continue;
      picked.add(pool.removeLast());
      added = true;
    }
    if (!added) break;
    guard++;
  }
  if (picked.length < n) {
    final rest =
        bank.where((item) => picked.every((p) => p.id != item.id)).toList()
          ..shuffle(rng);
    for (final item in rest) {
      if (picked.length >= n) break;
      picked.add(item);
    }
  }
  picked.shuffle(rng);
  return balanceGrammarPracticeItemsForDisplay(picked);
}
