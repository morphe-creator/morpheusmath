import 'dart:math' as math;

import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/exponent_superscript.dart';

/// 수학고등학습소 문항 — 대단원을 넓게 섞되 한국 중등 용어만 쓴다.
class AdvancedAcademyProblemGenerator {
  AdvancedAcademyProblemGenerator({math.Random? random})
      : _r = random ?? math.Random();

  final math.Random _r;

  List<MathProblem> generate(String levelId, int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    var attempts = 0;
    while (out.length < count && attempts < count * 60) {
      attempts++;
      final p = _one(levelId);
      if (p == null || !seen.add(p.question)) continue;
      out.add(p);
    }
    return out;
  }

  MathProblem? _one(String levelId) {
    return switch (levelId) {
      'ADV-NUM-01' => _num01(),
      'ADV-NUM-02' => _num02(),
      'ADV-NUM-03' => _num03(),
      'ADV-NUM-04' => _num04(),
      'ADV-EQ-01' => _eq01(),
      'ADV-EQ-02' => _eq02(),
      'ADV-FN-01' => _fn01(),
      'ADV-FN-02' => _fn02(),
      'ADV-FN-03' => _fn03(),
      'ADV-GEO-01' => _geo01(),
      'ADV-GEO-02' => _geo02(),
      'ADV-GEO-03' => _geo03(),
      'ADV-GEO-04' => _geo04(),
      'ADV-GEO-05' => _geo05(),
      'ADV-GEO-06' => _geo06(),
      'ADV-GEO-07' => _geo07(),
      'ADV-ST-01' => _st01(),
      'ADV-ST-02' => _st02(),
      'ADV-ST-03' => _st03(),
      _ => null,
    };
  }

  MathProblem _mc(
    String q,
    List<String> choices,
    int correct,
    String left,
    String right,
  ) {
    final buf = StringBuffer(q);
    for (var i = 0; i < choices.length; i++) {
      buf.write('\n${i + 1}. ${choices[i]}');
    }
    return MathProblem(
      question: buf.toString(),
      answer: '${correct + 1}',
      explanation: DualPaneText.encode(left, right),
      hint: '요점부터 읽고 보기를 고르세요.',
      multipleChoiceGridLayout: true,
    );
  }

  int _gcd(int a, int b) {
    a = a.abs();
    b = b.abs();
    while (b != 0) {
      final t = a % b;
      a = b;
      b = t;
    }
    return a;
  }

  int _lcm(int a, int b) => a ~/ _gcd(a, b) * b;

  MathProblem _num01() {
    final kind = _r.nextInt(3);
    if (kind == 0) {
      final a = 12 + _r.nextInt(20);
      final b = 18 + _r.nextInt(24);
      final g = _gcd(a, b);
      final l = _lcm(a, b);
      return _mc(
        '$a와 $b의 최대공약수와 최소공배수의 곱은?',
        ['${g * l}', '${a + b}', '${a * b * 2}', '${g + l}'],
        0,
        '【요약】\n최대공약수×최소공배수 = 두 수의 곱',
        '【풀이】\n$a와 $b의 최대공약수는 $g, 최소공배수는 $l.\n'
            '곱 $g×$l=${g * l}. 검산: 두 수의 곱 ${a * b}와 같습니다.',
      );
    }
    if (kind == 1) {
      // 약수의 개수: 2^2 * 3 = 12 → (2+1)(1+1)=6
      final exp = 2 + _r.nextInt(3);
      final n = math.pow(2, exp).toInt() * 3;
      final cnt = (exp + 1) * 2;
      return _mc(
        '자연수 $n을 소인수분해하면 2${mmSup(exp)}×3이다. 약수의 개수는?',
        ['$cnt', '${exp + 3}', '${n ~/ 2}', '${exp * 3}'],
        0,
        '【요약】\nn=pᵃqᵇ이면 약수의 개수 (a+1)(b+1)',
        '【풀이】\n2의 지수 $exp, 3의 지수 1.\n($exp+1)×(1+1)=$cnt.',
      );
    }
    final a = 8 + _r.nextInt(10);
    final b = a + 2 + _r.nextInt(6);
    final g = _gcd(a, b);
    final coprime = (a ~/ g == 1 && b ~/ g == 1) || _gcd(a ~/ g, b ~/ g) == 1;
    return _mc(
      '$a와 $b를 최대공약수로 나누면 서로소인가?',
      [coprime ? '서로소이다' : '서로소가 아니다', '항상 아니다', '최대공약수가 0이다', '약수가 없다'],
      0,
      '【요약】\n두 수÷최대공약수 가 서로소이면 검산 끝',
      '【풀이】\n최대공약수 $g. $a÷$g=${a ~/ g}, $b÷$g=${b ~/ g}.\n'
          '남은 두 수의 최대공약수가 1이면 서로소입니다.',
    );
  }

