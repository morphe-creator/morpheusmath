import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// Word 20단원 「변화율 비교 종합 [심화]」 문항 생성기.
abstract final class DerivativeUnit20GeneratorsP1 {
  static const supportedTypeIds = <String>{
    'd18_claim_range',
    'd18_guarantee',
    'd18_sign_combo',
    'd18_tangent_intercept',
  };

  static MathProblem? generate(String typeId, Random random) => switch (typeId) {
    'd18_claim_range' => _claimRange(random),
    'd18_guarantee' => _guarantee(random),
    'd18_sign_combo' => _signCombination(random),
    'd18_tangent_intercept' => _tangentIntercept(random),
    _ => null,
  };

  static MathProblem _claimRange(Random random) {
    final mode = random.nextInt(4);
    final p = 1 + random.nextInt(4);
    final q = p + 1 + random.nextInt(4);
    final u = 2 - p - q;
    final threshold = p * q;
    final function = _quadratic(u, 'C');

    if (mode == 0) {
      return _mc(
        'd18_claim_range',
        '실수 C에 대하여 f(x)=$function이다. 0<$p<$q일 때 f($p)/$p<f($q)/$q, f′($p)<f′($q), f($q)−f($p)>$q−$p가 모두 성립하는 C의 범위는?',
        'C<$threshold',
        ['C≤$threshold', 'C>$threshold', 'C≥$threshold', '모든 실수'],
        '원점 연결선 조건을 정리하면 C<$threshold이다. f′($p)<f′($q)는 항상 참이고, f($q)−f($p)=${2 * (q - p)}>${q - p}도 C와 무관하게 참이므로 교집합은 C<$threshold이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        'd18_claim_range',
        'f(x)=$function, 0<$p<$q에서 세 조건 중 C의 범위를 실제로 제한하는 것은?',
        'f($p)/$p<f($q)/$q',
        [
          'f′($p)<f′($q)',
          'f($q)−f($p)>$q−$p',
          '뒤의 두 조건만 C를 제한한다.',
          '세 조건 모두 C를 제한하지 않는다.',
        ],
        '도함수 비교와 할선 비교에서는 상수 C가 사라진다. 원점 연결선은 함숫값을 입력으로 나누므로 C가 남고 C<$threshold을 만든다.',
      );
    }
    if (mode == 2) {
      return _mc(
        'd18_claim_range',
        'f(x)=$function일 때 원점과 ($p,f($p)), ($q,f($q))를 이은 두 직선의 기울기가 같아지는 C의 값은?',
        '$threshold',
        ['${threshold - 1}', '${threshold + 1}', '${-threshold}', '0'],
        'f($p)/$p=f($q)/$q를 정리하면 C=$threshold이다. 이 값은 엄격부등식 f($p)/$p<f($q)/$q의 경계이므로 원래 범위에는 포함되지 않는다.',
      );
    }
    return _mc(
      'd18_claim_range',
      '0<$p<$q에서 f($p)/$p<f($q)/$q를 정리할 때 반드시 확인해야 하는 내용은?',
      '$p와 $q가 양수이므로 두 수를 곱해도 부등호 방향이 유지된다.',
      const [
        '입력이 양수여도 부등호를 반드시 뒤집는다.',
        '상수항은 원점 연결선 기울기에 영향을 주지 않는다.',
        '원점 연결선 기울기는 도함숫값과 언제나 같다.',
        '두 입력의 부호는 확인할 필요가 없다.',
      ],
      '분모를 없애기 전에 부호를 확인해야 한다. 여기서는 두 입력이 모두 양수라 방향이 유지되지만, 음수 입력이 있으면 같은 계산을 그대로 쓸 수 없다.',
    );
  }

