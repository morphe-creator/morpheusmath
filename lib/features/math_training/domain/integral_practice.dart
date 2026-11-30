import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/practice_unlock_policy.dart';

/// 신판 적분 연습(Word 적분 26단원)의 명시적 레벨·유형 카탈로그.
/// 콘텐츠 이식이 끝난 레벨만 [handles]에 넣어 구판 흐름과 섞이지 않게 한다.
/// 유형 이름은 Word의 「개념연산문제 B 유형」 제목을 그대로 쓴다.
abstract final class IntegralPractice {
  static const perTypeCount = 10;
  static const passCorrect = 9;
  static const sessionCount = 20;
  static const sessionMin = 10;
  static const sessionMax = 40;
  static const sessionStep = 5;
  static const sessionCounts = <int>[10, 15, 20, 25, 30, 35, 40];

  static const Set<String> handles = <String>{
    'H-INT-01',
    'H-INT-02',
    'H-INT-03',
    'H-INT-04',
    'H-INT-05',
    'H-INT-06',
    'H-INT-07',
    'H-INT-08',
    'H-INT-09',
    'H-INT-10',
    'H-INT-11',
    'H-INT-12',
    'H-INT-13',
    'H-INT-14',
    'H-INT-14-1',
    'H-INT-15',
    'H-INT-15-1',
    'H-INT-16',
    'H-INT-17',
    'H-INT-17-1',
    'H-INT-18',
    'H-INT-18-1',
    'H-INT-19',
    'H-INT-19-1',
    'H-INT-20',
    'H-INT-20-1',
  };
  static const Map<String, List<FunctionDefinitionType>> _typesByLevel = {
    'H-INT-01': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'i01_find_anti', labelKo: '정의로 부정적분 찾기'),
      FunctionDefinitionType(
        id: 'i01_const_relation',
        labelKo: '적분상수 결정과 두 부정적분의 관계',
      ),
      FunctionDefinitionType(id: 'i01_coeff_def', labelKo: '정의로 문자의 값 정하기'),
    ],
    'H-INT-02': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'i02_termwise', labelKo: '다항함수를 항별로 적분하기'),
      FunctionDefinitionType(id: 'i02_frac_neg', labelKo: '계수가 분수·음수인 적분'),
      FunctionDefinitionType(id: 'i02_read_result', labelKo: '적분한 결과를 읽어서 구하기'),
    ],
    'H-INT-03': <FunctionDefinitionType>[
      FunctionDefinitionType(
        id: 'i03_property_roundtrip',
        labelKo: '성질과 미분·적분의 왕복',
      ),
      FunctionDefinitionType(
        id: 'i03_expand_simplify',
        labelKo: '곱·분수식을 정리한 뒤 적분하기',
      ),
      FunctionDefinitionType(
        id: 'i03_letter_combine',
        labelKo: '문자가 섞인 식과 부정적분 합치기',
      ),
    ],
    'H-INT-04': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'i04_value_sign', labelKo: '정적분의 값 구하기와 판별'),
      FunctionDefinitionType(id: 'i04_graph_area', labelKo: '그래프로 정적분 읽기'),
      FunctionDefinitionType(
        id: 'i04_variable_orient',
        labelKo: '적분변수, 같은 끝, 방향',
      ),
    ],
    'H-INT-05': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'i05_poly_value', labelKo: '다항함수의 정적분 계산'),
      FunctionDefinitionType(
        id: 'i05_expand_cancel',
        labelKo: '곱과 분수식을 정리한 뒤 계산',
      ),
      FunctionDefinitionType(
        id: 'i05_letter_bounds',
        labelKo: '구간에 문자가 있는 정적분',
      ),
    ],
    'H-INT-06': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'i06_diff_integral', labelKo: '정적분을 미분하기'),
      FunctionDefinitionType(
        id: 'i06_ftc_values',
        labelKo: '도함수의 정적분과 함수값',
      ),
      FunctionDefinitionType(id: 'i06_ftc_connect', labelKo: '연결 문제'),
    ],
    'H-INT-07': <FunctionDefinitionType>[
      FunctionDefinitionType(
        id: 'i07_lin_combo',
        labelKo: '같은 구간에서 합·차·실수배',
      ),
      FunctionDefinitionType(
        id: 'i07_interval_split',
        labelKo: '구간 나누기와 방향',
      ),
      FunctionDefinitionType(
        id: 'i07_combine_intervals',
        labelKo: '같은 구간 합치기와 구간 가감',
      ),
    ],
    'H-INT-08': <FunctionDefinitionType>[
      FunctionDefinitionType(
        id: 'i08_def_values',
        labelKo: '정의된 함수의 함숫값과 미분계수',
      ),
      FunctionDefinitionType(
        id: 'i08_recover_f',
        labelKo: '정적분이 주어진 식에서 f(x) 구하기',
      ),
      FunctionDefinitionType(
        id: 'i08_reversed',
        labelKo: '위끝과 아래끝이 뒤집힌 경우',
      ),
    ],
    'H-INT-09': <FunctionDefinitionType>[
      FunctionDefinitionType(
        id: 'i09_one_side',
        labelKo: '구간이 주어지고 곡선이 한쪽에만 있는 경우',
      ),
      FunctionDefinitionType(
        id: 'i09_cross_axis',
        labelKo: '곡선이 x축을 가로지르는 경우',
      ),
      FunctionDefinitionType(
        id: 'i09_enclosed',
        labelKo: '곡선과 x축으로 둘러싸인 도형 (구간을 직접 찾기)',
      ),
    ],
    'H-INT-10': <FunctionDefinitionType>[
      FunctionDefinitionType(
        id: 'i10_given_bounds',
        labelKo: '구간이 주어진 두 곡선 사이의 넓이',
      ),
      FunctionDefinitionType(
        id: 'i10_intersect',
        labelKo: '교점을 구해 둘러싸인 도형의 넓이',
      ),
      FunctionDefinitionType(
        id: 'i10_swap',
        labelKo: '구간 안에서 위아래가 바뀌는 경우',
      ),
    ],
    'H-INT-11': <FunctionDefinitionType>[
      FunctionDefinitionType(
        id: 'i11_position',
        labelKo: '속도에서 위치와 위치의 변화량 구하기',
      ),
      FunctionDefinitionType(
        id: 'i11_distance',
        labelKo: '움직인 거리 (방향이 바뀌는 경우)',
      ),
      FunctionDefinitionType(
        id: 'i11_accel',
        labelKo: '가속도, 속도, 위치를 오가기',
      ),
    ],
    'H-INT-12': <FunctionDefinitionType>[
      FunctionDefinitionType(
        id: 'i12_compute',
        labelKo: '부정적분과 정적분 계산',
      ),
      FunctionDefinitionType(
        id: 'i12_defined',
        labelKo: '정적분으로 정의된 함수',
      ),
      FunctionDefinitionType(
        id: 'i12_area_motion',
        labelKo: '넓이와 속도',
      ),
    ],
    'H-INT-13': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'i13_point', labelKo: '도함수와 한 점'),
      FunctionDefinitionType(id: 'i13_tangent', labelKo: '접선 기울기로 함수 결정'),
      FunctionDefinitionType(id: 'i13_extrema', labelKo: '극값으로 적분상수 결정'),
    ],
    'H-INT-14': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'i14_relation', labelKo: '부정적분 관계식'),
      FunctionDefinitionType(id: 'i14_sumdiff', labelKo: '합과 차의 도함수'),
      FunctionDefinitionType(id: 'i14_piece', labelKo: '구간별 도함수와 연속'),
    ],
    'H-INT-14-1': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'i14a_product', labelKo: '합과 곱의 도함수'),
      FunctionDefinitionType(
        id: 'i14a_eqn',
        labelKo: '함수방정식과 미분의 정의',
      ),
      FunctionDefinitionType(id: 'i14a_nested', labelKo: '도함수 속의 함숫값'),
    ],
    'H-INT-15': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'i15_piece', labelKo: '구간마다 식이 다른 함수'),
      FunctionDefinitionType(id: 'i15_abs', labelKo: '절댓값이 들어간 함수'),
      FunctionDefinitionType(
        id: 'i15_evenodd',
        labelKo: '짝함수·홀함수를 이용한 정적분',
      ),
      FunctionDefinitionType(id: 'i15_period', labelKo: '주기가 있는 함수'),
    ],

    'H-INT-15-1': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'i15a_absk', labelKo: '절댓값 속의 문자'),
      FunctionDefinitionType(id: 'i15a_symper', labelKo: '짝함수·홀함수와 주기, 함수방정식'),
      FunctionDefinitionType(id: 'i15a_minfn', labelKo: '최솟값 함수와 구간의 정적분'),
    ],
    'H-INT-16': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'i16_fixed', labelKo: '고정 구간 적분'),
      FunctionDefinitionType(id: 'i16_coeff', labelKo: '상수 적분과 변수의 곱'),
      FunctionDefinitionType(id: 'i16_bound', labelKo: '변수 구간의 등식'),
    ],
    'H-INT-17': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'i17_ext', labelKo: '정의된 함수의 극값'),
      FunctionDefinitionType(id: 'i17_mm', labelKo: '닫힌 구간의 최대·최소'),
      FunctionDefinitionType(id: 'i17_lim', labelKo: '적분 평균 꼴의 극한'),
    ],
    'H-INT-17-1': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'i17a_xt', labelKo: '(x−t) 꼴 등식'),
      FunctionDefinitionType(id: 'i17a_move', labelKo: '이동 구간의 미분과 최솟값'),
      FunctionDefinitionType(id: 'i17a_outx', labelKo: '피적분식 밖의 변수'),
    ],
    'H-INT-18': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'i18_tan', labelKo: '지정점 접선과 넓이'),
      FunctionDefinitionType(id: 'i18_equal', labelKo: '두 넓이가 같은 조건'),
      FunctionDefinitionType(id: 'i18_sym', labelKo: '대칭인 두 도형'),
    ],
    'H-INT-18-1': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'i18a_ext', labelKo: '곡선 밖의 점에서 그은 접선'),
      FunctionDefinitionType(id: 'i18a_ratio', labelKo: '넓이의 비'),
      FunctionDefinitionType(id: 'i18a_horiz', labelKo: '가로 넓이와 역함수'),
    ],
    'H-INT-19': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'i19_turn', labelKo: '방향 전환 위치'),
      FunctionDefinitionType(id: 'i19_return', labelKo: '복귀 시각과 거리'),
      FunctionDefinitionType(id: 'i19_throw', labelKo: '던진 물체와 속도 그래프'),
    ],
    'H-INT-19-1': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'i19a_meet', labelKo: '두 점이 만나는 시각'),
      FunctionDefinitionType(id: 'i19a_split', labelKo: '방향을 바꾼 뒤의 이동거리'),
      FunctionDefinitionType(id: 'i19a_const', labelKo: '위치로 상수 정하기'),
    ],
    'H-INT-20': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'i20_anti', labelKo: '부정적분과 함수 결정'),
      FunctionDefinitionType(id: 'i20_defint', labelKo: '정적분 계산과 등식'),
      FunctionDefinitionType(id: 'i20_motion', labelKo: '정의된 함수와 운동'),
      FunctionDefinitionType(id: 'i20_area', labelKo: '넓이와 속도 그래프'),
    ],
    'H-INT-20-1': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'i20a_func', labelKo: '함수 결정과 등식'),
      FunctionDefinitionType(id: 'i20a_calc', labelKo: '정적분의 활용'),
      FunctionDefinitionType(id: 'i20a_area', labelKo: '넓이와 운동'),
    ],
  };

  static List<String> parseTypeIds(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const <String>[];
    return raw
        .split(',')
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList(growable: false);
  }

  static bool isFullSelection(String levelId, List<String> ids) {
    final all = typesFor(levelId).map((type) => type.id).toSet();
    return ids.isEmpty ||
        (ids.length == all.length && ids.toSet().containsAll(all));
  }

  static bool handlesLevel(String levelId) => handles.contains(levelId);

  static List<FunctionDefinitionType> typesFor(String levelId) =>
      _typesByLevel[levelId] ?? const <FunctionDefinitionType>[];

  static bool countsForGate(String levelId, String? typeId) {
    if (typeId == null) return false;
    return typesFor(levelId).any((type) => type.id == typeId);
  }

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

  static String unlockHintFor({required bool isAdvanced}) => isAdvanced
      ? '전체 풀이에서 20문항 이상 A 또는 S 등급을 받으면 이 심화 칸을 완료해.'
      : '전체 풀이에서 20문항 이상 A 또는 S 등급을 받으면 다음 칸이 열려.';
}