  MathProblem _num02() {
    final a = -9 + _r.nextInt(8);
    final b = 2 + _r.nextInt(8);
    final ans = (a.abs() - b).abs();
    return _mc(
      '| |$a| − $b | 의 값은?',
      ['$ans', '${a.abs() - b}', '${(a - b).abs()}', '${a.abs() + b}'],
      0,
      '【요약】\n절댓값은 0에서의 거리. 안쪽부터 벗긴다',
      '【풀이】\n|$a|=${a.abs()}. ${a.abs()}−$b=${a.abs() - b}.\n'
          '다시 절댓값 |${a.abs() - b}|=$ans.',
    );
  }

  MathProblem _num03() {
    // 0.333... = 1/3 type
    final n = 1 + _r.nextInt(4);
    final denom = 9;
    return _mc(
      '순환소수 0.${n.toString() * 3}… 을 분수로 나타내면?',
      ['$n/$denom', '$n/10', '$n/99', '1/$n'],
      0,
      '【요약】\n한 자리 순환소수는 그 숫자를 9로 나눈 분수',
      '【풀이】\n0.$n$n$n… = $n/9. 순환소수는 유리수입니다.',
    );
  }

  MathProblem _num04() {
    final k = 2 + _r.nextInt(5);
    final inside = k * k * 2;
    return _mc(
      '√$inside 을 간단히 하면?',
      ['$k√2', '${k * 2}', '√$inside', '$k√$inside'],
      0,
      '【요약】\n완전제곱수를 근호 밖으로',
      '【풀이】\n$inside=${k * k}×2 이므로 √$inside=$k√2.\n동류항인지 본 뒤에만 더합니다.',
    );
  }

  MathProblem _eq01() {
    final a = 2 + _r.nextInt(3);
    return _mc(
      '부등식 −$a x > ${a * 3} 을 풀면?',
      ['x < −3', 'x > −3', 'x < 3', 'x > 3'],
      0,
      '【요약】\n양변을 음수로 나누면 부등호가 바뀐다',
      '【풀이】\n양변을 −$a 로 나눕니다. 음수이므로 기호가 뒤집혀 x < −3.',
    );
  }

  MathProblem _eq02() {
    // (x-2)(x-3)=0
    final p = 2 + _r.nextInt(4);
    final q = p + 1 + _r.nextInt(3);
    final b = p + q;
    final c = p * q;
    return _mc(
      '이차방정식 x² − ${b}x + $c = 0 의 두 근의 합은?',
      ['$b', '$c', '${b + c}', '${p - q}'],
      0,
      '【요약】\n두 근의 합 = −(x의 계수)/최고차계수',
      '【풀이】\nx² − ${b}x + $c = (x−$p)(x−$q)=0.\n'
          '두 근 $p, $q의 합 $b. 곱은 $c입니다. 판별식은 양수입니다.',
    );
  }

  MathProblem _fn01() {
    final a = 2 + _r.nextInt(4);
    return _mc(
      'y=$a x 가 나타내는 정비례에서 x=3일 때 y의 값은?',
      ['${a * 3}', '${a + 3}', '${a * a}', '3'],
      0,
      '【요약】\n정비례 y=ax (a≠0). x에 비례하여 y가 변한다',
      '【풀이】\ny=$a×3=${a * 3}. 그래프는 원점을 지나는 직선입니다.\n반비례는 y=a/x입니다.',
    );
  }

  MathProblem _fn02() {
    final a = 1 + _r.nextInt(4);
    final b = 1 + _r.nextInt(5);
    return _mc(
      '일차함수 y=${a}x+$b 의 y절편은?',
      ['$b', '$a', '${-b}', '${a + b}'],
      0,
      '【요약】\ny=ax+b 에서 b가 y절편, a가 기울기',
      '【풀이】\nx=0을 넣으면 y=$b. 함숫값의 범위는 이 직선이 닿는 y의 범위입니다. 중등에서는 치역이라고 하지 않습니다.',
    );
  }

  MathProblem _fn03() {
    return _mc(
      '이차함수 y=x²−4x+3 의 꼭짓점의 x좌표는?',
      ['2', '3', '−2', '4'],
      0,
      '【요약】\n축 x=−b/(2a)',
      '【풀이】\na=1, b=−4. −(−4)/(2·1)=2.\n꼭짓점의 y가 최솟값입니다. 함숫값의 범위를 물을 때 이 값을 씁니다.',
    );
  }