  static MathProblem _guarantee(Random random) {
    final mode = random.nextInt(4);
    final a = -2 + random.nextInt(5);
    final width = 2 + random.nextInt(4);
    final b = a + width;
    final fa = -5 + random.nextInt(11);
    final lower = -2 + random.nextInt(5);
    final upper = lower + 2 + random.nextInt(3);
    final lowValue = fa + lower * width;
    final highValue = fa + upper * width;

    if (mode == 0) {
      return _mc(
        'd18_guarantee',
        '함수 f가 [$a,$b]에서 연속이고 ($a,$b)에서 미분가능하며 f($a)=$fa, 모든 내부 x에서 $lower<f′(x)<$upper이다. 반드시 성립하는 f($b)의 범위는?',
        '$lowValue<f($b)<$highValue',
        [
          '$lowValue≤f($b)≤$highValue',
          'f($b)<$lowValue',
          'f($b)>$highValue',
          '$fa<f($b)<$upper',
        ],
        '평균값 정리에 따라 어떤 c에서 (f($b)−f($a))/${b - a}=f′(c)이다. 주어진 엄격부등식을 곱하면 $lowValue<f($b)<$highValue이다.',
      );
    }
    if (mode == 1) {
      final impossibleSlope = upper + 1 + random.nextInt(3);
      final fb = fa + impossibleSlope * width;
      return _mc(
        'd18_guarantee',
        '함수 f가 [$a,$b]에서 연속이고 ($a,$b)에서 미분가능하며 f($a)=$fa, f($b)=$fb이다. 모든 내부 x에서 f′(x)<$upper이라는 조건에 대한 판단으로 옳은 것은?',
        '평균변화율이 $impossibleSlope이므로 조건을 만족하는 함수는 없다.',
        [
          '끝점의 함숫값만으로는 아무 결론도 낼 수 없다.',
          '일차함수 하나가 반드시 존재한다.',
          '평균변화율이 $upper이므로 조건과 일치한다.',
          'f′($a)<$upper이면 항상 가능하다.',
        ],
        '평균값 정리는 내부 c에서 f′(c)=$impossibleSlope을 요구한다. 이는 모든 내부 점에서 f′<$upper이라는 조건과 모순된다.',
      );
    }
    if (mode == 2) {
      final barrier = lower;
      return _mc(
        'd18_guarantee',
        '[$a,$b]의 평균변화율을 m이라 할 때 f′($a)<m을 반드시 보장하는 추가자료는?',
        'f′($a)<$barrier이고 모든 $a<x<$b에서 f′(x)>$barrier이다.',
        [
          'f′($a)=f′($b)이다.',
          'f($a)<f($b)이다.',
          'f′($b)>m이다.',
          '구간 안 한 점에서만 f′(x)>$barrier이다.',
        ],
        '평균값 정리로 내부 c에서 m=f′(c)이다. 내부 모든 점에서 f′>$barrier이고 f′($a)<$barrier이므로 f′($a)<m이 보장된다.',
      );
    }
    return _mc(
      'd18_guarantee',
      'f($a), f($b), 구간의 평균변화율이 같은 두 함수가 f′($a)의 대소에 대해 서로 다른 결론을 만든다. 이 사실에서 알 수 있는 것은?',
      '주어진 자료만으로 f′($a)와 평균변화율의 순서를 보장할 수 없다.',
      const [
        '두 함수 중 하나는 반드시 다항함수가 아니다.',
        '평균값 정리는 성립하지 않는다.',
        '양끝 함숫값이 같으면 도함수도 모두 같다.',
        '평균변화율은 함수마다 달라야 한다.',
      ],
      '모든 주어진 조건을 만족하면서 결론이 달라지는 반례쌍이 있으면 그 결론은 보장되지 않는다. 함수 모양만 비교하지 말고 조건을 전부 재대입해야 한다.',
    );
  }

  static MathProblem _signCombination(Random random) {
    final mode = random.nextInt(4);
    final a = -(1 + random.nextInt(5));
    final b = 1 + random.nextInt(5);
    final fa = 1 + random.nextInt(9);
    final fb = -(1 + random.nextInt(9));
    final leftSlope = -(1 + random.nextInt(5));

    if (mode == 0) {
      return _mc(
        'd18_sign_combo',
        'a=$a, b=$b이고 a<0<b, f(a)=$fa>0>f(b)=$fb, f′(a)=$leftSlope<0=f′(b)이다. 반드시 참인 것은? ㄱ. f(a)/a<f(b)/b  ㄴ. (f(b)−f(a))/(b−a)<0  ㄷ. f′(a)/f′(b)<0',
        'ㄴ',
        const ['ㄱ', 'ㄱ, ㄴ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ'],
        'ㄴ은 음수인 분자를 양수 b−a로 나누므로 참이다. ㄷ은 분모 f′(b)=0이라 정의되지 않는다. ㄱ의 두 비는 모두 음수이지만 대소는 주어진 부호만으로 정할 수 없다.',
      );
    }
    if (mode == 1) {
      return _mc(
        'd18_sign_combo',
        'f′(a)=$leftSlope, f′(b)=0일 때 f′(a)/f′(b)<0을 참인 부등식으로 사용할 수 없는 이유는?',
        '분모가 0이므로 그 비가 실수로 정의되지 않기 때문이다.',
        const [
          '두 미분계수가 모두 양수이기 때문이다.',
          '음수를 0으로 나누면 0이기 때문이다.',
          '미분계수끼리는 나눌 수 없기 때문이다.',
          '분자가 음수이면 모든 비가 양수이기 때문이다.',
        ],
        '0으로 나눈 비는 정의되지 않는다. 정의되지 않은 식에는 양수·음수의 대소를 붙일 수 없다.',
      );
    }
    if (mode == 2) {
      return _mc(
        'd18_sign_combo',
        'a=$a, b=$b이고 a<0<b, f(a)=$fa>0>f(b)=$fb일 때 [a,b]의 평균변화율의 부호는?',
        '음수',
        const ['양수', '0', '정의되지 않음', '조건만으로 알 수 없음'],
        '분자 f(b)−f(a)는 음수이고 분모 b−a는 양수이므로 평균변화율은 음수이다.',
      );
    }
    return _mc(
      'd18_sign_combo',
      'a=$a, b=$b이고 a<0<b, f(a)=$fa>0>f(b)=$fb일 때 두 원점 연결선 기울기 f(a)/a와 f(b)/b에 대해 반드시 알 수 있는 것은?',
      '두 기울기는 모두 음수이지만 어느 쪽이 더 작은지는 정해지지 않는다.',
      const [
        '두 기울기는 모두 양수이다.',
        '항상 f(a)/a<f(b)/b이다.',
        '항상 f(b)/b<f(a)/a이다.',
        '둘 중 하나는 정의되지 않는다.',
      ],
      '양수를 음수 a로 나눈 값과 음수를 양수 b로 나눈 값은 모두 음수이다. 하지만 크기는 실제 값에 따라 달라져 부호 정보만으로 비교할 수 없다.',
    );
  }

