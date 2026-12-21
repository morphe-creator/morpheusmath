/// 초4 1학기: 큰 수 · 각도 · 곱셈과 나눗셈 · 평면도형의 이동 · 막대그래프 · 규칙과 관계.
///
/// 근거: 경기도교육청 2025 초4 1학기 수업·평가계획 예시(단원 순서와 성취기준 연결표),
/// 별책 8 3~4학년군 성취기준. 단원 안 트리 순서는 근거 자료에 없어 성취기준 문장 순서와
/// 기존 레벨(E-NUM-01, E-ANG-01~04, E-GEO-03·16, E-DATA-03, E-PAT-02, E-EX-01)에 맞춘 앱 설계다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade3_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = kCompute;

// ─────────────────────────────────────────────────────────────
// 1. 큰 수
// ─────────────────────────────────────────────────────────────

const List<String> _placeNames = ['일', '십', '백', '천', '만', '십만', '백만', '천만', '억', '십억', '백억', '천억', '조'];

/// 큰 수를 「3억 2000만 15」처럼 만·억·조 단위로 읽기 쉽게 쓴다.
String bigKo(int n) {
  if (n == 0) return '0';
  final parts = <String>[];
  const units = ['', '만', '억', '조'];
  var k = 0;
  var v = n;
  while (v > 0) {
    final chunk = v % 10000;
    if (chunk > 0) parts.insert(0, '$chunk${units[k]}');
    v ~/= 10000;
    k++;
  }
  return parts.join(' ');
}

final ElemTree _g4Man = conceptTree(
  id: '초4-큰수-01',
  title: '만과 다섯 자리 수',
  codes: const ['4수01-01'],
  summary: '10000(만)을 알고, 다섯 자리 수의 자릿값을 읽어요.',
  legacy: const ['E-NUM-01'],
  intro: introScreen('1000원짜리 지폐 10장은 얼마일까요?', figure: const ElemPlaceValueFigure(thousands: 10)),
  teach: [
    talk('만', '1000이 10개면요?', '10000이에요. 만 또는 일만이라고 읽어요. 9999보다 1 큰 수예요.'),
    talk('다섯 자리 수', '34528은 어떻게 읽어요?', '삼만 사천오백이십팔이에요. 3은 만의 자리 숫자로 30000을 나타내요.',
        figure: const ElemTableFigure(['만', '천', '백', '십', '일'], [
          ['3', '4', '5', '2', '8'],
        ])),
  ],
  core: coreScreen('10000 = 1000 × 10 = 9999 + 1', '같은 숫자라도 자리에 따라 나타내는 값이 달라요.'),
  check: checkScreen('52819에서 5가 나타내는 값은?', const ['5000', '50000', '500'], 1, '만의 자리 숫자라 50000이에요.'),
  stages: [
    stage('초4-큰수-01', 'compute', _c, '만 · 다섯 자리 수', 9, 'E4-NUM-01-C', (r, i) {
      final n = rnd(r, 10001, 99999);
      final p = rnd(r, 0, 4);
      final pv = pow(10, p).toInt();
      final d = (n ~/ pv) % 10;
      final a = rnd(r, 1, 9), b = rnd(r, 0, 9), c = rnd(r, 0, 9);
      return switch (i % 4) {
        0 => numQ('${eulReul(n)} 자리별로 보면 ${_placeNames[p]}의 자리 숫자는?', d, '${_placeNames[p]}의 자리 숫자는 ${yeyo('$d')}.'),
        1 => numQ('$n에서 ${_placeNames[p]}의 자리 숫자가 나타내는 값은?', d * pv, '${times(d, pv)} = ${d * pv}'),
        2 => numQ('10000이 $a개, 1000이 $b개, 10이 $c개인 수는?', a * 10000 + b * 1000 + c * 10, '${a * 10000} + ${b * 1000} + ${c * 10}'),
        _ => () {
            final x = pick<int>(r, const [1, 10, 100, 1000]) * a;
            return numQ('10000은 ${10000 - x}보다 몇 큰 수일까요?', x, '${minus(10000, 10000 - x)} = $x');
          }(),
      };
    }),
  ],
);

final ElemTree _g4Eok = conceptTree(
  id: '초4-큰수-02',
  title: '억과 조',
  codes: const ['4수01-01'],
  summary: '1000만이 10개인 억, 1000억이 10개인 조를 알고 큰 수를 읽어요.',
  legacy: const ['E-NUM-01'],
  intro: introScreen('우리나라 인구는 약 5000만 명, 지구에서 태양까지는 약 1억 5000만 km예요.'),
  teach: [
    talk('억', '1000만이 10개면요?', '1억이에요. 100000000, 0이 8개예요.'),
    talk('조', '1000억이 10개면요?', '1조예요. 0이 12개예요.'),
    talk('네 자리씩 끊어 읽기', '325000000은요?', '뒤에서부터 네 자리씩 끊으면 3억 2500만, 삼억 이천오백만이에요.',
        figure: const ElemTableFigure(['억', '천만', '백만', '십만', '만'], [
          ['3', '2', '5', '0', '0'],
        ])),
  ],
  core: coreScreen('만 → 억 → 조: 네 자리마다 새 단위', '1억 = 1000만 × 10, 1조 = 1000억 × 10'),
  check: checkScreen('1억은 0이 몇 개?', const ['6', '8', '12'], 1, '100000000, 0이 8개예요.'),
  stages: [
    stage('초4-큰수-02', 'compute', _c, '억과 조', 9, 'E4-NUM-02-C', (r, i) {
      final a = rnd(r, 1, 9999), b = rnd(r, 1, 9999), u = pick(r, const [('만', 4), ('억', 8), ('조', 12)]);
      final p = rnd(r, 4, 12);
      return switch (i % 5) {
        0 => numQ('${eulReul('$a${u.$1}')} 수로 쓰면 $a 뒤에 0이 몇 개 붙을까요?', u.$2, '1${u.$1} = 1 뒤에 0이 ${u.$2}개, $a${u.$1}도 $a 뒤에 0이 ${yeyo('${u.$2}개')}.'),
        1 => numQ('$a억 $b만은 □만', a * 10000 + b, '$a억 = ${a * 10000}만, 더하면 ${a * 10000 + b}만'),
        2 => pickWord(r, '1 뒤에 0이 $p개 있는 수에서 1은 어느 자리 숫자일까요?', _placeNames[p], _placeNames.sublist(4),
            '0이 $p개면 ${_placeNames[p]}의 자리예요.'),
        3 => numQ('$a만의 10배는 □만', a * 10, '$a만 × 10 = ${a * 10}만'),
        _ => numQ('$a조 $b억은 □억', a * 10000 + b, '$a조 = ${a * 10000}억'),
      };
    }),
  ],
);

