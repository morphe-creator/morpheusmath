import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// Word 18단원 「접선의 개수와 기울기 조건 [심화]」 문항 생성기.
abstract final class DerivativeUnit18GeneratorsP1 {
  static const supportedTypeIds = <String>{
    'd16_slope_count',
    'd16_slope_through_point',
    'd16_point_count',
    'd16_derivative_only',
  };

  static MathProblem? generate(String typeId, Random random) => switch (typeId) {
    'd16_slope_count' => _slopeCount(random),
    'd16_slope_through_point' => _slopeThroughPoint(random),
    'd16_point_count' => _pointCount(random),
    'd16_derivative_only' => _derivativeOnly(random),
    _ => null,
  };

  static MathProblem _slopeCount(Random random) {
    final mode = random.nextInt(4);
    final a = 1 + random.nextInt(6);
    final c = -8 + random.nextInt(17);
    final u = 1 + random.nextInt(7);
    final boundary = -3 * a * a;
    final m = 3 * u * u + boundary;
    final function = 'x³${_signedTerm(-3 * a * a, 'x')}${_signed(c)}';

    if (mode == 0) {
      return _mc(
        'd16_slope_count',
        '곡선 y=$function에서 기울기가 $m인 서로 다른 접선의 개수는?',
        '2개',
        const ['0개', '1개', '3개', '무수히 많다.'],
        'f′(x)=3x²${_signed(boundary)}이고 f′(t)=$m에서 t=±$u이다. 두 접선의 기울기는 같지만 y절편은 서로 달라 서로 다른 접선은 2개이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        'd16_slope_count',
        '곡선 y=$function에서 기울기가 m인 서로 다른 접선이 정확히 2개 존재하기 위한 m의 범위는?',
        'm>$boundary',
        ['m≥$boundary', 'm<$boundary', 'm≤$boundary', 'm=$boundary'],
        'f′(t)=m은 3t²${_signed(boundary)}=m이다. 서로 다른 두 실근을 가지려면 m>$boundary이어야 한다.',
      );
    }
    if (mode == 2) {
      return _mc(
        'd16_slope_count',
        '곡선 y=$function에서 기울기가 $boundary인 접선의 접점 수와 서로 다른 접선 수는?',
        '접점 1개, 접선 1개',
        const ['접점 2개, 접선 1개', '접점 2개, 접선 2개', '접점 1개, 접선 2개', '접점과 접선이 모두 없다.'],
        'f′(t)=$boundary에서 t=0이 중근으로 나온다. 실제 접점은 하나이고 그 접점에서 정해지는 접선도 하나이다.',
      );
    }
    return _mc(
      'd16_slope_count',
      '같은 기울기를 가진 두 접선 후보가 서로 다른 직선인지 판정하는 방법으로 옳은 것은?',
      '각 접선의 y절편까지 구해 비교한다.',
      const ['접점의 x좌표만 비교한다.', '기울기가 같으므로 무조건 같은 직선이다.', '접점의 y좌표만 비교한다.', '도함수의 최고차항만 비교한다.'],
      '직선 y=mx+b는 기울기 m과 y절편 b가 모두 같아야 같은 직선이다. 접점이 달라도 같은 직선일 수 있으므로 직선식까지 비교한다.',
    );
  }

