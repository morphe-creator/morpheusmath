import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';

/// 함수9(H-FN-30) 함수 일반 종합. 유형마다 10문항, 통과는 10개 중 9개.
/// 해금은 H-FN-23과 같은 기준이다: 전체 풀이 20문항 이상에서 A·S 등급.
abstract final class ReviewFunctionPractice {
  static const levelId = 'H-FN-30';
  static const perTypeCount = 10;
  static const passCorrect = 9;

  /// 숫자 연습은 없다.
  static const drillSourceIds = <String>[];

  static const types = <FunctionDefinitionType>[
    FunctionDefinitionType(id: 'rev_judge_view', labelKo: '개념 판정과 〈보기〉 종합', itemCount: 10),
    FunctionDefinitionType(id: 'rev_comp_inv', labelKo: '합성과 역함수 종합', itemCount: 10),
    FunctionDefinitionType(id: 'rev_cond_count', labelKo: '조건에서 함수 결정과 개수', itemCount: 10),
    FunctionDefinitionType(id: 'rev_inv_of_comp', labelKo: '합성의 역함수 성질 적용', itemCount: 10),
    FunctionDefinitionType(id: 'rev_unknown', labelKo: '조건으로 함숫값 구하기', itemCount: 10),
    FunctionDefinitionType(id: 'rev_meet_yx', labelKo: '함수와 직선 y=x의 교점', itemCount: 10),
  ];

  static int get totalCount =>
      types.fold<int>(0, (sum, type) => sum + type.itemCount);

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

  static bool roundPassed(int correct, int total) =>
      FunctionDefinitionPractice.roundPassed(correct, total);

  static bool allPassed(Map<String, FunctionTypeScore> scores) =>
      types.every((type) => scores[type.id]?.passed == true);
}