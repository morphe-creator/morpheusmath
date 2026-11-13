import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';

/// 함수3(H-FN-25) 일대일대응. 유형마다 고정 10문항, 통과는 10개 중 9개.
abstract final class CorrespondencePractice {
  static const levelId = 'H-FN-25';
  static const perTypeCount = 10;
  static const passCorrect = 9;

  /// 여섯 유형 모두 숫자만 바꾼다. 통과 기록에는 들어가지 않는다.
  static const drillSourceIds = [
    'meaning',
    'arrow',
    'range',
    'expr',
    'codomain',
    'count',
  ];

  static const types = <FunctionDefinitionType>[
    FunctionDefinitionType(id: 'meaning', labelKo: '일대일대응의 뜻', itemCount: 10),
    FunctionDefinitionType(id: 'arrow', labelKo: '표·화살표', itemCount: 10),
    FunctionDefinitionType(id: 'range', labelKo: '치역과 공역', itemCount: 10),
    FunctionDefinitionType(id: 'expr', labelKo: '식', itemCount: 10),
    FunctionDefinitionType(
      id: 'codomain',
      labelKo: '공역을 바꾼 경우',
      itemCount: 10,
    ),
    FunctionDefinitionType(id: 'count', labelKo: '원소 개수', itemCount: 10),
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
