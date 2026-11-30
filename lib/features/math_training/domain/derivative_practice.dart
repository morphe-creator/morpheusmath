import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/practice_unlock_policy.dart';

/// 신판 미분 연습의 명시적 레벨·유형 카탈로그.
/// 콘텐츠 이식이 끝난 레벨만 [handles]에 넣어 구판 흐름과 섞이지 않게 한다.
abstract final class DerivativePractice {
  static const perTypeCount = 10;
  static const passCorrect = 9;
  static const sessionCount = 20;
  static const sessionMin = 10;
  static const sessionMax = 40;
  static const sessionStep = 5;
  static const sessionCounts = <int>[10, 15, 20, 25, 30, 35, 40];

  static const Set<String> handles = <String>{
    'H-DER-01',
    'H-DER-02',
    'H-DER-03',
    'H-DER-17',
    'H-DER-18',
    'H-DER-04',
    'H-DER-05',
    'H-DER-07',
    'H-DER-08',
    'H-DER-09',
    'H-DER-10',
    'H-DER-22',
    'H-DER-23',
    'H-DER-16',
    'H-DER-11',
    'H-DER-12',
    'H-DER-13',
    'H-DER-14',
    'H-DER-15',
    'H-DER-19',
    'H-DER-06',
    'H-DER-20',
    'H-DER-21',
  };
  static const Map<String, List<FunctionDefinitionType>> _typesByLevel = {
    'H-DER-01': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'd01_avg_rate', labelKo: '두 점 사이 평균변화율'),
      FunctionDefinitionType(id: 'd01_def_limit', labelKo: '정의로 구하는 미분계수'),
      FunctionDefinitionType(id: 'd01_graph_interp', labelKo: '평균·순간과 그래프 해석'),
      FunctionDefinitionType(id: 'd01_zero_denom', labelKo: '분모가 0으로 가는 극한'),
      FunctionDefinitionType(id: 'd01_const_cond', labelKo: '미분계수 조건과 상수'),
    ],
    'H-DER-02': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'd02_def_function', labelKo: '정의로 구한 도함수'),
      FunctionDefinitionType(id: 'd02_value_slope', labelKo: '함숫값·미분계수·도함수'),
      FunctionDefinitionType(id: 'd02_derivative_graph', labelKo: '도함수 그래프 읽기'),
      FunctionDefinitionType(id: 'd02_domain_points', labelKo: '도함수의 정의역'),
    ],
    'H-DER-03': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'd03_judge', labelKo: '연속·미분가능 판정'),
      FunctionDefinitionType(id: 'd03_piece_const', labelKo: '구간별 함수의 상수'),
      FunctionDefinitionType(id: 'd03_abs_point', labelKo: '절댓값 함수의 미분가능성'),
      FunctionDefinitionType(id: 'd03_combo_view', labelKo: '합·곱·절댓값 판정'),
      FunctionDefinitionType(id: 'd03_fix_error', labelKo: '잘못된 풀이 교정'),
    ],
    'H-DER-17': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'd04_mark_approach', labelKo: '표시점·접근 경로·기울기'),
      FunctionDefinitionType(id: 'd04_piece_flag', labelKo: '구간별 함수 판정'),
      FunctionDefinitionType(
        id: 'd04_table_sufficiency',
        labelKo: '표 자료와 정보의 충분성',
      ),
      FunctionDefinitionType(id: 'd04_abs_poly_nd', labelKo: '절댓값 다항함수의 미분불가점'),
      FunctionDefinitionType(id: 'd04_piece_nd_points', labelKo: '구간별 미분불가점'),
    ],
    'H-DER-18': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'd05_secant_tangent', labelKo: '할선·접선·원점 연결선'),
      FunctionDefinitionType(id: 'd05_shift_invariance', labelKo: '평행이동과 기울기'),
      FunctionDefinitionType(
        id: 'd05_info_sufficiency',
        labelKo: '기울기 정보의 충분성',
      ),
      FunctionDefinitionType(id: 'd05_rate_order', labelKo: '미분계수의 순서 읽기'),
    ],
    'H-DER-04': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'd06_power_rule', labelKo: '합·차·상수배와 미분계수'),
      FunctionDefinitionType(id: 'd06_fix_error', labelKo: '잘못된 도함수 고치기'),
      FunctionDefinitionType(id: 'd06_const_cond', labelKo: '조건으로 계수 정하기'),
      FunctionDefinitionType(id: 'd06_many_factors', labelKo: '인수가 많은 곱의 미분계수'),
      FunctionDefinitionType(
        id: 'd06_fraction_coeff',
        labelKo: '분수 계수와 전개 후 미분',
      ),
    ],
    'H-DER-05': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'd07_product_basic', labelKo: '곱의 도함수'),
      FunctionDefinitionType(id: 'd07_fix_error', labelKo: '곱 미분 오류 고치기'),
      FunctionDefinitionType(id: 'd07_value_vs_rate', labelKo: '함숫값 0과 변화율 0'),
      FunctionDefinitionType(id: 'd07_const_cond', labelKo: '곱의 조건으로 상수 찾기'),
      FunctionDefinitionType(id: 'd07_square_form', labelKo: '같은 인자의 곱'),
      FunctionDefinitionType(id: 'd07_expand_hard', labelKo: '전개가 복잡한 곱'),
      FunctionDefinitionType(id: 'd07_limit_product', labelKo: '극한 조건과 곱의 미분'),
    ],
    'H-DER-07': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'd08_chain_value', labelKo: '합성함수의 값과 미분계수'),
      FunctionDefinitionType(id: 'd08_power_form', labelKo: '다항식 거듭제곱의 미분'),
      FunctionDefinitionType(id: 'd08_table_chain', labelKo: '표에서 합성의 미분계수'),
      FunctionDefinitionType(id: 'd08_fix_error', labelKo: '합성 미분 오류 고치기'),
      FunctionDefinitionType(id: 'd08_power_product', labelKo: '거듭제곱과 곱의 미분'),
      FunctionDefinitionType(
        id: 'd08_limit_identity',
        labelKo: '극한·항등식과 합성 미분',
      ),
    ],
    'H-DER-08': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'd09_tangent_basic', labelKo: '곡선 위 점에서의 접선'),
      FunctionDefinitionType(id: 'd09_given_slope', labelKo: '기울기가 주어진 접선'),
      FunctionDefinitionType(id: 'd09_parallel_perp', labelKo: '평행·수직인 접선'),
      FunctionDefinitionType(id: 'd09_through_intercept', labelKo: '지나는 점과 절편'),
      FunctionDefinitionType(id: 'd09_line_cond', labelKo: '직선과 곡선의 접하는 조건'),
      FunctionDefinitionType(id: 'd09_two_curves', labelKo: '두 곡선이 접하는 조건'),
      FunctionDefinitionType(id: 'd09_param_const', labelKo: '접선 조건과 상수'),
      FunctionDefinitionType(id: 'd09_cross_vs_tangent', labelKo: '교점과 접선 구별'),
    ],
    'H-DER-09': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'd10_hypothesis', labelKo: '정리의 가정 확인'),
      FunctionDefinitionType(id: 'd10_find_c', labelKo: '롤·평균값 정리의 c'),
      FunctionDefinitionType(id: 'd10_fix_error', labelKo: '평균값 정리 오류 고치기'),
      FunctionDefinitionType(id: 'd10_mvt_inequality', labelKo: '평균값 정리와 범위'),
      FunctionDefinitionType(id: 'd10_aux_function', labelKo: '보조함수와 롤의 정리'),
    ],
    'H-DER-10': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'd11_read_extremum', labelKo: '그래프·부호표와 극값'),
      FunctionDefinitionType(id: 'd11_not_extremum', labelKo: '수평 접선과 극값 구별'),
      FunctionDefinitionType(id: 'd11_const_extremum', labelKo: '극값 조건과 상수'),
      FunctionDefinitionType(id: 'd11_monotone_cond', labelKo: '증가·감소 조건'),
      FunctionDefinitionType(id: 'd11_no_extremum', labelKo: '극값이 없을 조건'),
      FunctionDefinitionType(
        id: 'd11_product_extremum',
        labelKo: '곱의 미분법과 극값 · 심화',
      ),
    ],
    'H-DER-22': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'd12c_coeff_change', labelKo: '계수 변화와 그래프 이동'),
      FunctionDefinitionType(
        id: 'd12c_shape_discriminant',
        labelKo: '판별식과 삼차함수 개형',
      ),
      FunctionDefinitionType(
        id: 'd12c_derivative_graph',
        labelKo: '도함수 그래프로 개형 읽기',
      ),
      FunctionDefinitionType(
        id: 'd12c_inflection_symmetry',
        labelKo: '변곡점과 극점의 점대칭',
      ),
      FunctionDefinitionType(
        id: 'd12c_coefficient_sign',
        labelKo: '그래프에서 계수 부호 읽기',
      ),
    ],
    'H-DER-23': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'd13q_coeff_change', labelKo: '계수 변화와 그래프'),
      FunctionDefinitionType(id: 'd13q_shape_extrema', labelKo: 'W·M 모양과 극값 조건'),
      FunctionDefinitionType(
        id: 'd13q_derivative_graph',
        labelKo: '도함수 그래프로 사차 개형 읽기',
      ),
      FunctionDefinitionType(id: 'd13q_symmetry', labelKo: 'y축 대칭과 극값'),
      FunctionDefinitionType(
        id: 'd13q_coefficient_sign',
        labelKo: '그래프에서 계수 부호 읽기',
      ),
    ],
    'H-DER-16': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'd12_k_roots', labelKo: '수평선과 실근 개수'),
      FunctionDefinitionType(id: 'd12_interval_roots', labelKo: '제한 구간의 실근'),
      FunctionDefinitionType(id: 'd12_fix_multiplicity', labelKo: '접점과 중복도 교정'),
      FunctionDefinitionType(id: 'd12_line_intersect', labelKo: '곡선과 직선의 교점'),
      FunctionDefinitionType(id: 'd12_sign_interval', labelKo: '부호 변화와 실근 구간'),
    ],
    'H-DER-11': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'd13_closed_interval', labelKo: '구간의 최대·최소'),
      FunctionDefinitionType(id: 'd13_all_x_ineq', labelKo: '모든 x에서의 부등식'),
      FunctionDefinitionType(id: 'd13_solution_exists', labelKo: '방정식의 해 존재 범위'),
      FunctionDefinitionType(id: 'd13_application', labelKo: '상황의 최대·최소'),
      FunctionDefinitionType(id: 'd13_letter_interval', labelKo: '문자로 주어진 구간'),
      FunctionDefinitionType(id: 'd13_half_range_ineq', labelKo: '한쪽 구간의 부등식'),
    ],
    'H-DER-12': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'd14_one_point_values', labelKo: '한 시각의 속도·가속도·속력'),
      FunctionDefinitionType(id: 'd14_direction_change', labelKo: '정지와 방향 전환'),
      FunctionDefinitionType(id: 'd14_displacement_distance', labelKo: '변위와 총 이동거리'),
      FunctionDefinitionType(id: 'd14_table_motion', labelKo: '위치표와 정보의 충분성'),
      FunctionDefinitionType(id: 'd14_two_points', labelKo: '두 점의 속도와 가속도'),
      FunctionDefinitionType(id: 'd14_velocity_zero_cond', labelKo: '속도 0 조건과 상수'),
    ],
    'H-DER-13': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'd15_external_lines', labelKo: '곡선 밖 점을 지나는 접선'),
      FunctionDefinitionType(id: 'd15_point_condition', labelKo: '접점 조건과 모든 실근'),
      FunctionDefinitionType(id: 'd15_wrong_slope', labelKo: '통과점과 접점의 구별'),
      FunctionDefinitionType(id: 'd15_quadrant_cond', labelKo: '접점의 위치 조건'),
    ],
    'H-DER-14': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'd16_slope_count', labelKo: '기울기가 정해진 접선의 개수'),
      FunctionDefinitionType(id: 'd16_slope_through_point', labelKo: '기울기와 통과점을 함께 만족하는 접선'),
      FunctionDefinitionType(id: 'd16_point_count', labelKo: '움직이는 점에서 그은 접선의 개수'),
      FunctionDefinitionType(id: 'd16_derivative_only', labelKo: '도함수 정보의 충분성'),
    ],
    'H-DER-15': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'd17_system_restore', labelKo: '조건을 계수로 옮겨 삼차함수 복원'),
      FunctionDefinitionType(id: 'd17_factor_restore', labelKo: '인수 꼴로 삼차함수 복원'),
      FunctionDefinitionType(id: 'd17_square_cond', labelKo: '제곱 조건의 가능한 함수'),
      FunctionDefinitionType(id: 'd17_abs_root_count', labelKo: '절댓값 방정식의 실근 개수'),
      FunctionDefinitionType(id: 'd17_interval_extremum', labelKo: '구간에서의 최대·최소'),
      FunctionDefinitionType(id: 'd17_min_slope_tangent', labelKo: '기울기가 가장 작은 접선'),
    ],
    'H-DER-19': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'd18_claim_range', labelKo: '세 비교가 모두 성립하는 범위'),
      FunctionDefinitionType(id: 'd18_guarantee', labelKo: '보장·정보 부족·모순 판정'),
      FunctionDefinitionType(id: 'd18_sign_combo', labelKo: '부호 조건과 주장 결합'),
      FunctionDefinitionType(id: 'd18_tangent_intercept', labelKo: '접선 절편으로 기울기 비교'),
    ],
    'H-DER-06': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'd19_fix_formula', labelKo: '몫 미분 공식과 오류 교정'),
      FunctionDefinitionType(id: 'd19_table_value', labelKo: '표에서 몫의 미분계수'),
      FunctionDefinitionType(id: 'd19_domain_cancel', labelKo: '약분과 원래 정의역'),
      FunctionDefinitionType(id: 'd19_const_cond', labelKo: '미분계수 조건으로 상수 찾기'),
      FunctionDefinitionType(id: 'd19_reciprocal_special', labelKo: '역수와 상수 분모'),
      FunctionDefinitionType(id: 'd19_point_derivative', labelKo: '한 점에서 몫의 미분계수'),
    ],
    'H-DER-20': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'src_u01', labelKo: '미분1 미분계수의 뜻'),
      FunctionDefinitionType(id: 'src_u02', labelKo: '미분2 도함수'),
      FunctionDefinitionType(id: 'src_u03', labelKo: '미분3 미분가능과 연속'),
      FunctionDefinitionType(id: 'src_u04', labelKo: '미분4 그래프에서 극한·연속·미분가능 판정'),
      FunctionDefinitionType(id: 'src_u05', labelKo: '미분5 그래프로 보는 변화율 비교'),
      FunctionDefinitionType(id: 'src_u06', labelKo: '미분6 다항함수의 미분법'),
      FunctionDefinitionType(id: 'src_u07', labelKo: '미분7 곱의 미분법'),
      FunctionDefinitionType(id: 'src_u08', labelKo: '미분8 다항식 합성의 미분'),
      FunctionDefinitionType(id: 'src_u09', labelKo: '미분9 접선의 방정식과 접하는 조건'),
      FunctionDefinitionType(id: 'src_u10', labelKo: '미분10 롤의 정리와 평균값 정리'),
      FunctionDefinitionType(id: 'src_u11', labelKo: '미분11 증가·감소와 극대·극소'),
      FunctionDefinitionType(id: 'src_u12', labelKo: '미분14 그래프와 실근의 개수'),
      FunctionDefinitionType(id: 'src_u13', labelKo: '미분15 최대·최소와 방정식·부등식 활용'),
      FunctionDefinitionType(id: 'src_u14', labelKo: '미분16 속도·가속도와 미분 종합'),
    ],
    'H-DER-21': <FunctionDefinitionType>[
      FunctionDefinitionType(id: 'src_u15', labelKo: '미분17 곡선 밖 점에서의 접선'),
      FunctionDefinitionType(id: 'src_u16', labelKo: '미분18 접선의 개수와 기울기 조건'),
      FunctionDefinitionType(id: 'src_u17', labelKo: '미분19 삼차함수 조건과 그래프 종합'),
      FunctionDefinitionType(id: 'src_u18', labelKo: '미분20 변화율 비교 종합'),
      FunctionDefinitionType(id: 'src_u19', labelKo: '미분21 몫의 미분법'),
      FunctionDefinitionType(id: 'src_adv_u11', labelKo: '미분11 심화 · 곱의 미분과 극값'),
      FunctionDefinitionType(id: 'src_adv_u13', labelKo: '미분15 심화 · 문자로 주어진 구간'),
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
    final all = defaultTypeIdsFor(levelId).toSet();
    return ids.isEmpty ||
        (ids.length == all.length && ids.toSet().containsAll(all));
  }

  static List<String> defaultTypeIdsFor(String levelId) => typesFor(levelId)
      .map((type) => type.id)
      .where((id) => id != 'd11_product_extremum')
      .toList(growable: false);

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