  static MathProblem _tangentIntercept(Random random) {
    final mode = random.nextInt(4);
    final a = -(1 + random.nextInt(5));
    final b = 1 + random.nextInt(5);
    final m = -3 + random.nextInt(7);
    final n = _nonZero(random, -3, 3);
    final r = 1 + random.nextInt(8);
    final s = 1 + random.nextInt(8);
    final fb = n * b + s;

    if (mode == 0) {
      return _mc(
        'd18_tangent_intercept',
        'a=$a, b=$b이고 a<0<b일 때, 두 접점에서의 접선이 각각 y=${_lineBody(m, r)}, y=${_lineBody(n, s)}이다. 반드시 옳은 비교는?',
        'f(a)/a<m이고 n<f(b)/b이다.',
        const [
          'm<f(a)/a이고 f(b)/b<n이다.',
          'f(a)/a<m이고 f(b)/b<n이다.',
          'm<f(a)/a이고 n<f(b)/b이다.',
          'f(a)/a=m이고 f(b)/b=n이다.',
        ],
        '접선이 접점을 지나므로 f(a)=ma+r, f(b)=nb+s이다. r/a<0이고 s/b>0이므로 f(a)/a<m, n<f(b)/b이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        'd18_tangent_intercept',
        '접점 a=$a에서 접선이 y=${_lineBody(m, r)}일 때 m−f(a)/a의 부호는?',
        '양수',
        const ['음수', '0', '정의되지 않음', '조건만으로 알 수 없음'],
        'f(a)=ma+r이므로 m−f(a)/a=−r/a이다. r>0, a<0이어서 −r/a>0이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        'd18_tangent_intercept',
        '접점 b=$b에서 접선이 y=${_lineBody(n, s)}일 때 원점 연결선의 기울기 f(b)/b는?',
        _fraction(fb, b),
        [
          '$n',
          _fraction(n * b - s, b),
          _fraction(s, b),
          _fraction(fb + b, b),
        ],
        '접점이 접선 위에 있으므로 f($b)=${n * b}+$s=$fb이다. 따라서 원점 연결선의 기울기는 f($b)/$b=${_fraction(fb, b)}이다.',
      );
    }
    return _mc(
      'd18_tangent_intercept',
      '양의 절편을 가진 접선 y=mx+r에서 항상 m<f(t)/t라고 판단한 풀이의 오류는?',
      'r/t의 부호는 접점 t의 부호에 따라 달라지므로 t>0과 t<0을 나누어야 한다.',
      const [
        '접선은 접점을 지나지 않는다.',
        '접선의 기울기는 절편 r이다.',
        '원점 연결선은 입력의 부호와 무관하다.',
        '양의 절편을 가진 직선은 존재하지 않는다.',
      ],
      'f(t)/t=m+r/t이다. r>0이어도 t>0이면 m보다 크고 t<0이면 m보다 작으므로 입력의 부호를 먼저 확인해야 한다.',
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

  static String _quadratic(int linear, String constant) {
    final middle = linear == 0
        ? ''
        : linear == 1
        ? '+x'
        : linear == -1
        ? '−x'
        : linear > 0
        ? '+${linear}x'
        : '−${-linear}x';
    return 'x²$middle+$constant';
  }

  static String _lineBody(int slope, int intercept) {
    final x = slope == 0
        ? ''
        : slope == 1
        ? 'x'
        : slope == -1
        ? '−x'
        : slope > 0
        ? '${slope}x'
        : '−${-slope}x';
    if (x.isEmpty) return '$intercept';
    return '$x+$intercept';
  }

  static String _fraction(int numerator, int denominator) {
    final divisor = _gcd(numerator.abs(), denominator.abs());
    final n = numerator ~/ divisor;
    final d = denominator ~/ divisor;
    return d == 1 ? '$n' : '$n/$d';
  }

  static int _gcd(int a, int b) {
    var x = a;
    var y = b;
    while (y != 0) {
      final remainder = x % y;
      x = y;
      y = remainder;
    }
    return x == 0 ? 1 : x;
  }

  static int _nonZero(Random random, int min, int max) {
    var value = 0;
    while (value == 0) {
      value = min + random.nextInt(max - min + 1);
    }
    return value;
  }
}