final ElemTree _g4BigCompare = conceptTree(
  id: '초4-큰수-03',
  title: '뛰어 세기와 큰 수의 크기 비교',
  codes: const ['4수01-02'],
  summary: '만, 십만, 억 단위로 뛰어 세고, 자릿수와 높은 자리부터 크기를 비교해요.',
  legacy: const ['E-NUM-06'],
  intro: introScreen('저금통에 매달 10만 원씩 모으면 어떻게 늘어날까요?'),
  teach: [
    talk('뛰어 세기', '35만에서 10만씩 뛰어 세면요?', '35만, 45만, 55만… 십만의 자리 숫자가 1씩 커져요.'),
    talk('크기 비교', '987654와 1023456은요?', '자릿수가 많은 1023456이 커요. 자릿수가 같으면 가장 높은 자리부터 비교해요.'),
  ],
  core: coreScreen('자릿수가 다르면 자릿수가 많은 쪽이 커요.', '자릿수가 같으면 높은 자리부터 차례로 비교해요.'),
  check: checkScreen('더 큰 수는?', const ['3억 2000만', '3억 1999만'], 0, '천만의 자리 2 > 1이에요.'),
  stages: [
    stage('초4-큰수-03', 'compute', _c, '뛰어 세기 · 비교', 9, 'E4-NUM-03-C', (r, i) {
      final start = rnd(r, 11, 89), step = pick<int>(r, const [1, 10, 100, 1000]), k = rnd(r, 2, 5);
      final u = pick(r, const ['만', '억']);
      final a = rnd(r, 1000, 9999), b0 = rnd(r, 1000, 9999);
      final b = b0 == a ? a + 1 : b0;
      return switch (i % 3) {
        0 => numQ('$start$u에서 $step$u씩 $k번 뛰어 세면 □$u', start + step * k, '$start + ${times(step, k)} = ${start + step * k}'),
        1 => numQ('${start + step * k}$u에서 거꾸로 $step$u씩 $k번 뛰어 세면 □$u', start, '${start + step * k} − ${times(step, k)} = $start'),
        _ => choiceQ(r, '더 큰 수는?', '${max(a, b)}$u ${min(a, b)}', ['${min(a, b)}$u ${max(a, b)}'],
            '높은 자리($u 앞부분)부터 비교해요.', count: 2),
      };
    }),
  ],
);

final ElemTree _g4BigApplied = appliedTree(
  id: '초4-큰수-응용',
  title: '큰 수 응용·심화',
  codes: const ['4수01-01', '4수01-02'],
  summary: '큰 수의 자릿값, 뛰어 세기 규칙, 수 카드로 수 만들기를 풀어요.',
  legacy: const ['E-NUM-01', 'E-NUM-06'],
  remember: '네 자리마다 만 → 억 → 조',
  core: '자리마다 10배씩 커져요.',
  typePrefix: 'E4-NUMX',
  titles: const ['□ 안의 수', '거꾸로 뛰어 세기', '수 카드로 수 만들기', '두 단계 문제', '시간 단축 도전'],
  blank: (r, i) {
    final a = rnd(r, 2, 99);
    return i.isEven
        ? numQ('10만이 □개이면 ${a}00만', a * 10, '${a}00만 = 10만 × ${a * 10}')
        : numQ('$a억은 1000만이 □개', a * 10, '1억 = 1000만 × 10, $a억 = 1000만 × ${a * 10}');
  },
  reverse: (r, i) {
    final start = rnd(r, 11, 80), step = pick<int>(r, const [10, 100, 1000]), k = rnd(r, 2, 6);
    return numQ('어떤 수에서 $step만씩 $k번 뛰어 세었더니 ${start + step * k}만이 되었어요. 어떤 수는 □만', start,
        '${start + step * k} − ${times(step, k)} = $start');
  },
  mix: (r, i) {
    final digits = <int>{};
    while (digits.length < 5) {
      digits.add(rnd(r, 0, 9));
    }
    final ds = digits.toList()..sort();
    final big = int.parse(ds.reversed.join());
    final firstNonZero = ds.firstWhere((d) => d > 0);
    final rest = [...ds]..remove(firstNonZero);
    final small = int.parse('$firstNonZero${rest.join()}');
    return i.isEven
        ? numQ('수 카드 ${eulReul(ds.join(', '))} 한 번씩 모두 써서 만들 수 있는 가장 큰 다섯 자리 수는?', big, '큰 숫자부터 차례로: $big')
        : numQ('수 카드 ${eulReul(ds.join(', '))} 한 번씩 모두 써서 만들 수 있는 가장 작은 다섯 자리 수는?', small, '0은 맨 앞에 올 수 없어요: $small');
  },
  twoStep: (r, i) {
    final a = rnd(r, 2, 9), b = rnd(r, 2, 9), c = rnd(r, 1, 9);
    return numQ('100만 원짜리 수표 $a장, 10만 원짜리 수표 $b장, 만 원짜리 지폐 $c장이 있어요. 모두 □만 원', a * 100 + b * 10 + c,
        '${a * 100} + ${b * 10} + $c = ${a * 100 + b * 10 + c}');
  },
  speed: (r, i) {
    final a = rnd(r, 1, 9999), b = rnd(r, 1, 9999);
    return numQ('$a억 $b만 = □만', a * 10000 + b, '${a * 10000 + b}만');
  },
  speedSeconds: 6,
);

final ElemUnit unitG4BigNum = ElemUnit(
  id: 'g4-bignum',
  grade: 4,
  term: 1,
  title: '큰 수',
  achievementCodes: const ['4수01-01', '4수01-02'],
  trees: [_g4Man, _g4Eok, _g4BigCompare],
  applied: _g4BigApplied,
);

// ─────────────────────────────────────────────────────────────
// 2. 각도
// ─────────────────────────────────────────────────────────────

final ElemTree _g4AngleMeasure = conceptTree(
  id: '초4-각도-01',
  title: '각의 크기와 각도의 합·차',
  codes: const ['4수03-24', '4수03-25'],
  summary: '직각을 크기가 같은 90개의 각으로 나눈 것 중 하나가 1°예요. 각도를 어림하고 더하고 빼요.',
  legacy: const ['E-ANG-01', 'E-ANG-02', 'E-ANG-03'],
  intro: introScreen('부채를 펼친 정도처럼 각의 크기도 잴 수 있어요.', figure: const ElemAngleFigure(60, showValue: true)),
  teach: [
    talk('1도', '각의 크기 단위는요?', '직각을 똑같이 90으로 나눈 하나가 1도(1°)예요. 직각은 90°예요.', figure: const ElemAngleFigure(90, showValue: true)),
    talk('예각과 둔각', '0°와 90° 사이, 90°와 180° 사이는요?', '0°보다 크고 직각보다 작으면 예각, 직각보다 크고 180°보다 작으면 둔각이에요.',
        figure: const ElemAngleFigure(125, showValue: true)),
    talk('각도의 합과 차', '40° + 75°는요?', '자연수처럼 더해 115°예요. 뺄셈도 같아요.'),
  ],
  core: coreScreen('직각 = 90°, 일직선 = 180°, 한 바퀴 = 360°', '각도는 자연수처럼 더하고 빼요.'),
  check: checkScreen('130°는 어떤 각?', const ['예각', '직각', '둔각'], 2, '90°보다 크고 180°보다 작아 둔각이에요.'),
  stages: [
    stage('초4-각도-01', 'compute', _c, '각도 읽기 · 합과 차', 8, 'E4-ANG-01-C', (r, i) {
      final a = rnd(r, 2, 17) * 5, b = rnd(r, 2, 17) * 5;
      final deg = rnd(r, 2, 34) * 5;
      const names = ['예각', '직각', '둔각'];
      final kind = deg < 90 ? 0 : (deg == 90 ? 1 : 2);
      String calculation(int x, int y, bool subtract) {
        final tens = y ~/ 10 * 10, ones = y % 10;
        final sign = subtract ? kMinus : '+';
        final expression = tens != 0 && ones != 0
            ? '$x° $sign $tens° $sign $ones°'
            : '$x° $sign $y°';
        return '$expression = ${subtract ? x - y : x + y}°';
      }
      return switch (i % 4) {
        0 => numQ('$a° + $b° = □°', a + b, calculation(a, b, false)),
        1 => numQ('${max(a, b) + 90}° − ${min(a, b)}° = □°', max(a, b) + 90 - min(a, b), calculation(max(a, b) + 90, min(a, b), true)),
        2 => pickWord(r, '$deg°는 어떤 각일까요?', names[kind], names, '${kind == 0 ? '90°보다 작아' : (kind == 1 ? '90°라서' : '90°보다 커')} ${yeyo(names[kind])}.',
            figure: ElemAngleFigure(deg, showValue: true)),
        _ => numQ('일직선(180°)에서 $deg°를 빼면 □°', 180 - deg, calculation(180, deg, true), figure: ElemAngleFigure(180 - deg, showValue: false)),
      };
    }),
  ],
);