  static MathProblem _slopeThroughPoint(Random random) {
    final mode = random.nextInt(4);
    final h = 1 + random.nextInt(6);
    final c = -7 + random.nextInt(15);
    final p = 2 * h + 1;
    final low = c - 2 * h * h * h;
    final high = c + 2 * h * h * h;
    final chooseLow = random.nextBool();
    final q = chooseLow ? low : high;
    final selectedT = chooseLow ? h : -h;
    final function = 'x³${_signedTerm(-3 * h * h, 'x')}${_signed(c)}';

    if (mode == 0) {
      return _mc(
        'd16_slope_through_point',
        '곡선 y=$function의 수평 접선 중 점 P($p,$q)를 지나는 직선은?',
        'y=$q',
        ['y=${chooseLow ? high : low}', 'y=${q + h}', 'y=${q - h}', '그런 접선은 없다.'],
        'f′(t)=3(t²−${h * h})=0에서 t=±$h이다. 두 수평 접선은 y=$low, y=$high이고 P의 y좌표가 $q이므로 y=$q만 P를 지난다.',
      );
    }
    if (mode == 1) {
      return _mc(
        'd16_slope_through_point',
        '곡선 y=$function에서 기울기가 0인 접선의 접점 중 수평선 y=$q 위의 접점은?',
        '($selectedT,$q)',
        ['(${-selectedT},$q)', '($p,$q)', '(0,$c)', '그런 접점은 없다.'],
        '수평 접점 후보는 t=±$h이다. f($selectedT)=$q이므로 접점은 ($selectedT,$q)이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        'd16_slope_through_point',
        '곡선 y=$function에서 기울기가 0인 서로 다른 접선의 개수는?',
        '2개',
        const ['0개', '1개', '3개', '무수히 많다.'],
        'f′(t)=0의 두 근은 t=±$h이고 접선은 y=$low, y=$high이다. 기울기는 같지만 절편이 달라 두 직선이다.',
      );
    }
    return _mc(
      'd16_slope_through_point',
      '기울기가 m이고 점 P(p,q)를 지나는 접선을 찾는 조건을 바르게 짝지은 것은?',
      'f′(t)=m, q=f′(t)(p−t)+f(t)',
      const ['f′(p)=m, q=f′(p)(t−p)+f(p)', 'f(t)=m, q=f′(t)(p−t)', 'f′(t)=p, q=mt+f(t)', 'f′(q)=m, p=f′(q)(t−q)+f(q)'],
      '접점은 (t,f(t))이므로 먼저 f′(t)=m을 만족해야 한다. 그 접선에 P를 대입한 식이 두 번째 조건이다.',
    );
  }

  static MathProblem _pointCount(Random random) {
    final mode = random.nextInt(4);
    final p = 2 + random.nextInt(5);
    final a = -5 + random.nextInt(11);
    final c = -7 + random.nextInt(15);
    final lower = a * p + c;
    final upper = p * p * p + lower;
    final middle = lower + 1 + random.nextInt(upper - lower - 1);
    final function = 'x³${_signedTerm(a, 'x')}${_signed(c)}';

    if (mode == 0) {
      return _mc(
        'd16_point_count',
        '곡선 y=$function에 점 P($p,k)에서 그은 서로 다른 접선이 정확히 3개이기 위한 k의 범위는?',
        '$lower<k<$upper',
        ['$lower≤k≤$upper', 'k<$lower 또는 k>$upper', 'k=$lower 또는 k=$upper', '$lower<k≤$upper'],
        '접점 조건은 k=−2t³+${3 * p}t²${_signed(lower)}이다. 오른쪽 함수의 극솟값은 $lower, 극댓값은 $upper이므로 그 사이에서 서로 다른 세 실근이 나온다.',
      );
    }
    if (mode == 1) {
      return _mc(
        'd16_point_count',
        '곡선 y=$function에 점 P($p,$middle)에서 그을 수 있는 서로 다른 접선의 개수는?',
        '3개',
        const ['0개', '1개', '2개', '무수히 많다.'],
        '$lower<$middle<$upper이므로 접점 조건은 서로 다른 세 실근을 가진다. 이 함수족에서는 절편 c−2t³이 접점 t에 따라 달라 세 접선도 서로 다르다.',
      );
    }
    if (mode == 2) {
      final atUpper = random.nextBool();
      final k = atUpper ? upper : lower;
      return _mc(
        'd16_point_count',
        '곡선 y=$function에 점 P($p,$k)에서 그을 수 있는 서로 다른 접선의 개수는?',
        '2개',
        const ['0개', '1개', '3개', '무수히 많다.'],
        'k가 접점 조건 함수의 ${atUpper ? '극댓값' : '극솟값'}과 같아 한 근은 중근이고 다른 실근이 하나 더 있다. 따라서 서로 다른 접점과 접선은 각각 2개이다.',
      );
    }
    return _mc(
      'd16_point_count',
      '점 P(p,k)에서 곡선 y=f(x)에 그은 접선의 개수를 조사하는 절차로 가장 알맞은 것은?',
      'H(t)=f′(t)(p−t)+f(t)를 만들고 H(t)=k의 서로 다른 실근과 직선 중복을 조사한다.',
      const ['f′(p)=k의 근만 구한다.', 'f(t)=k의 교점 개수만 센다.', 'H(t)의 최고차항 부호만 보고 정한다.', '접점 후보의 개수를 직선 중복 확인 없이 그대로 쓴다.'],
      '접점 t가 만드는 접선이 P를 지나는 조건이 H(t)=k이다. 실근을 구한 뒤 각 접선의 기울기와 절편까지 비교해야 한다.',
    );
  }

