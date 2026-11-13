import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';

/// 함수7(H-FN-28) 합성함수. 유형마다 10문항, 통과는 10개 중 9개.
/// 해금은 H-FN-23과 같은 기준이다: 전체 풀이 20문항 이상에서 A·S 등급.
abstract final class CompositeFunctionPractice {
  static const levelId = 'H-FN-28';
  static const perTypeCount = 10;
  static const passCorrect = 9;

  /// 숫자 연습은 없다.
  static const drillSourceIds = <String>[];

  static const types = <FunctionDefinitionType>[
    FunctionDefinitionType(id: 'comp_value', labelKo: '합성한 함숫값 구하기', itemCount: 10),
    FunctionDefinitionType(id: 'comp_expr', labelKo: '합성함수의 식 구하기', itemCount: 10),
    FunctionDefinitionType(id: 'comp_domain_count', labelKo: '정의역 조건과 개수', itemCount: 10),
    FunctionDefinitionType(id: 'comp_order_compare', labelKo: '합성 순서 비교', itemCount: 10),
    FunctionDefinitionType(id: 'comp_commute_const', labelKo: 'f∘g=g∘f가 되는 상수', itemCount: 10),
    FunctionDefinitionType(id: 'comp_table', labelKo: '대응표로 합성값 추적', itemCount: 10),
    FunctionDefinitionType(id: 'comp_repeat_basic', labelKo: '간단한 반복 합성', itemCount: 10),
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