final ElemTree _g4AngleSum = conceptTree(
  id: '초4-각도-02',
  title: '삼각형과 사각형의 각의 합',
  codes: const ['4수03-25'],
  summary: '삼각형의 세 각의 합은 180°, 사각형의 네 각의 합은 360°임을 이용해요.',
  legacy: const ['E-ANG-04', 'E-GEO-03'],
  intro: introScreen('삼각형의 세 각을 잘라 한 점에 모으면 일직선이 돼요.', figure: const ElemPolyFigure(kAcuteTriPts)),
  teach: [
    talk('삼각형', '세 각을 모으면요?', '일직선, 180°가 돼요. 두 각을 알면 나머지 한 각은 180°에서 빼요.',
        figure: const ElemPolyFigure(kAcuteTriPts, vertexLabels: ['60°', '50°', '?'])),
    talk('사각형', '사각형은요?', '대각선으로 삼각형 2개로 나누면 180° × 2 = 360°예요.',
        figure: const ElemPolyFigure(kTrapPts, extra: [((0.25, 0.1), (1, 0.9))])),
  ],
  core: coreScreen('삼각형의 세 각의 합 = 180°, 사각형의 네 각의 합 = 360°', '모르는 각 = 합 − 아는 각들'),
  check: checkScreen('두 각이 70°, 60°인 삼각형의 나머지 각은?', const ['40°', '50°', '60°'], 1, '180 − 70 − 60 = 50°예요.'),
  stages: [
    stage('초4-각도-02', 'compute', _c, '모르는 각 구하기', 10, 'E4-ANG-02-C', (r, i) {
      if (i.isEven) {
        final a = rnd(r, 4, 16) * 5, b = rnd(r, 4, 32 - a ~/ 5) * 5;
        final c = 180 - a - b;
        return numQ('삼각형의 두 각이 $a°, $b°예요. 나머지 한 각은 몇 도일까요?', c, '180 − $a − $b = $c',
            figure: ElemPolyFigure(kAcuteTriPts, vertexLabels: ['$a°', '$b°', '?']));
      }
      final a = rnd(r, 12, 26) * 5, b = rnd(r, 12, 26) * 5;
      final c = rnd(r, max(8, (185 - a - b + 4) ~/ 5), min(30, (335 - a - b) ~/ 5)) * 5;
      final d = 360 - a - b - c;
      return numQ('사각형의 세 각이 $a°, $b°, $c°예요. 나머지 한 각은 몇 도일까요?', d, '360 − $a − $b − $c = $d',
          figure: ElemPolyFigure(kTrapPts, vertexLabels: ['$a°', '$b°', '$c°', '?']));
    }),
  ],
);

final ElemTree _g4AngleApplied = appliedTree(
  id: '초4-각도-응용',
  title: '각도 응용·심화',
  codes: const ['4수03-24', '4수03-25'],
  summary: '시계 바늘, 일직선, 삼각자 각도를 이용해 각을 구해요.',
  legacy: const ['E-ANG-04'],
  remember: '일직선 180°, 삼각형 180°, 사각형 360°',
  core: '시계에서 숫자 한 칸은 30°예요.',
  typePrefix: 'E4-ANGX',
  titles: const ['□ 안의 각도', '거꾸로 생각하기', '시계 바늘의 각', '두 단계 문제', '시간 단축 도전'],
  blank: (r, i) {
    final a = rnd(r, 2, 34) * 5;
    return i.isEven ? numQ('□° + $a° = 180°', 180 - a, '180 − $a = ${180 - a}') : numQ('$a° + □° = 360°', 360 - a, '360 − $a = ${360 - a}');
  },
  reverse: (r, i) {
    final a = rnd(r, 10, 170);
    return numQ('어떤 각에 ${eulReul('$a°')} 더했더니 일직선이 되었어요. 어떤 각은 몇 도일까요?', 180 - a, '180 − $a = ${180 - a}');
  },
  mix: (r, i) {
    if (i % 3 == 1) {
      final m = rnd(r, 1, 59);
      return numQ('$m분 동안 시계의 긴바늘은 몇 도 돌까요?', 6 * m, '1분에 6°씩, ${times(6, m)} = ${6 * m}');
    }
    if (i % 3 == 2) {
      final n = rnd(r, 1, 12);
      return numQ('$n시간 동안 시계의 짧은바늘은 몇 도 돌까요?', 30 * n, '1시간에 30°씩, ${times(30, n)} = ${30 * n}');
    }
    final h = rnd(r, 1, 11);
    final gap = min(h, 12 - h) * 30;
    return numQ('$h시 정각에 시계의 긴바늘과 짧은바늘이 이루는 작은 쪽의 각은 몇 도일까요?', gap, '숫자 ${min(h, 12 - h)}칸 × 30° = $gap°',
        figure: ElemClockFigure(h, 0));
  },
  twoStep: (r, i) {
    final a = rnd(r, 4, 16) * 5, b = rnd(r, 4, 32 - a ~/ 5) * 5;
    final c = 180 - a - b;
    return numQ('삼각형의 두 각이 $a°, $b°예요. 나머지 한 각의 바깥쪽(일직선 위) 각은 몇 도일까요?', 180 - c, '나머지 각 $c°, 180 − $c = ${180 - c}');
  },
  speed: (r, i) {
    final a = rnd(r, 2, 17) * 5, b = rnd(r, 2, 17) * 5;
    return numQ('$a° + $b° = □°', a + b, '${a + b}°');
  },
  speedSeconds: 4,
);

final ElemUnit unitG4Angle = ElemUnit(
  id: 'g4-angle',
  grade: 4,
  term: 1,
  title: '각도',
  achievementCodes: const ['4수03-02', '4수03-24', '4수03-25'],
  trees: [_g4AngleMeasure, _g4AngleSum],
  applied: _g4AngleApplied,
);

// ─────────────────────────────────────────────────────────────
// 3. 곱셈과 나눗셈
// ─────────────────────────────────────────────────────────────

final ElemTree _g4Mul = conceptTree(
  id: '초4-곱나-01',
  title: '(세 자리 수) × (두 자리 수)',
  codes: const ['4수01-04', '4수01-08'],
  summary: '곱하는 수를 일의 자리와 십의 자리로 나누어 곱한 다음 더해요.',
  legacy: const ['E-MUL-10'],
  intro: introScreen('한 개에 325원인 지우개 24개는 얼마일까요?'),
  teach: [
    talk('(몇백) × (몇십)', '300 × 20은요?', '3 × 2 = 6에 0 세 개, 6000이에요.'),
    talk('(세 자리) × (두 자리)', '325 × 24는요?', '325 × 4 = 1300, 325 × 20 = 6500. 더하면 7800이에요.',
        why: '24 = 20 + 4로 나누어 곱했어요.'),
  ],
  core: coreScreen('■ × ▲● = ■ × ● + ■ × ▲0', '어림: 325 × 24 ≈ 300 × 20 = 6000보다 커요.'),
  check: checkScreen('200 × 30 = ?', const ['600', '6000', '60000'], 1, '2 × 3 = 6에 0 세 개, 6000이에요.'),
  stages: [
    stage('초4-곱나-01', 'tens', _c, '(몇백) × (몇십)', 6, 'E4-MUL-01-T', (r, i) {
      final a = rnd(r, 1, 9), b = rnd(r, 1, 9), c = rnd(r, 101, 999);
      return i.isEven
          ? numQ('${times(a * 100, b * 10)} = □', a * b * 1000, '${times(a, b)} = ${a * b}에 0 세 개')
          : numQ('${times(c, b * 10)} = □', c * b * 10, '${times(c, b)} = ${c * b}에 0 하나');
    }),
    stage('초4-곱나-01', 'compute', _c, '(세 자리) × (두 자리)', 20, 'E4-MUL-01-C', (r, i) {
      final a = rnd(r, 101, 999), b = rnd(r, 11, 99);
      return numQ('${times(a, b)} = □', a * b,
          '${times(a, b % 10)} = ${a * (b % 10)}, ${times(a, b ~/ 10 * 10)} = ${a * (b ~/ 10 * 10)}, 합 ${a * b}');
    }),
    ...upperWordStages('초4-곱나-01', 'E4-MUL-01', (r, i) => mulWord(r, i, rnd(r, 105, 650), rnd(r, 12, 45)), base: 16),
  ],
);

