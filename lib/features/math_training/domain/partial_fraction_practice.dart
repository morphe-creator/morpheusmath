class PartialFractionType {
  const PartialFractionType({
    required this.id,
    required this.labelKo,
    required this.caseIndex,
  });

  final String id;
  final String labelKo;
  final int caseIndex;
}

class PartialFractionPractice {
  static const types = <PartialFractionType>[
    PartialFractionType(
      id: 'transform',
      labelKo: '부분분수식의 올바른 변형',
      caseIndex: 0,
    ),
    PartialFractionType(
      id: 'formula',
      labelKo: '1/(AB) 부분분수 공식',
      caseIndex: 1,
    ),
    PartialFractionType(
      id: 'telescoping',
      labelKo: '부분분수의 합과 소거',
      caseIndex: 2,
    ),
    PartialFractionType(
      id: 'coefficients',
      labelKo: 'A, B 계수 구하기',
      caseIndex: 3,
    ),
    PartialFractionType(
      id: 'domain',
      labelKo: '정의역에서 제외할 값',
      caseIndex: 4,
    ),
    PartialFractionType(
      id: 'sum',
      labelKo: '부분분수 합 계산',
      caseIndex: 5,
    ),
  ];

  static const perTypeCount = 6;

  static List<String> parseTypeIds(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    final allowed = types.map((type) => type.id).toSet();
    return raw
        .split(',')
        .map((id) => id.trim())
        .where((id) => allowed.contains(id))
        .toSet()
        .toList();
  }

  static PartialFractionType typeForId(String id) => types.firstWhere(
        (type) => type.id == id,
        orElse: () => types.first,
      );
}
