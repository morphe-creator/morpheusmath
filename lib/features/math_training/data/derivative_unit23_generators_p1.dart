/// Word 23단원 「미분 심화 통합 모의」(H-DER-21) 출제 묶음.
///
/// 지침서 부록 A대로 유형은 묶음 7개 `src_u15`~`src_u19`, `src_adv_u11`, `src_adv_u13`(id 유지)이다.
/// 옛 신판 15~19단원(현재 미분17·18·19·20·21) 유형과 미분11·15의 심화 유형에서 출제한다.
abstract final class DerivativeUnit23GeneratorsP1 {
  static const Map<String, List<String>> mockSources = <String, List<String>>{
    'src_u15': [
      'd15_external_lines',
      'd15_point_condition',
      'd15_wrong_slope',
      'd15_quadrant_cond',
    ],
    'src_u16': [
      'd16_slope_count',
      'd16_slope_through_point',
      'd16_point_count',
      'd16_derivative_only',
    ],
    'src_u17': [
      'd17_system_restore',
      'd17_factor_restore',
      'd17_square_cond',
      'd17_abs_root_count',
      'd17_interval_extremum',
      'd17_min_slope_tangent',
    ],
    'src_u18': [
      'd18_claim_range',
      'd18_guarantee',
      'd18_sign_combo',
      'd18_tangent_intercept',
    ],
    'src_u19': [
      'd19_fix_formula',
      'd19_table_value',
      'd19_domain_cancel',
      'd19_const_cond',
      'd19_reciprocal_special',
      'd19_point_derivative',
    ],
    'src_adv_u11': [
      'd11_product_extremum',
    ],
    'src_adv_u13': [
      'd13_letter_interval',
    ],
  };

  static const supportedTypeIds = <String>{
    'src_u15',
    'src_u16',
    'src_u17',
    'src_u18',
    'src_u19',
    'src_adv_u11',
    'src_adv_u13',
  };
}