WordSpec divWord2(Random r, int i) {
  final b = rnd(r, 12, 45), q = rnd(r, 3, 25), rem = i % 4 == 3 ? rnd(r, 1, b - 1) : 0;
  final n = b * q + rem;
  final t = pick(r, const [('귤', '개', '상자'), ('학생', '명', '모둠'), ('색종이', '장', '묶음'), ('물', 'L', '통')]);
  return WordSpec(
    prompt: rem == 0
        ? '${t.$1} ${eulReul('$n${t.$2}')} 한 ${t.$3}에 $b${t.$2}씩 나누면 몇 ${iGa(t.$3)} 될까요?'
        : '${t.$1} ${eulReul('$n${t.$2}')} 한 ${t.$3}에 $b${t.$2}씩 나누면 몇 ${iGa(t.$3)} 되고, 남는 것은 몇 ${t.$2}일까요? (남는 수만 쓰세요)',
    answer: rem == 0 ? '$q' : '$rem',
    explanation: '${divide(n, b)} = ${rem == 0 ? '$q' : '$q … $rem'}',
    expr: divide(n, b),
    wrongExprs: [times(n, b), minus(n, b), divide(b, n % 10 == 0 ? 2 : n % 10)],
    figure: ElemTableFigure(['전체', '한 ${t.$3}에'], [
      ['$n${t.$2}', '$b${t.$2}'],
    ]),
    hint: '몫은 어림해서 정하고, 나머지는 나누는 수보다 작게.',
  );
}

final ElemTree _g4Div = conceptTree(
  id: '초4-곱나-02',
  title: '(세 자리 수) ÷ (두 자리 수)',
  codes: const ['4수01-05', '4수01-06', '4수01-07'],
  summary: '몫을 어림해 정하고, 나머지가 나누는 수보다 작은지 확인해요.',
  legacy: const ['div_10', 'E-DIV-10'],
  intro: introScreen('사탕 420개를 35명에게 똑같이 나누면 몇 개씩일까요?'),
  teach: [
    talk('(몇백몇십) ÷ (몇십)', '240 ÷ 30은요?', '24 ÷ 3 = 8, 몫은 8이에요.'),
    talk('몫 어림하기', '420 ÷ 35는요?', '35 × 10 = 350, 35 × 12 = 420. 몫은 12예요.', why: '나누는 수에 어림한 몫을 곱해 보며 맞춰요.'),
    talk('나머지', '200 ÷ 23은요?', '23 × 8 = 184, 200 − 184 = 16. 200 ÷ 23 = 8 … 16이에요.'),
  ],
  core: coreScreen('나누는 수 × 몫 + 나머지 = 나누어지는 수', '나머지 < 나누는 수'),
  check: checkScreen('360 ÷ 40 = ?', const ['8', '9', '90'], 1, '36 ÷ 4 = 9예요.'),
  stages: [
    stage('초4-곱나-02', 'compute', _c, '(세 자리) ÷ (두 자리)', 20, 'E4-DIV-01-C', (r, i) {
      final b = rnd(r, 11, 59), q = rnd(r, 2, 999 ~/ b), rem = i % 3 == 1 ? rnd(r, 1, b - 1) : 0;
      final n = b * q + rem;
      if (n > 999) return numQ('${divide(b * q, b)} = □', q, '${times(b, q)} = ${b * q}');
      return switch (i % 3) {
        0 => numQ('${divide(n, b)} = □', q, '검산: ${times(b, q)} = $n'),
        1 => numQ('${divide(n, b)}의 나머지는?', rem, '${times(b, q)} = ${b * q}, ${minus(n, b * q)} = $rem'),
        _ => () {
            final x = rnd(r, 2, 9), y = rnd(r, 2, 9);
            return numQ('${divide(x * y * 10, x * 10)} = □', y, '${divide(x * y, x)} = $y');
          }(),
      };
    }),
    ...upperWordStages('초4-곱나-02', 'E4-DIV-01', divWord2, base: 16),
  ],
);

final ElemTree _g4MulDivApplied = appliedTree(
  id: '초4-곱나-응용',
  title: '곱셈과 나눗셈 응용·심화',
  codes: const ['4수01-04', '4수01-05', '4수01-06', '4수01-07', '4수01-08'],
  summary: '큰 수의 곱셈과 나눗셈을 어림하고, 나머지를 생각하는 생활 문제를 풀어요.',
  legacy: const ['E-MUL-10', 'E-DIV-10'],
  remember: '나누는 수 × 몫 + 나머지 = 나누어지는 수',
  core: '어림으로 답이 알맞은지 확인해요.',
  typePrefix: 'E4-MDX',
  titles: const ['□가 있는 식', '어떤 수 구하기', '나머지를 생각하는 문제', '두 단계 문장제', '시간 단축 도전'],
  blank: (r, i) {
    final b = rnd(r, 12, 60), q = rnd(r, 3, 16);
    return i.isEven ? numQ('□ ÷ $b = $q', b * q, '${times(b, q)} = ${b * q}') : numQ('$b × □ = ${b * q}', q, '${divide(b * q, b)} = $q');
  },
  reverse: (r, i) {
    final b = rnd(r, 12, 40), q = rnd(r, 3, 20), rem = rnd(r, 1, b - 1);
    return numQ('어떤 수를 ${euro(b)} 나누었더니 몫이 $q, 나머지가 ${iGa(rem)} 되었어요. 어떤 수는?', b * q + rem, '${times(b, q)} + $rem = ${b * q + rem}');
  },
  mix: (r, i) {
    final b = rnd(r, 12, 45), q = rnd(r, 3, 20), rem = rnd(r, 1, b - 1);
    final n = b * q + rem;
    return i.isEven
        ? numQ('학생 $n명이 한 버스에 $b명씩 타요. 모두 타려면 버스는 적어도 몇 대 필요할까요?', q + 1, '${divide(n, b)} = $q … $rem, 남은 $rem명도 타야 해서 ${q + 1}대')
        : numQ('끈 ${n}cm를 ${b}cm씩 잘라 리본을 만들어요. 리본은 몇 개까지 만들 수 있을까요?', q, '${divide(n, b)} = $q … $rem');
  },
  twoStep: (r, i) {
    final k = rnd(r, 2, 6), a = rnd(r, 30, 120) * k, b = rnd(r, 12, 30);
    return i.isEven
        ? numQ('한 권에 $a원인 공책 $b권 값을 $k명이 똑같이 나누어 내요. 한 명이 몇 원씩 낼까요?', a * b ~/ k,
            '${times(a, b)} = ${a * b}, ${divide(a * b, k)} = ${a * b ~/ k}')
        : numQ('공장에서 하루에 장난감을 $a개씩 만들어요. $b일 동안 만든 장난감을 한 상자에 $k개씩 담으면 몇 상자일까요?', a * b ~/ k,
            '${times(a, b)} = ${a * b}, ${divide(a * b, k)} = ${a * b ~/ k}');
  },
  speed: (r, i) {
    final a = rnd(r, 2, 9) * 100, b = rnd(r, 2, 9) * 10;
    return i.isEven ? numQ('${times(a, b)} = □', a * b, '${a * b}') : numQ('${divide(a * b, b)} = □', a, '$a');
  },
  speedSeconds: 6,
);

