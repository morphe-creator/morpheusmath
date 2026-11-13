import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';

/// 함수8(H-FN-29) 역함수. 유형마다 10문항, 통과는 10개 중 9개.
/// 해금은 H-FN-23과 같은 기준이다: 전체 풀이 20문항 이상에서 A·S 등급.
abstract final class InverseFunctionPractice {
  static const levelId = 'H-FN-29';
  static const perTypeCount = 10;
  static const passCorrect = 9;

  /// 숫자 연습은 없다.
  static const drillSourceIds = <String>[];

  static const types = <FunctionDefinitionType>[
    FunctionDefinitionType(id: 'inv_value_expr', labelKo: '역함수의 값과 식', itemCount: 10),
    FunctionDefinitionType(id: 'inv_compose', labelKo: '합성과 역함수', itemCount: 10),
    FunctionDefinitionType(id: 'inv_graph_yx', labelKo: '그래프와 직선 y=x', itemCount: 10),
    FunctionDefinitionType(id: 'inv_restrict_domain', labelKo: '역함수가 존재하도록 정의역 정하기', itemCount: 10),
    FunctionDefinitionType(id: 'inv_of_compose', labelKo: '합성함수의 역함수', itemCount: 10),
    FunctionDefinitionType(id: 'inv_swap', labelKo: '함숫값과 역함숫값의 관계', itemCount: 10),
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