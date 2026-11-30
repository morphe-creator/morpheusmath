import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/practice_unlock_policy.dart';

/// 함수1(H-FN-23) 유형 연습. 한 회차 통과는 10문항 중 9개.
/// 문항은 고정풀+파라미터 생성으로 회차마다 달라질 수 있다.
class FunctionDefinitionType {
  const FunctionDefinitionType({
    required this.id,
    required this.labelKo,
    this.itemCount = 10,
  });

  final String id;
  final String labelKo;

  /// 유형 풀 크기 참고값. TypeSheet에는 표시하지 않는다.
  final int itemCount;
}

class FunctionTypeScore {
  const FunctionTypeScore({
    required this.correct,
    required this.total,
    required this.passed,
  });

  final int correct;
  final int total;
  final bool passed;

  FunctionTypeScore mergeRound(int correct, int total) {
    return FunctionTypeScore(
      correct: correct,
      total: total,
      passed: passed || FunctionDefinitionPractice.roundPassed(correct, total),
    );
  }

  Map<String, dynamic> toJson() => {
    'correct': correct,
    'total': total,
    'passed': passed,
  };

  static FunctionTypeScore? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final correct = (raw['correct'] as num?)?.toInt();
    final total = (raw['total'] as num?)?.toInt();
    if (correct == null || total == null) return null;
    return FunctionTypeScore(
      correct: correct,
      total: total,
      passed: raw['passed'] == true,
    );
  }
}

abstract final class FunctionDefinitionPractice {
  static const levelId = 'H-FN-23';
  static const perTypeCount = 10;
  static const passCorrect = 9;

  /// 한 회차 기본 문항 수. 유형별 통과 판정(10문항 중 9)과 별개이며,
  /// 실제 회차 길이는 [round]의 count 파라미터로 받는다.
  static const sessionCount = 20;
  static const sessionMin = 10;
  static const sessionMax = 40;
  static const sessionStep = 5;
  static const sessionCounts = <int>[10, 15, 20, 25, 30, 35, 40];

  /// 숫자만 바꾸는 연습이 있는 유형. 통과 10문항과는 따로 집계한다.
  static const drillSourceIds = ['value', 'rational', 'piece'];

  static const types = <FunctionDefinitionType>[
    FunctionDefinitionType(id: 'def', labelKo: '함수의 정의'),
    FunctionDefinitionType(id: 'names', labelKo: '정의역·공역·치역'),
    FunctionDefinitionType(id: 'graph', labelKo: '함수가 아닌 그래프'),
    FunctionDefinitionType(id: 'yesGraph', labelKo: '함수인 그래프'),
    FunctionDefinitionType(id: 'expr', labelKo: '함수가 아닌 식'),
    FunctionDefinitionType(
      id: 'rational',
      labelKo: '정의역 조건과 치역 읽기',
    ),
    FunctionDefinitionType(id: 'piece', labelKo: '구간식과 함수'),
    FunctionDefinitionType(id: 'value', labelKo: '함숫값과 순서쌍'),
    FunctionDefinitionType(id: 'model', labelKo: '함수모형'),
    FunctionDefinitionType(
      id: 'map_table_fn',
      labelKo: '대응표로 함수 여부 판정',
    ),
    FunctionDefinitionType(
      id: 'codomain_range_myth',
      labelKo: '공역과 치역 구분',
    ),
  ];

  /// 기본 한 회차 문항 수.
  static int get totalCount => sessionCount;

  /// typeId가 비었거나 11유형을 모두 고른 경우(전체 모드).
  static bool isFullSelection(List<String> ids) {
    if (ids.isEmpty) return true;
    final all = {for (final type in types) type.id};
    return ids.toSet().containsAll(all) && ids.length == all.length;
  }


  /// H-FN-23 해금: 전체 모드(typeId가 비어 있음)에서 20문항 이상, A/S일 때만.
  /// 유형 선택·19문항 이하 점수는 해금에 쓰지 않는다.
  static bool recordsLevelUnlock({
    required String? typeId,
    required int questionCount,
    required MathGrade grade,
    bool perfectAccuracy = false,
  }) => PracticeUnlockPolicy.recordsLevelUnlock(
    typeId: typeId,
    questionCount: questionCount,
    grade: grade,
    perfectAccuracy: perfectAccuracy,
    minCount: sessionCount,
  );

  static bool countsForGate(String? typeId) =>
      typeId != null && types.any((type) => type.id == typeId);

  static List<String> parseTypeIds(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    final known = {for (final type in types) type.id};
    final out = <String>[];
    for (final part in raw.split(',')) {
      final id = part.trim();
      if (known.contains(id) && !out.contains(id)) out.add(id);
    }
    return out;
  }

  /// 한 회가 그 유형 10문항이고 9개 이상일 때만 통과.
  static bool roundPassed(int correct, int total) =>
      total == perTypeCount && correct >= passCorrect;

  static bool allPassed(Map<String, FunctionTypeScore> scores) =>
      types.every((type) => scores[type.id]?.passed == true);

  /// 개념문제는 정답을 고르기 전에는 다음 설명으로 넘기지 않는다.
  static bool conceptPageBlocks(String? badge, int? picked, int correctIndex) {
    if (badge == null || !badge.startsWith('개념문제')) return false;
    return picked != correctIndex;
  }
}