final ElemUnit unitG4MulDiv = ElemUnit(
  id: 'g4-muldiv',
  grade: 4,
  term: 1,
  title: '곱셈과 나눗셈',
  achievementCodes: const ['4수01-04', '4수01-05', '4수01-06', '4수01-07', '4수01-08'],
  trees: [_g4Mul, _g4Div],
  applied: _g4MulDivApplied,
);

// ─────────────────────────────────────────────────────────────
// 4. 평면도형의 이동
// ─────────────────────────────────────────────────────────────

const List<(String, String)> kMoves = [
  ('slide', '밀기'),
  ('flipH', '오른쪽으로 뒤집기'),
  ('flipV', '아래쪽으로 뒤집기'),
  ('rot90', '시계 방향으로 90° 돌리기'),
  ('rot180', '시계 방향으로 180° 돌리기'),
  ('rot270', '시계 반대 방향으로 90° 돌리기'),
];

final ElemTree _g4PointMove = conceptTree(
  id: '초4-이동-01',
  title: '점의 이동',
  codes: const ['4수03-04'],
  summary: '점을 어느 방향으로 몇 칸 옮겼는지 말하고, 옮긴 위치를 찾아요.',
  legacy: const ['E-GEO-16'],
  intro: introScreen('보물 지도에서 오른쪽으로 3칸, 위로 2칸 가면 보물이 있어요.', figure: const ElemGridMoveFigure(6, 4, (1, 3), to: (4, 1))),
  teach: [
    talk('방향과 칸 수', '파란 점이 주황 점으로 가려면요?', '오른쪽으로 3칸, 위쪽으로 2칸 옮겨요.', figure: const ElemGridMoveFigure(6, 4, (1, 3), to: (4, 1))),
    talk('거꾸로', '주황 점에서 파란 점으로 돌아가려면요?', '왼쪽으로 3칸, 아래쪽으로 2칸이에요.'),
  ],
  core: coreScreen('방향(위·아래·왼쪽·오른쪽)과 칸 수로 말해요.', '거꾸로 가려면 방향을 반대로 해요.'),
  check: checkScreen('오른쪽으로 2칸 옮긴 다음 왼쪽으로 5칸 옮기면?', const ['왼쪽으로 3칸', '오른쪽으로 3칸', '왼쪽으로 7칸'], 0, '5 − 2 = 3, 왼쪽으로 3칸이에요.'),
  stages: [
    stage('초4-이동-01', 'compute', _c, '점 옮기기', 8, 'E4-MOV-01-C', (r, i) {
      final fx = rnd(r, 0, 7), fy = rnd(r, 0, 4);
      var tx = rnd(r, 0, 7), ty = rnd(r, 0, 4);
      if (tx == fx) tx = (fx + 3) % 8;
      if (ty == fy) ty = (fy + 2) % 5;
      final f = ElemGridMoveFigure(8, 5, (fx, fy), to: (tx, ty));
      final h = tx > fx ? '오른쪽' : '왼쪽';
      final v = ty < fy ? '위쪽' : '아래쪽';
      return i.isEven
          ? numQ('파란 점을 주황 점까지 옮겼어요. $h으로 몇 칸 옮겼을까요?', (tx - fx).abs(), '$h으로 ${(tx - fx).abs()}칸, $v으로 ${(ty - fy).abs()}칸이에요.', figure: f)
          : numQ('파란 점을 주황 점까지 옮겼어요. $v으로 몇 칸 옮겼을까요?', (ty - fy).abs(), '$h으로 ${(tx - fx).abs()}칸, $v으로 ${(ty - fy).abs()}칸이에요.', figure: f);
    }),
  ],
);

final ElemTree _g4ShapeMove = conceptTree(
  id: '초4-이동-02',
  title: '밀기, 뒤집기, 돌리기',
  codes: const ['4수03-05'],
  summary: '도형을 밀거나 뒤집거나 돌렸을 때의 모양을 알아요.',
  legacy: const ['E-GEO-16'],
  intro: introScreen('조각을 밀고, 뒤집고, 돌려서 무늬를 만들어 봐요.', figure: const ElemTileFigure('flipH')),
  teach: [
    talk('밀기', '도형을 밀면요?', '위치만 바뀌고 모양과 방향은 그대로예요.', figure: const ElemTileFigure('slide')),
    talk('뒤집기', '오른쪽으로 뒤집으면요?', '왼쪽과 오른쪽이 바뀌어요. 위쪽으로 뒤집으면 위와 아래가 바뀌어요.', figure: const ElemTileFigure('flipH')),
    talk('돌리기', '시계 방향으로 90° 돌리면요?', '위쪽이 오른쪽으로 가요. 시계 방향 90°를 4번 돌리면 처음과 같아요.', figure: const ElemTileFigure('rot90')),
  ],
  core: coreScreen('밀기: 그대로 · 뒤집기: 반대쪽 · 돌리기: 돌린 만큼', '같은 방향으로 2번 뒤집으면 처음 모양이에요.'),
  check: checkScreen('시계 방향으로 90°씩 몇 번 돌리면 처음 모양이 될까요?', const ['2번', '3번', '4번'], 2, '90° × 4 = 360°, 한 바퀴예요.'),
  stages: [
    stage('초4-이동-02', 'compute', _c, '어떻게 움직였을까?', 9, 'E4-MOV-02-C', (r, i) {
      final k = r.nextInt(kMoves.length);
      final names = [for (final m in kMoves) m.$2];
      final n = rnd(r, 2, 30);
      return switch (i % 3) {
        0 => pickWord(r, '왼쪽 조각을 어떻게 움직이면 오른쪽 조각이 될까요?', kMoves[k].$2, names,
            '${eunNeun(kMoves[k].$2)} 그림처럼 바뀌어요.', figure: ElemTileFigure(kMoves[k].$1), count: 3),
        // 그림 문제는 가짓수가 6개뿐이라 20·30문항에서 되풀이된다. 뒤집기 횟수 문제를 같은 보기 꼴로 섞는다.
        1 => pickWord(r, '오른쪽으로 $n번 뒤집은 모양은 어느 것과 같을까요?', n.isEven ? '처음 모양' : '오른쪽으로 1번 뒤집은 모양',
            const ['처음 모양', '오른쪽으로 1번 뒤집은 모양', '시계 방향으로 90° 돌린 모양'], n.isEven ? '2번 뒤집으면 제자리예요.' : '짝수 번은 제자리, 남는 1번만 생각해요.'),
        _ => numQ('시계 방향으로 90°씩 $n번 돌린 것은 시계 방향으로 몇 도 돌린 것과 같을까요? (360°보다 작게)', (90 * n) % 360,
            '${times(90, n)} = ${90 * n}°, 360°를 뺄 수 있는 만큼 빼면 ${(90 * n) % 360}°'),
      };
    }),
  ],
);

