/// Word 22단원 「미분 기본 통합 모의」(H-DER-20) 출제 묶음.
///
/// 지침서 부록 A대로 유형은 옛 신판 1~14단원 묶음 `src_u01`~`src_u14`(id 유지)이다.
/// 모의 전용 생성기는 두지 않고, 묶음에 든 단원 유형 생성기에서 한 문제를 골라
/// 유형 ID만 묶음 ID로 바꾼다(적분 통합 모의와 같은 방식).
/// 심화 유형(곱의 극값, 문자로 주어진 구간)은 미분23 묶음으로 보낸다.
abstract final class DerivativeUnit22GeneratorsP1 {
  static const Map<String, List<String>> mockSources = <String, List<String>>{
    'src_u01': [
      'd01_avg_rate',
      'd01_def_limit',
      'd01_graph_interp',
      'd01_zero_denom',
      'd01_const_cond',
    ],
    'src_u02': [
      'd02_def_function',
      'd02_value_slope',
      'd02_derivative_graph',
      'd02_domain_points',
    ],
    'src_u03': [
      'd03_judge',
      'd03_piece_const',
      'd03_abs_point',
      'd03_combo_view',
      'd03_fix_error',
    ],
    'src_u04': [
      'd04_mark_approach',
      'd04_piece_flag',
      'd04_table_sufficiency',
      'd04_abs_poly_nd',
      'd04_piece_nd_points',
    ],
    'src_u05': [
      'd05_secant_tangent',
      'd05_shift_invariance',
      'd05_info_sufficiency',
      'd05_rate_order',
    ],
    'src_u06': [
      'd06_power_rule',
      'd06_fix_error',
      'd06_const_cond',
      'd06_many_factors',
      'd06_fraction_coeff',
    ],
    'src_u07': [
      'd07_product_basic',
      'd07_fix_error',
      'd07_value_vs_rate',
      'd07_const_cond',
      'd07_square_form',
      'd07_expand_hard',
      'd07_limit_product',
    ],
    'src_u08': [
      'd08_chain_value',
      'd08_power_form',
      'd08_table_chain',
      'd08_fix_error',
      'd08_power_product',
      'd08_limit_identity',
    ],
    'src_u09': [
      'd09_tangent_basic',
      'd09_given_slope',
      'd09_parallel_perp',
      'd09_through_intercept',
      'd09_line_cond',
      'd09_two_curves',
      'd09_param_const',
      'd09_cross_vs_tangent',
    ],
    'src_u10': [
      'd10_hypothesis',
      'd10_find_c',
      'd10_fix_error',
      'd10_mvt_inequality',
      'd10_aux_function',
    ],
    'src_u11': [
      'd11_read_extremum',
      'd11_not_extremum',
      'd11_const_extremum',
      'd11_monotone_cond',
      'd11_no_extremum',
    ],
    'src_u12': [
      'd12_k_roots',
      'd12_interval_roots',
      'd12_fix_multiplicity',
      'd12_line_intersect',
      'd12_sign_interval',
    ],
    'src_u13': [
      'd13_closed_interval',
      'd13_all_x_ineq',
      'd13_solution_exists',
      'd13_application',
      'd13_half_range_ineq',
    ],
    'src_u14': [
      'd14_one_point_values',
      'd14_direction_change',
      'd14_displacement_distance',
      'd14_table_motion',
      'd14_two_points',
      'd14_velocity_zero_cond',
    ],
  };

  static const supportedTypeIds = <String>{
    'src_u01',
    'src_u02',
    'src_u03',
    'src_u04',
    'src_u05',
    'src_u06',
    'src_u07',
    'src_u08',
    'src_u09',
    'src_u10',
    'src_u11',
    'src_u12',
    'src_u13',
    'src_u14',
  };
}
