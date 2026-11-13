import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';

/// 함수6(H-FN-27) 항등함수. 유형마다 10문항, 통과는 10개 중 9개.
/// 해금은 H-FN-23과 같은 기준이다: 전체 풀이 20문항 이상에서 A·S 등급.
abstract final class IdentityFunctionPractice {
  static const levelId = 'H-FN-27';
  static const perTypeCount = 10;
  static const passCorrect = 9;

  /// 숫자 연습은 없다.
  static const drillSourceIds = <String>[];

  static const types = <FunctionDefinitionType>[
    FunctionDefinitionType(
      id: 'id_judge_coeff',
      labelKo: '항등함수 판정과 계수 결정',
      itemCount: 10,
    ),
    FunctionDefinitionType(
      id: 'id_count',
      labelKo: '항등함수와 함수의 개수',
      itemCount: 10,
    ),
    FunctionDefinitionType(id: 'id_compose', labelKo: '항등함수와 합성', itemCount: 10),
    FunctionDefinitionType(
      id: 'id_compose_property',
      labelKo: '항등함수와 합성 성질',
      itemCount: 10,
    ),
    FunctionDefinitionType(
      id: 'id_ff_identity',
      labelKo: '두 번 합성하면 항등인 함수',
      itemCount: 10,
    ),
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