final ElemTree _g4MoveApplied = appliedTree(
  id: '초4-이동-응용',
  title: '평면도형의 이동 응용·심화',
  codes: const ['4수03-04', '4수03-05'],
  summary: '여러 번 옮기기, 뒤집고 돌리기를 이어서 생각해요.',
  legacy: const ['E-GEO-16'],
  remember: '같은 방향으로 2번 뒤집으면 제자리, 90°씩 4번 돌리면 제자리',
  core: '여러 번 움직인 결과는 한 번씩 차례로 생각해요.',
  figure: const ElemTileFigure('rot180'),
  typePrefix: 'E4-MOVX',
  titles: const ['몇 칸 옮겼을까', '거꾸로 생각하기', '여러 번 움직이기', '두 단계 문제', '시간 단축 도전'],
  blank: (r, i) {
    final a = rnd(r, 2, 9), b = rnd(r, 1, a - 1);
    return numQ('점을 오른쪽으로 $a칸 옮긴 다음 왼쪽으로 $b칸 옮겼어요. 처음보다 오른쪽으로 몇 칸 옮겨졌을까요?', a - b, '$a − $b = ${a - b}');
  },
  reverse: (r, i) {
    final x = rnd(r, 3, 12), y = rnd(r, 2, 9), a = rnd(r, 1, x - 1), b = rnd(r, 1, y - 1);
    return i.isEven
        ? numQ('어떤 점을 오른쪽으로 $a칸 옮겼더니 왼쪽에서 $x번째 칸에 왔어요. 처음에는 왼쪽에서 몇 번째 칸이었을까요?', x - a, '$x − $a = ${x - a}')
        : numQ('어떤 점을 아래쪽으로 $b칸 옮겼더니 위에서 $y번째 줄에 왔어요. 처음에는 위에서 몇 번째 줄이었을까요?', y - b, '$y − $b = ${y - b}');
  },
  mix: (r, i) {
    final n = rnd(r, 2, 30);
    return i.isEven
        ? pickWord(r, '오른쪽으로 $n번 뒤집은 모양은 어느 것과 같을까요?', n.isEven ? '처음 모양' : '오른쪽으로 1번 뒤집은 모양',
            const ['처음 모양', '오른쪽으로 1번 뒤집은 모양', '시계 방향으로 90° 돌린 모양'], n.isEven ? '2번 뒤집으면 제자리예요.' : '짝수 번은 제자리, 남는 1번만 생각해요.')
        : numQ('시계 반대 방향으로 90°씩 $n번 돌린 것은 시계 방향으로 몇 도 돌린 것과 같을까요? (360°보다 작게)', (360 * n - 90 * n) % 360,
            '시계 반대 방향 90°는 시계 방향 270°와 같아요.');
  },
  twoStep: (r, i) {
    final a = rnd(r, 1, 6), b = rnd(r, 1, 6), c = rnd(r, 1, 4), d = rnd(r, 1, 4);
    return numQ('점을 오른쪽으로 $a칸, 위로 $c칸 옮긴 다음 다시 오른쪽으로 $b칸, 위로 $d칸 옮겼어요. 모두 몇 칸 움직였을까요?', a + b + c + d,
        '오른쪽 ${a + b}칸, 위 ${c + d}칸, 모두 ${a + b + c + d}칸');
  },
  speed: (r, i) {
    if (i % 3 == 2) {
      // 그림 문제만으로는 가짓수가 6개뿐이라 20·30문항에서 되풀이된다. 뒤집기 횟수 문제를 섞는다.
      final n = rnd(r, 2, 30);
      return pickWord(r, '오른쪽으로 $n번 뒤집은 모양은 어느 것과 같을까요?', n.isEven ? '처음 모양' : '오른쪽으로 1번 뒤집은 모양',
          const ['처음 모양', '오른쪽으로 1번 뒤집은 모양', '시계 방향으로 90° 돌린 모양'], n.isEven ? '2번 뒤집으면 제자리예요.' : '짝수 번은 제자리, 남는 1번만 생각해요.');
    }
    final k = r.nextInt(kMoves.length);
    return pickWord(r, '어떻게 움직였을까요?', kMoves[k].$2, [for (final m in kMoves) m.$2], yeyo(kMoves[k].$2), figure: ElemTileFigure(kMoves[k].$1));
  },
  speedSeconds: 5,
);

final ElemUnit unitG4Move = ElemUnit(
  id: 'g4-move',
  grade: 4,
  term: 1,
  title: '평면도형의 이동',
  achievementCodes: const ['4수03-04', '4수03-05'],
  trees: [_g4PointMove, _g4ShapeMove],
  applied: _g4MoveApplied,
);

// ─────────────────────────────────────────────────────────────
// 5. 막대그래프
// ─────────────────────────────────────────────────────────────

const List<(List<String>, String)> _barTopics = [
  (['사과', '배', '포도', '귤'], '명'),
  (['축구', '야구', '농구', '배구'], '명'),
  (['봄', '여름', '가을', '겨울'], '명'),
  (['1반', '2반', '3반', '4반', '5반'], '권'),
  (['월', '화', '수', '목', '금'], '개'),
];

ElemBarGraphFigure barOf(Random r, {int step = 1}) {
  final (labels, unit) = pick(r, _barTopics);
  final vals = <int>[];
  while (vals.length < labels.length) {
    final v = rnd(r, 1, 12) * step;
    if (!vals.contains(v)) vals.add(v);
  }
  return ElemBarGraphFigure(labels, vals, step: step, unit: unit);
}

final ElemTree _g4Bar = conceptTree(
  id: '초4-막대-01',
  title: '막대그래프 읽기',
  codes: const ['4수04-01', '4수04-03'],
  summary: '눈금 한 칸의 크기를 확인하고 막대의 길이로 수량을 읽어요.',
  legacy: const ['E-DATA-03'],
  intro: introScreen('반 친구들이 좋아하는 과일을 막대그래프로 나타냈어요.', figure: const ElemBarGraphFigure(['사과', '배', '포도', '귤'], [6, 3, 8, 5], unit: '명')),
  teach: [
    talk('가로와 세로', '막대그래프에서 무엇을 봐요?', '가로는 종류, 세로 눈금은 수를 나타내요. 막대가 길수록 많아요.'),
    talk('눈금 한 칸', '눈금 한 칸이 2명이면요?', '막대가 4칸이면 8명이에요. 눈금 한 칸의 크기를 먼저 확인해요.',
        figure: const ElemBarGraphFigure(['봄', '여름', '가을', '겨울'], [8, 12, 6, 4], step: 2, unit: '명')),
  ],
  core: coreScreen('수량 = 칸 수 × 눈금 한 칸의 크기', '막대그래프는 많고 적음을 한눈에 비교하기 좋아요.'),
  check: checkScreen('눈금 한 칸이 5명이고 막대가 3칸이면?', const ['8명', '15명', '35명'], 1, '5 × 3 = 15명이에요.'),
  stages: [
    stage('초4-막대-01', 'compute', _c, '막대그래프 읽기', 10, 'E4-BAR-01-C', (r, i) {
      final f = barOf(r, step: pick(r, const [1, 2, 5, 10]));
      final k = r.nextInt(f.labels.length);
      final hi = f.values.reduce(max), lo = f.values.reduce(min);
      return switch (i % 4) {
        0 => numQ('${f.labels[k]}의 수는 얼마일까요?', f.values[k], '막대 ${f.values[k] ~/ f.step}칸 × ${f.step} = ${f.values[k]}', figure: f),
        1 => pickWord(r, '가장 많은 것은?', f.labels[f.values.indexOf(hi)], f.labels, '막대가 가장 긴 것을 찾아요.', figure: f, count: min(4, f.labels.length)),
        2 => numQ('가장 많은 것과 가장 적은 것의 차는?', hi - lo, '${minus(hi, lo)} = ${hi - lo}', figure: f),
        _ => numQ('모두 더하면 얼마일까요?', f.values.reduce((a, b) => a + b), f.values.join(' + '), figure: f),
      };
    }),
    stage('초4-막대-01', 'story', _c, '막대그래프로 근거 찾기', 29, 'E4-BAR-01-W', (r, i) {
      final tick = pick(r, const [2, 5, 10]);
      final a = rnd(r, 6, 10) * tick, b = rnd(r, 2, 5) * tick;
      final c = rnd(r, 2, 8) * tick, d = rnd(r, 3, 7) * tick;
      final f = ElemBarGraphFigure(const ['가 반', '나 반', '다 반', '라 반'], [a, b, c, d], step: tick, unit: '권');
      if (i % 3 == 0) {
        final x = rnd(r, 1, (a - b) ~/ 2);
        return numQ('학급별로 도서관에 기증한 책 수예요. 가 반에 적힌 책 가운데 $x권은 사실 나 반이 기증했어요. 기록을 바로잡으면 나 반의 책은 몇 권일까요?',
            b + x, '나 반 막대는 $b권이에요. 잘못 붙어 있던 $x권을 나 반으로 옮기므로 $b + $x = ${b + x}권이에요.', figure: f);
      }
      if (i % 3 == 1) {
        final goal = a + c + rnd(r, 2, 27);
        return numQ('학급별로 기증한 책 수예요. 가 반과 다 반의 책만 모아 $goal권을 보내기로 했어요. 두 반은 몇 권을 더 모아야 할까요?',
            goal - a - c, '필요한 막대는 가 반 $a권, 다 반 $c권이에요. 두 반을 더한 ${a + c}권을 목표 $goal권에서 빼요.', figure: f);
      }
      return numQ('학급별로 기증한 책 수예요. 가 반에서 나 반으로 옮기는 대신, 나 반이 책을 새로 모아 가 반과 같은 수를 만들려고 해요. 몇 권 더 모아야 할까요?',
          a - b, '가 반은 $a권, 나 반은 $b권이므로 $a − $b = ${a - b}권이에요. 가 반의 수가 줄지 않으므로 차를 반으로 나누지 않아요.', figure: f);
    }),
  ],
);

