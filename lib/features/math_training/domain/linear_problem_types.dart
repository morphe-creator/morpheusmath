import 'package:morpheusmath/features/math_training/domain/function_skill_tree.dart';

/// 일차함수 트리 · 유형 집중학습
class LinearProblemType {
  const LinearProblemType(this.id, this.labelKo);

  final String id;
  final String labelKo;
}

bool isMiddleLinearFunctionLevel(String levelId) =>
    middleLinearFunctionLevelIds.contains(levelId);

List<LinearProblemType> linearProblemTypesFor(String levelId) =>
    switch (levelId) {
      'M-FN-03' => const [
          LinearProblemType('direct', '정비례 y=ax'),
          LinearProblemType('not_direct', '일차이지만 정비례 아님'),
          LinearProblemType('inverse', '반비례 y=a/x'),
          LinearProblemType('square', '제곱 비례'),
        ],
      'M-FN-47' => const [
          LinearProblemType('direct_slope', '정비례(y=ax) 기울기 비교'),
          LinearProblemType('inverse_steep', '반비례 |a|·가파름 비교'),
          LinearProblemType('which', '무엇을 비교하는지'),
        ],
      'M-FN-04' => const [
          LinearProblemType('largest', '기울기가 가장 큰'),
          LinearProblemType('smallest', '기울기가 가장 작은'),
          LinearProblemType('nth_large', 'n번째로 큰 기울기'),
          LinearProblemType('steepest', '가장 가파른 직선'),
          LinearProblemType('gentlest', '가장 완만한 직선'),
          LinearProblemType('closest_x', 'x축에 가장 가까운'),
        ],
      'M-FN-05' => const [
          LinearProblemType('plain', 'y=ax+b 바로 찾기'),
          LinearProblemType('expand', 'x²이 있어도 정리하면 일차'),
          LinearProblemType('inverse', '1/x 반비례와 구분'),
          LinearProblemType('direct_vs_linear', '정비례 vs 일반 일차'),
          LinearProblemType('situation', '상황에서 일차함수 찾기'),
        ],
      'M-FN-06' => const [
          LinearProblemType('two_point', '두 점으로 기울기'),
          LinearProblemType('equation', '식에서 기울기 읽기'),
          LinearProblemType('delta', '변화량이 주어진 기울기'),
          LinearProblemType('parallel', '같은 기울기(평행)'),
        ],
      'M-FN-07' => const [
          LinearProblemType('y_int', 'y절편 바로 읽기'),
          LinearProblemType('x_int', 'x절편 구하기'),
          LinearProblemType('both', '두 절편 모두'),
          LinearProblemType('frac_x', '분수 x절편'),
          LinearProblemType('rearrange', '식 정리 후 절편'),
          LinearProblemType('implicit', 'ax+by=c에 바로 대입'),
          LinearProblemType('proportional', '정비례 절편 0'),
        ],
      'M-FN-08' => const [
          LinearProblemType('y_int', '그래프에서 y절편'),
          LinearProblemType('x_int', '그래프에서 x절편'),
          LinearProblemType('both_mc', '두 절편 객관식'),
          LinearProblemType('value_vs_point', '절편 값과 교점 구분'),
          LinearProblemType('origin', '원점을 지나는 그래프'),
          LinearProblemType('scale', '눈금 간격이 1이 아닌 그래프'),
        ],
      'M-FN-09' => const [
          LinearProblemType('pos', '양의 정수 기울기'),
          LinearProblemType('neg', '음의 정수 기울기'),
          LinearProblemType('frac_pos', '양의 분수 기울기'),
          LinearProblemType('frac_neg', '음의 분수 기울기'),
          LinearProblemType('y_axis', '한 점이 y축 위'),
          LinearProblemType('origin', '원점을 지남'),
          LinearProblemType('neg_coord', '음수 좌표'),
          LinearProblemType('check', '기울기로 보기 제거 후 검산'),
          LinearProblemType('graph', '그래프에서 두 점'),
        ],
      'M-FN-10' => const [
          LinearProblemType('int_pos', '양의 정수 기울기'),
          LinearProblemType('int_neg', '음의 정수 기울기'),
          LinearProblemType('frac_pos', '양의 분수 기울기'),
          LinearProblemType('frac_neg', '음의 분수 기울기'),
          LinearProblemType('reduce', '약분이 필요한 분수'),
          LinearProblemType('flip', '분자·분모 뒤집기'),
          LinearProblemType('steep', '가파른 직선 |m|>1'),
          LinearProblemType('gentle', '완만한 직선 |m|<1'),
          LinearProblemType('sign', '부호를 먼저 판단'),
          LinearProblemType('direction', '그래프로 검산'),
          LinearProblemType('two_point', '두 점 공식과 연결'),
        ],
      'M-FN-11' => const [
          LinearProblemType('both_pos', '두 절편 모두 양수'),
          LinearProblemType('both_neg', '두 절편 모두 음수'),
          LinearProblemType('int_pos', '양의 정수 기울기'),
          LinearProblemType('int_neg', '음의 정수 기울기'),
          LinearProblemType('unit', '기울기 1 또는 −1'),
          LinearProblemType('frac_pos', '양의 분수 기울기'),
          LinearProblemType('frac_neg', '음의 분수 기울기'),
          LinearProblemType('reduce', '약분이 필요한 기울기'),
          LinearProblemType('same_m', '기울기는 맞고 절편만 다름'),
          LinearProblemType('same_b', '절편은 맞고 기울기만 다름'),
          LinearProblemType('direction', '그래프로 보기 제거'),
          LinearProblemType('check', '두 절편으로 검산'),
        ],
      'M-FN-31' => const [
          LinearProblemType('direct', '정비례'),
          LinearProblemType('inverse', '반비례'),
        ],
      'M-FN-32' => const [
          LinearProblemType('eq', '반비례 식'),
          LinearProblemType('graph', '반비례 그래프'),
        ],
      'M-FN-33' => const [
          LinearProblemType('make', '상황 → 식'),
          LinearProblemType('read', '식 읽기'),
        ],
      'M-FN-34' => const [
          LinearProblemType('value', '값 대입'),
          LinearProblemType('inverse_val', '거꾸로 구하기'),
        ],
      'M-FN-35' => const [
          LinearProblemType('equal', '두 식을 같게 놓아 교점'),
          LinearProblemType('neg', '음수 좌표 교점'),
          LinearProblemType('system', '연립방정식과 그래프'),
          LinearProblemType('parallel', '평행한 두 직선'),
          LinearProblemType('same', '같은 직선'),
          LinearProblemType('check', '교점 좌표 검산'),
        ],
      'M-FN-36' => const [
          LinearProblemType('slope', '기울기 의미'),
          LinearProblemType('intercept', '절편 의미'),
        ],
      'M-FN-37' => const [
          LinearProblemType('mix_eq', '식 종합'),
          LinearProblemType('mix_graph', '그래프 종합'),
        ],
      'M-FN-39' => const [
          LinearProblemType('vertices', 'O-A-P-B 사각형'),
          LinearProblemType('equations', '교점 연립방정식'),
          LinearProblemType('intercepts', '필요한 절편 구하기'),
          LinearProblemType('triangles', '두 삼각형 넓이의 합'),
          LinearProblemType('abs', '음수 좌표 절댓값'),
          LinearProblemType('frac', '분수 넓이 객관식'),
          LinearProblemType('boundary', '경계 판별'),
        ],
      'M-FN-40' => const [
          LinearProblemType('given', '절편 두 개가 주어진 넓이'),
          LinearProblemType('abs', '음수 절편 포함'),
          LinearProblemType('equation', '식에서 절편을 구한 뒤 넓이'),
          LinearProblemType('graph', '그래프에서 절편을 읽고 넓이'),
          LinearProblemType('frac', '분수 넓이 객관식'),
        ],
      'M-FN-41' => const [
          LinearProblemType('mag', '절편의 크기만'),
          LinearProblemType('sign_x', '방향으로 x절편'),
          LinearProblemType('sign_y', '방향으로 y절편'),
          LinearProblemType('missing', '부호 정보 부족'),
          LinearProblemType('frac', '분수 절편 객관식'),
        ],
      'M-FN-42' => const [
          LinearProblemType('y_axis', '두 직선과 y축 삼각형'),
          LinearProblemType('x_axis', '두 직선과 x축 삼각형'),
          LinearProblemType('abs', '음수 절편 포함'),
          LinearProblemType('neg_meet', '교점 음수 좌표'),
          LinearProblemType('order', '교점→절편→넓이'),
          LinearProblemType('frac', '분수 넓이 객관식'),
        ],
      _ => const [],
    };
