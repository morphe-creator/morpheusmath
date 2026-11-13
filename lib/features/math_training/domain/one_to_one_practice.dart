import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';

/// 함수2(H-FN-24) 일대일함수. 유형마다 한 회 10문항(고정+생성 문항 혼합), 통과는 10개 중 9개.
/// 해금은 H-FN-23과 같은 기준이다: 전체 풀이 20문항 이상에서 A·S 등급.
abstract final class OneToOnePractice {
  static const levelId = 'H-FN-24';
  static const perTypeCount = 10;
  static const passCorrect = 9;

  /// 기존 여섯 유형은 숫자 연습을 제공한다. 통과 기록에는 들어가지 않는다.
  static const drillSourceIds = [
    'meaning',
    'arrow',
    'hline',
    'expr',
    'domain',
    'mono',
  ];

  static const types = <FunctionDefinitionType>[
    FunctionDefinitionType(id: 'meaning', labelKo: '일대일의 뜻', itemCount: 10),
    FunctionDefinitionType(id: 'arrow', labelKo: '표·화살표', itemCount: 10),
    FunctionDefinitionType(id: 'hline', labelKo: '가로선', itemCount: 10),
    FunctionDefinitionType(id: 'expr', labelKo: '식', itemCount: 10),
    FunctionDefinitionType(id: 'domain', labelKo: '정의역을 자른 경우', itemCount: 10),
    FunctionDefinitionType(id: 'mono', labelKo: '증가·감소', itemCount: 10),
    FunctionDefinitionType(
      id: 'oto_mono',
      labelKo: '증가·감소와 일대일',
      itemCount: 10,
    ),
    FunctionDefinitionType(
      id: 'oto_slope',
      labelKo: '일차함수의 기울기 조건',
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