final ElemTree _g4BarApplied = appliedTree(
  id: '초4-막대-응용',
  title: '막대그래프 응용·심화',
  codes: const ['4수04-01', '4수04-03'],
  summary: '막대그래프로 모르는 값을 구하고 자료를 해석해요.',
  legacy: const ['E-DATA-03'],
  remember: '눈금 한 칸의 크기를 먼저 확인해요.',
  core: '전체에서 아는 값을 빼면 모르는 값이 나와요.',
  typePrefix: 'E4-BARX',
  titles: const ['빈 막대의 값', '눈금 한 칸 구하기', '몇 배일까', '두 단계 문제', '시간 단축 도전'],
  blank: (r, i) {
    final f = barOf(r, step: pick(r, const [1, 2, 5]));
    final k = r.nextInt(f.labels.length);
    final total = f.values.reduce((a, b) => a + b);
    return numQ('합계가 ${yeyo('$total')}. ${f.labels[k]}의 수는 얼마일까요? (그 막대는 지워져 있어요)', f.values[k], '$total에서 나머지를 빼요.',
        figure: ElemBarGraphFigure(f.labels, [for (var j = 0; j < f.values.length; j++) j == k ? 0 : f.values[j]], step: f.step, unit: f.unit));
  },
  reverse: (r, i) {
    final step = pick(r, const [2, 4, 5, 10, 20, 25, 50]), cells = rnd(r, 3, 12);
    return numQ('막대가 $cells칸이고 ${step * cells}명을 나타내요. 눈금 한 칸은 몇 명일까요?', step, '${divide(step * cells, cells)} = $step');
  },
  mix: (r, i) {
    final f = barOf(r);
    final a = r.nextInt(f.labels.length);
    final small = rnd(r, 1, 6), k = rnd(r, 2, 4);
    return numQ('${f.labels[a]}의 수가 $small이고, 다른 막대는 그 $k배예요. 다른 막대의 수는?', small * k, '${times(small, k)} = ${small * k}');
  },
  twoStep: (r, i) {
    final f = barOf(r, step: 2);
    final k = r.nextInt(f.labels.length);
    final price = rnd(r, 2, 9) * 100;
    return numQ('${f.labels[k]}의 수만큼 한 개에 $price원인 선물을 준비해요. 모두 얼마일까요?', f.values[k] * price, '${times(f.values[k], price)} = ${f.values[k] * price}', figure: f);
  },
  speed: (r, i) {
    final step = pick(r, const [2, 5, 10]), c = rnd(r, 1, 12);
    return numQ('눈금 한 칸이 $step, 막대가 $c칸이면?', step * c, '${times(step, c)} = ${step * c}');
  },
  speedSeconds: 5,
);

final ElemUnit unitG4Bar = ElemUnit(
  id: 'g4-bar',
  grade: 4,
  term: 1,
  title: '막대그래프',
  achievementCodes: const ['4수04-01', '4수04-03'],
  trees: [_g4Bar],
  applied: _g4BarApplied,
);

// ─────────────────────────────────────────────────────────────
// 6. 규칙과 관계
// ─────────────────────────────────────────────────────────────

final ElemTree _g4NumPattern = conceptTree(
  id: '초4-규칙-01',
  title: '수의 배열에서 규칙 찾기',
  codes: const ['4수02-01'],
  summary: '수가 몇씩 커지는지, 몇 배씩 커지는지 찾아 빈칸을 채워요.',
  legacy: const ['E-PAT-01', 'E-PAT-02'],
  intro: introScreen('1001, 1101, 1201, 1301… 어떤 규칙일까요?'),
  teach: [
    talk('몇씩 커지는 규칙', '1001, 1101, 1201은요?', '100씩 커져요. 다음 수는 1301이에요.'),
    talk('몇 배씩 커지는 규칙', '3, 6, 12, 24는요?', '2배씩 커져요. 다음 수는 48이에요.'),
    talk('표에서 규칙', '가로줄과 세로줄은요?', '가로로 1씩, 세로로 10씩 커지는 수 배열표도 있어요.',
        figure: const ElemTableFigure(['', '1열', '2열', '3열'], [
          ['1행', '101', '102', '103'],
          ['2행', '111', '112', '113'],
        ])),
  ],
  core: coreScreen('이웃한 두 수의 차 또는 몇 배인지 확인해요.', '규칙을 말로 설명할 수 있어야 해요.'),
  check: checkScreen('매번 같은 수를 곱할 때, 5, 15, 45, 135 다음 수는?', const ['145', '270', '405'], 2, '3배씩 커지니까 405예요.'),
  stages: [
    stage('초4-규칙-01', 'compute', _c, '다음 수 · 빈칸 수', 10, 'E4-PAT-01-C', (r, i) {
      final start = rnd(r, 1, 50) * pick<int>(r, const [1, 10, 100]);
      final step = pick<int>(r, const [2, 3, 5, 10, 20, 50, 100, 1000, 11, 101]);
      final mul = pick<int>(r, const [2, 3]);
      final blank = rnd(r, 1, 3);
      if (i.isEven) {
        final seq = [for (var k = 0; k < 5; k++) start + step * k];
        return numQ('앞의 수에 매번 같은 수를 더해 나열했어요. □에 들어갈 수는?\n${[for (var k = 0; k < 5; k++) k == blank ? '□' : '${seq[k]}'].join(', ')}', seq[blank], '$step씩 커지는 규칙이에요.');
      }
      final s0 = rnd(r, 1, 9);
      final seq = [for (var k = 0; k < 5; k++) s0 * pow(mul, k).toInt()];
      return numQ('앞의 수에 매번 같은 수를 곱해 나열했어요. □에 들어갈 수는?\n${[for (var k = 0; k < 5; k++) k == 4 ? '□' : '${seq[k]}'].join(', ')}', seq[4], '$mul배씩 커지는 규칙이에요.');
    }),
  ],
);