  static MathProblem _derivativeOnly(Random random) {
    final mode = random.nextInt(4);
    final p = 2 + random.nextInt(4);
    final q = -5 + random.nextInt(11);
    final lower = q - p * p * p;
    final upper = q;
    final c = lower + 1 + random.nextInt(upper - lower - 1);

    if (mode == 0) {
      return _mc(
        'd16_derivative_only',
        '도함수가 f′(x)=3x²일 때 점 P($p,$q)에서 곡선 y=f(x)에 그은 접선의 개수를 하나로 정하는 데 추가로 필요한 정보는?',
        'f(0)의 값',
        const ['f′(0)의 값', 'f′(1)의 값', '도함수의 최고차항 계수', '점 P의 x좌표'],
        'f(x)=x³+C이므로 도함수만으로는 상수 C를 알 수 없다. f(0)=C를 알면 곡선의 위치와 접점 조건이 정해진다.',
      );
    }
    if (mode == 1) {
      return _mc(
        'd16_derivative_only',
        'f′(x)=3x², f(0)=$c일 때 점 P($p,$q)에서 곡선 y=f(x)에 그을 수 있는 서로 다른 접선의 개수는?',
        '3개',
        const ['0개', '1개', '2개', '무수히 많다.'],
        'f(x)=x³${_signed(c)}이다. 접점 조건은 $q=−2t³+${3 * p}t²${_signed(c)}이고 $lower<$c<$upper이므로 서로 다른 세 실근과 세 접선이 생긴다.',
      );
    }
    if (mode == 2) {
      final outside = upper + 1 + random.nextInt(5);
      return _mc(
        'd16_derivative_only',
        'f′(x)=3x²인 두 함수 f(x)=x³${_signed(c)}, g(x)=x³${_signed(outside)}에 대하여 P($p,$q)에서 그은 접선의 개수를 비교한 것은?',
        'f에는 3개, g에는 1개이다.',
        const ['두 함수 모두 3개이다.', 'f에는 1개, g에는 3개이다.', '두 함수 모두 1개이다.', '도함수가 같으므로 언제나 개수도 같다.'],
        '같은 도함수를 가져도 상수항에 따라 그래프의 세로 위치가 달라진다. $c는 세 접선 구간 안이고 $outside은 그 밖이므로 개수가 달라진다.',
      );
    }
    return _mc(
      'd16_derivative_only',
      '일차함수 f(x)=${p}x${_signed(q)}에서 기울기가 $p인 접선의 접점 수와 서로 다른 접선 수는?',
      '접점은 무수히 많고, 서로 다른 접선은 1개이다.',
      const ['접점과 접선이 모두 1개이다.', '접점은 1개이고 접선은 무수히 많다.', '접점과 접선이 모두 무수히 많다.', '접점과 접선이 모두 없다.'],
      '일차함수에서는 모든 점에서 접선이 함수 자체와 같다. 접점은 무수히 많지만 직선은 y=${p}x${_signed(q)} 하나뿐이다.',
    );
  }

  static MathProblem _mc(
    String id,
    String stem,
    String answer,
    List<String> distractors,
    String explanation,
  ) {
    final options = <String>[answer];
    for (final value in distractors) {
      if (options.length == 5) break;
      if (!options.contains(value)) options.add(value);
    }
    var filler = 1;
    while (options.length < 5) {
      options.add('해당 없음 ${filler++}');
    }
    return MathProblem(
      question: '$stem\n${[for (var i = 0; i < 5; i++) '${i + 1}. ${options[i]}'].join('\n')}',
      answer: '1',
      explanation: explanation,
      multipleChoiceGridLayout: true,
      practiceTypeId: id,
    );
  }

  static String _signed(int value) =>
      value == 0 ? '' : value > 0 ? '+$value' : '−${-value}';

  static String _signedTerm(int coefficient, String variable) {
    if (coefficient == 0) return '';
    if (coefficient == 1) return '+$variable';
    if (coefficient == -1) return '−$variable';
    return coefficient > 0
        ? '+$coefficient$variable'
        : '−${-coefficient}$variable';
  }
}