  MathProblem _geo01() {
    return _mc(
      '두 직선이 한 점에서 만날 때, 마주 보는 두 각을 무엇이라 하는가?',
      ['맞꼭지각', '동위각', '엇각', '평각'],
      0,
      '【요약】\n맞꼭지각의 크기는 같다',
      '【풀이】\n마주 보면 맞꼭지각, 평행선에서 같은 자리에 있으면 동위각, 엇갈리면 엇각입니다.',
    );
  }

  MathProblem _geo02() {
    return _mc(
      '정육각형의 한 내각의 크기는?',
      ['120°', '108°', '135°', '90°'],
      0,
      '【요약】\n정n각형의 한 내각 = 180°×(n−2)/n',
      '【풀이】\nn=6. 180×4/6=120°. 내각의 합은 720°입니다.\n정다면체는 면이 모두 합동인 정다각형인 입체입니다.',
    );
  }

  MathProblem _geo03() {
    return _mc(
      '삼각형의 외심은 어느 선의 교점인가?',
      ['세 변의 수직이등분선', '세 각의 이등분선', '세 중선', '세 수선'],
      0,
      '【요약】\n외심 → 수직이등분선, 내심 → 각의 이등분선',
      '【풀이】\n외심에서 세 꼭짓점까지의 거리가 같습니다. 내심에서 세 변까지의 거리가 같습니다.',
    );
  }

  MathProblem _geo04() {
    return _mc(
      '평행사변형에서 항상 옳은 것은?',
      ['두 쌍의 대변이 각각 평행하다', '네 각이 모두 직각이다', '네 변이 모두 같다', '대각선이 수직이다'],
      0,
      '【요약】\n정의: 두 쌍의 대변이 평행',
      '【풀이】\n네 각이 직각이면 직사각형, 네 변이 같으면 마름모입니다. 평행사변형의 기본 성질만 고릅니다.',
    );
  }

  MathProblem _geo05() {
    return _mc(
      '닮음비가 2:3인 두 삼각형의 넓이비는?',
      ['4:9', '2:3', '8:27', '1:1'],
      0,
      '【요약】\n넓이비는 닮음비의 제곱',
      '【풀이】\n2²:3²=4:9. 피타고라스 정리는 직각삼각형에서 a²+b²=c²입니다.',
    );
  }

  MathProblem _geo06() {
    return _mc(
      'sin 30° 의 값은?',
      ['1/2', '√2/2', '√3/2', '1'],
      0,
      '【요약】\nsinθ=높이/빗변. 특수각 30°, 45°, 60°',
      '【풀이】\n30°에서 높이가 빗변의 절반입니다. 라디안은 고등에서 다룹니다.',
    );
  }

  MathProblem _geo07() {
    return _mc(
      '한 호에 대한 원주각은 그 호에 대한 중심각의 얼마인가?',
      ['1/2', '2배', '같다', '1/3'],
      0,
      '【요약】\n원주각 = 중심각의 절반',
      '【풀이】\n같은 호를 보면 원주각은 모두 같습니다. 접선은 그 접점을 지나는 반지름에 수직입니다.',
    );
  }

  MathProblem _st01() {
    return _mc(
      '도수 10, 전체 50일 때 상대도수는?',
      ['0.2', '5', '10', '40'],
      0,
      '【요약】\n상대도수 = 도수 ÷ 전체',
      '【풀이】\n10÷50=0.2. 히스토그램은 도수를 막대 높이로, 도수분포다각형은 막대 위 중점을 이은 선입니다.',
    );
  }

  MathProblem _st02() {
    return _mc(
      '주사위를 한 번 던질 때 짝수가 나올 확률은?',
      ['1/2', '1/6', '1/3', '2/3'],
      0,
      '【요약】\n확률 = 그 경우의 수 / 모든 경우의 수',
      '【풀이】\n모든 경우 6, 짝수 2·4·6 세 가지. 3/6=1/2. 순열 기호는 쓰지 않습니다.',
    );
  }

  MathProblem _st03() {
    return _mc(
      '자료 2, 4, 6, 8의 평균은?',
      ['5', '4', '6', '8'],
      0,
      '【요약】\n평균 = 합 ÷ 개수',
      '【풀이】\n합 20, 개수 4, 평균 5. 흩어진 정도는 분산·표준편차로 봅니다.',
    );
  }
}
