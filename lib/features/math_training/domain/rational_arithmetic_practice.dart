class RationalArithmeticType {
  const RationalArithmeticType({required this.id, required this.labelKo});

  final String id;
  final String labelKo;
}

class RationalArithmeticPractice {
  static const types = <RationalArithmeticType>[
    RationalArithmeticType(id: 'mulCancel', labelKo: '곱셈·약분 가능'),
    RationalArithmeticType(id: 'mulNoCancel', labelKo: '곱셈·약분 불가'),
    RationalArithmeticType(id: 'divLinear', labelKo: '일차식의 나눗셈'),
    RationalArithmeticType(id: 'divFraction', labelKo: '분수식의 나눗셈'),
    RationalArithmeticType(id: 'fractionCancel', labelKo: '번분수·약분 가능'),
    RationalArithmeticType(id: 'fractionNoCancel', labelKo: '번분수·약분 불가'),
  ];

  static const perTypeCount = 4;

  static List<String> parseTypeIds(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    final allowed = types.map((type) => type.id).toSet();
    return raw
        .split(',')
        .map((id) => id.trim())
        .where(allowed.contains)
        .toSet()
        .toList();
  }

  static int caseIndex(String id) => types.indexWhere((type) => type.id == id);
}

/// 유리식3(덧셈·뺄셈, H-FN-47) 전용 유형. 곱셈·나눗셈 유형과 섞지 않는다.
/// 순서가 생성기 case 번호다.
class RationalAdditionPractice {
  static const types = <RationalArithmeticType>[
    RationalArithmeticType(id: 'addLinear', labelKo: '일차식 분모의 덧셈'),
    RationalArithmeticType(id: 'subLinear', labelKo: '일차식 분모의 뺄셈'),
    RationalArithmeticType(id: 'addCancel', labelKo: '덧셈·약분 가능'),
    RationalArithmeticType(id: 'addNoCancel', labelKo: '덧셈·약분 불가'),
    RationalArithmeticType(id: 'excluded', labelKo: '제외해야 하는 x'),
    RationalArithmeticType(id: 'numerator', labelKo: '통분한 분자'),
  ];

  static const perTypeCount = 4;

  static List<String> parseTypeIds(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    final allowed = types.map((type) => type.id).toSet();
    return raw
        .split(',')
        .map((id) => id.trim())
        .where(allowed.contains)
        .toSet()
        .toList();
  }

  static int caseIndex(String id) => types.indexWhere((type) => type.id == id);
}