final ElemTree _g4CalcPattern = conceptTree(
  id: '초4-규칙-02',
  title: '계산식의 규칙',
  codes: const ['4수02-02'],
  summary: '계산식이 바뀌는 규칙을 찾아 다음 계산식과 결과를 알아맞혀요.',
  legacy: const ['E-PAT-02'],
  intro: introScreen('100 + 200 = 300, 200 + 300 = 500, 300 + 400 = 700… 다음은?'),
  teach: [
    talk('덧셈식의 규칙', '더하는 두 수가 100씩 커지면요?', '합은 200씩 커져요. 다음은 400 + 500 = 900이에요.'),
    talk('곱셈식의 규칙', '11 × 11 = 121, 111 × 111 = 12321은요?', '1111 × 1111 = 1234321이에요. 가운데 숫자가 1의 개수와 같아요.'),
  ],
  core: coreScreen('바뀌는 수와 그대로인 수를 찾아요.', '규칙으로 다음 식을 만들고 계산으로 확인해요.'),
  check: checkScreen('9 × 12 = 108, 9 × 112 = 1008, 9 × 1112 = ?', const ['10008', '11008', '10108'], 0, '0이 하나씩 늘어나요. 10008이에요.'),
  stages: [
    stage('초4-규칙-02', 'compute', _c, '다음 계산식의 결과', 12, 'E4-PAT-02-C', (r, i) {
      final a = rnd(r, 1, 9) * pick<int>(r, const [10, 100]), b = rnd(r, 1, 9) * pick<int>(r, const [10, 100]);
      final d = pick<int>(r, const [10, 100, 1000]);
      final n = rnd(r, 4, 6);
      return switch (i % 3) {
        0 => numQ('${[for (var k = 0; k < 3; k++) '${a + d * k} + ${b + d * k} = ${a + b + 2 * d * k}'].join('\n')}\n다음 계산식 ${a + d * 3} + ${b + d * 3}의 합은?',
            a + b + 6 * d, '더하는 두 수가 $d씩 커지면 합은 ${2 * d}씩 커져요.'),
        1 => numQ('${[for (var k = 0; k < 3; k++) '${b + a + d * k} − $b = ${a + d * k}'].join('\n')}\n$n번째 계산식의 결과는?', a + d * (n - 1),
            '빼어지는 수가 $d씩 커지면 차도 $d씩 커져요.'),
        _ => numQ('${times(a, 2)} = ${a * 2}\n${times(a, 4)} = ${a * 4}\n${times(a, 8)} = ${a * 8}\n다음 계산식 $a × 16의 곱은?', a * 16,
            '곱하는 수가 2배가 되면 곱도 2배가 돼요.'),
      };
    }),
  ],
);

final ElemTree _g4Equal = conceptTree(
  id: '초4-규칙-03',
  title: '등호(=)로 같은 값 나타내기',
  codes: const ['4수02-03'],
  summary: '등호 양쪽의 값이 같도록 □를 찾고, 크기가 같은 두 양을 식으로 나타내요.',
  legacy: const ['E-EX-01', 'E-EQ-05'],
  intro: introScreen('양팔 저울이 평평하면 양쪽의 무게가 같아요. 식에서는 등호(=)로 나타내요.'),
  teach: [
    talk('등호의 뜻', '17 + 5 = 20 + □에서 □는요?', '왼쪽이 22니까 오른쪽도 22, □는 2예요. 등호는 「계산 결과」가 아니라 「같다」는 뜻이에요.'),
    talk('바꾸어 보기', '8 × 6 = 4 × □는요?', '곱하는 수 8을 반으로 줄였으니 6은 2배인 12가 되어야 해요.', why: '한쪽을 줄인 만큼 다른 쪽을 늘리면 값이 같아요.'),
  ],
  core: coreScreen('= 는 양쪽의 크기가 같다는 뜻', '같은 쪽에서 한 수를 줄인 만큼 다른 수를 늘리면 합은 그대로예요.'),
  check: checkScreen('35 + 18 = 33 + □', const ['16', '20', '18'], 1, '35가 33으로 2 작아졌으니 18은 2 커진 20이에요.'),
  stages: [
    stage('초4-규칙-03', 'compute', _c, '등호의 양쪽 맞추기', 10, 'E4-EQ-01-C', (r, i) {
      final a = rnd(r, 12, 89), b = rnd(r, 12, 89), k = rnd(r, 1, 9);
      final x = rnd(r, 2, 9) * 2, y = rnd(r, 2, 9);
      return switch (i % 4) {
        0 => numQ('$a + $b = ${a + k} + □', b - k, '${eunNeun(a)} $k 커졌으니 ${eulReul(b)} $k 줄여 ${yeyo('${b - k}')}.'),
        1 => numQ('$a + $b = □ + ${b + k}', a - k, '□는 ${a - k}, 양쪽 모두 ${yeyo('${a + b}')}.'),
        2 => numQ('$x × $y = ${x ~/ 2} × □', y * 2, '양쪽 모두 ${x * y}, □는 ${yeyo('${y * 2}')}.'),
        _ => numQ('${a + b} − $b = ${a + k} − □', b + k, '양쪽 모두 $a, □는 ${yeyo('${b + k}')}.'),
      };
    }),
  ],
);

final ElemTree _g4RuleApplied = appliedTree(
  id: '초4-규칙-응용',
  title: '규칙과 관계 응용·심화',
  codes: const ['4수02-01', '4수02-02', '4수02-03'],
  summary: '규칙으로 몇 번째 수를 구하고, 등호를 이용해 식을 완성해요.',
  legacy: const ['E-PAT-02', 'E-EX-01'],
  remember: '이웃한 수의 차나 몇 배를 확인해요.',
  core: '= 의 양쪽은 크기가 같아요.',
  typePrefix: 'E4-PATX',
  titles: const ['□ 안의 수', '거꾸로 생각하기', '몇 번째 수', '두 단계 문제', '시간 단축 도전'],
  blank: (r, i) {
    final a = rnd(r, 21, 99), b = rnd(r, 21, 99), k = rnd(r, 2, 19);
    return i.isEven
        ? numQ('$a + $b = ${a - k} + □', b + k, '${eunNeun(a)} $k 작아졌으니 ${eulReul(b)} $k 키워요.')
        : numQ('${a + b} − $a = ${a + b + k} − □', a + k, '양쪽 모두 ${yeyo('$b')}.');
  },
  reverse: (r, i) {
    final step = rnd(r, 2, 12), n = rnd(r, 5, 12), last = rnd(r, 100, 400);
    return numQ('$step씩 커지는 규칙으로 수를 늘어놓았더니 $n번째 수가 ${yeyo('$last')}. 첫 번째 수는?', last - step * (n - 1),
        '$last − ${times(step, n - 1)} = ${last - step * (n - 1)}');
  },
  mix: (r, i) {
    final first = rnd(r, 1, 30), step = rnd(r, 2, 15), n = rnd(r, 8, 20);
    return numQ('$first, ${first + step}, ${first + step * 2}, ${first + step * 3}, … $n번째 수는?', first + step * (n - 1),
        '$first + ${times(step, n - 1)} = ${first + step * (n - 1)}');
  },
  twoStep: (r, i) {
    final per = rnd(r, 3, 6), n = rnd(r, 5, 15);
    return numQ('바둑돌을 1번째에 $per개, 2번째에 ${per * 2}개, 3번째에 ${per * 3}개처럼 늘어놓아요. 1번째부터 $n번째까지 모두 몇 개일까요?',
        per * n * (n + 1) ~/ 2,
        '$per × (1 + 2 + … + $n) = ${per * n * (n + 1) ~/ 2}');
  },
  speed: (r, i) {
    final a = rnd(r, 11, 60), b = rnd(r, 11, 60), k = rnd(r, 1, 9);
    return numQ('$a + $b = ${a + k} + □', b - k, '${b - k}');
  },
  speedSeconds: 7,
);

final ElemUnit unitG4Rule = ElemUnit(
  id: 'g4-rule',
  grade: 4,
  term: 1,
  title: '규칙과 관계',
  achievementCodes: const ['4수02-01', '4수02-02', '4수02-03'],
  trees: [_g4NumPattern, _g4CalcPattern, _g4Equal],
  applied: _g4RuleApplied,
);
