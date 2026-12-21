/// 초6 1학기: 분수의 나눗셈 · 각기둥과 각뿔 · 소수의 나눗셈 · 비와 비율 · 여러 가지 그래프 · 직육면체의 부피와 겉넓이.
///
/// 근거: 경기도교육청 2026 초5~6 1·2학기 수업·평가계획 예시의 성취기준-단원 연결표(6-1 열),
/// 별책 8 5~6학년군 성취기준. 분수의 나눗셈·소수의 나눗셈은 6-1과 6-2에 나누어 나와
/// 학기마다 단원을 따로 두고 응용 트리 제목에 (1학기)/(2학기)를 붙였다.
/// 단원 안 트리 순서는 근거 자료에 없어 성취기준 문장 순서와 기존 레벨(E-FD, E-SOL, E-DD, E-RT, E-PCT)에 맞춘 앱 설계다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade5_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = kCompute;

const List<String> kPolyNames6 = ['삼각', '사각', '오각', '육각', '칠각', '팔각', '구각', '십각'];

// ─────────────────────────────────────────────────────────────
// 1. 분수의 나눗셈 (1학기)
// ─────────────────────────────────────────────────────────────

final ElemTree _g6QuotFrac = conceptTree(
  id: '초6-분나1-01',
  title: '나눗셈의 몫을 분수로',
  codes: const ['6수01-10'],
  summary: '▲ ÷ ■의 몫은 ▲/■로 나타낼 수 있어요.',
  legacy: const ['E-FD-02'],
  intro: introScreen('피자 3판을 4명이 똑같이 나누면 한 명은 얼마를 먹을까요?', figure: const ElemFractionFigure(3, 4, shape: ElemFracShape.circle)),
  teach: [
    talk('1 ÷ ■', '1 ÷ 4는요?', '1을 4로 똑같이 나눈 하나, 1/4이에요.'),
    talk('▲ ÷ ■', '3 ÷ 4는요?', '1/4이 3개, 3/4이에요.', figure: const ElemFractionFigure(3, 4, shape: ElemFracShape.circle)),
    talk('몫이 1보다 크면', '7 ÷ 3은요?', '7/3 = 2와 1/3이에요.'),
  ],
  core: coreScreen('▲ ÷ ■ = ▲/■', '나누어지는 수가 분자, 나누는 수가 분모'),
  check: checkScreen('2 ÷ 5 = ?', const ['5/2', '2/5', '2와 1/5'], 1, '1/5이 2개, 2/5예요.'),
  stages: [
    stage('초6-분나1-01', 'compute', _c, '몫을 분수로', 10, 'E6-FD-01-C', (r, i) {
      final b = rnd(r, 2, 15);
      if (i % 3 == 2) {
        var a = rnd(r, b + 1, b * 5);
        if (a % b == 0) a++;
        return fracAnyQ(r, '$a ÷ $b의 몫을 분수로 나타내면?', a, b, '${fr(a, b)} = ${frMixedS(a, b)}');
      }
      final a = rnd(r, 1, b - 1);
      return fracAnyQ(r, '$a ÷ $b의 몫을 분수로 나타내면?', a, b, '$a ÷ $b = ${fr(a, b)}${gcdInt(a, b) > 1 ? ' = ${frS(a, b)}' : ''}');
    }),
  ],
);

final ElemTree _g6FracDivN = conceptTree(
  id: '초6-분나1-02',
  title: '(분수) ÷ (자연수)',
  codes: const ['6수01-11'],
  summary: '분자가 자연수의 배수이면 분자를 나누고, 아니면 × 1/(자연수)로 바꾸어 계산해요.',
  legacy: const ['E-FD-02', 'E-FD-03'],
  intro: introScreen('주스 4/5 L를 2명이 똑같이 나누면?', figure: const ElemFractionFigure(4, 5)),
  teach: [
    talk('분자를 나누기', '4/5 ÷ 2는요?', '분자 4를 2로 나누어 2/5예요.', figure: const ElemFractionFigure(2, 5)),
    talk('곱셈으로 바꾸기', '3/5 ÷ 2는요?', '÷ 2는 × 1/2과 같아요. 3/5 × 1/2 = 3/10이에요.', why: '2로 나누는 것은 1/2만큼 구하는 것과 같아요.'),
    talk('대분수 ÷ 자연수', '1과 1/3 ÷ 2는요?', '가분수 4/3로 바꾸면 4/3 ÷ 2 = 2/3이에요.'),
  ],
  core: coreScreen('▲/■ ÷ ● = ▲/■ × 1/●', '대분수는 가분수로 바꾸어요.'),
  check: checkScreen('6/7 ÷ 3 = ?', const ['2/7', '18/7', '6/21'], 0, '분자 6 ÷ 3 = 2, 2/7이에요.'),
  stages: [
    stage('초6-분나1-02', 'compute', _c, '분수 ÷ 자연수', 12, 'E6-FD-02-C', (r, i) {
      final d = rnd(r, 2, 12), k = rnd(r, 2, 9);
      return switch (i % 3) {
        0 => () {
            final n = rnd(r, 1, 3) * k, dd = n + rnd(r, 1, 12);
            return strQ('${fr(n, dd)} ÷ $k = ?', frS(n ~/ k, dd), '분자 $n ÷ $k = ${n ~/ k}, ${frS(n ~/ k, dd)}');
          }(),
        1 => () {
            final n = rnd(r, 1, d - 1);
            return fracAnyQ(r, '${fr(n, d)} ÷ $k = ?', n, d * k, '${fr(n, d)} × ${fr(1, k)} = ${fr(n, d * k)}${gcdInt(n, d * k) > 1 ? ' = ${frS(n, d * k)}' : ''}');
          }(),
        _ => () {
            final w = rnd(r, 1, 4), n = rnd(r, 1, d - 1);
            return fracAnyQ(r, '${mixed(w, n, d)} ÷ $k = ?', w * d + n, d * k, '${fr(w * d + n, d)} × ${fr(1, k)} = ${frMixedS(w * d + n, d * k)}');
          }(),
      };
    }),
    ...upperWordStages('초6-분나1-02', 'E6-FD-02', (r, i) {
      final d = rnd(r, 2, 9), n = rnd(r, 1, d - 1), k = rnd(r, 2, 6);
      final t = pick(r, const [('주스', 'L', '컵'), ('끈', 'm', '도막'), ('밀가루', 'kg', '봉지'), ('물', 'L', '병')]);
      return WordSpec(
        prompt: '${t.$1} ${eulReul('${fr(n, d)} ${t.$2}')} $k${t.$3}에 똑같이 나누어 담았어요. 한 ${t.$3}에 몇 ${t.$2}씩일까요?',
        answer: frS(n, d * k),
        explanation: '${fr(n, d)} ÷ $k = ${frS(n, d * k)}',
        expr: '${fr(n, d)} ÷ $k',
        wrongExprs: ['${fr(n, d)} × $k', '$k ÷ ${fr(n, d)}', '${fr(n, d)} + $k'],
        figure: ElemFractionFigure(n, d),
        hint: '똑같이 나누니 나눗셈이에요.',
      );
    }),
  ],
);

final ElemTree _g6FracDiv1Applied = appliedTree(
  id: '초6-분나1-응용',
  title: '분수의 나눗셈 응용·심화(1학기)',
  codes: const ['6수01-10', '6수01-11'],
  summary: '□가 있는 식, 어떤 수 구하기, 똑같이 나누기 문제를 풀어요.',
  legacy: const ['E-FD-02', 'E-FD-03'],
  remember: '▲ ÷ ■ = ▲/■, ▲/■ ÷ ● = ▲/(■ × ●)',
  core: '나눗셈은 곱셈으로 바꾸어 생각할 수 있어요.',
  typePrefix: 'E6-FD1X',
  titles: const ['□ 안의 수', '어떤 수 구하기', '똑같이 나누기', '두 단계 문장제', '시간 단축 도전'],
  blank: (r, i) {
    final d = rnd(r, 2, 12), k = rnd(r, 2, 9), n = rnd(r, 1, d - 1);
    return numQ('${fr(n, d)} ÷ □ = ${fr(n, d * k)}', k, '분모가 $k배 → □ = $k');
  },
  reverse: (r, i) {
    final d = rnd(r, 2, 12), k = rnd(r, 2, 9), n = rnd(r, 1, d - 1);
    return fracAnyQ(r, '어떤 분수를 ${euro(k)} 나누었더니 ${iGa(fr(n, d))} 되었어요. 어떤 분수는?', n * k, d, '${fr(n, d)} × $k = ${frMixedS(n * k, d)}');
  },
  mix: (r, i) {
    final a = rnd(r, 2, 30), b = rnd(r, 2, 9);
    final aa = a % b == 0 ? a + 1 : a;
    return fracAnyQ(r, '리본 ${aa}m를 $b명이 똑같이 나누어 가지면 한 명은 몇 m일까요?', aa, b, '$aa ÷ $b = ${frMixedS(aa, b)}');
  },
  twoStep: (r, i) {
    final d = rnd(r, 2, 9), n = rnd(r, 1, d - 1), k = rnd(r, 2, 5), m = rnd(r, 2, 5);
    return fracAnyQ(r, '${fr(n, d)} L의 물을 $k명이 똑같이 나눈 다음, 한 사람이 받은 물을 다시 $m컵에 똑같이 나누었어요. 한 컵은 몇 L일까요?', n, d * k * m,
        '${fr(n, d)} ÷ $k ÷ $m = ${frS(n, d * k * m)}');
  },
  speed: (r, i) {
    final b = rnd(r, 2, 25), a = rnd(r, 1, b - 1);
    return numQ('$a ÷ $b = □/$b', a, '$a ÷ $b = ${fr(a, b)}');
  },
  speedSeconds: 5,
);

final ElemUnit unitG6FracDiv1 = ElemUnit(
  id: 'g6-fracdiv1',
  grade: 6,
  term: 1,
  title: '분수의 나눗셈',
  achievementCodes: const ['6수01-10', '6수01-11'],
  trees: [_g6QuotFrac, _g6FracDivN],
  applied: _g6FracDiv1Applied,
);

// ─────────────────────────────────────────────────────────────
// 2. 각기둥과 각뿔
// ─────────────────────────────────────────────────────────────

final ElemTree _g6Prism = conceptTree(
  id: '초6-각기둥-01',
  title: '각기둥과 전개도',
  codes: const ['6수03-05', '6수03-06'],
  summary: '두 밑면이 평행하고 합동인 다각형, 옆면이 직사각형인 입체도형이 각기둥이에요.',
  legacy: const ['E-SOL-15'],
  intro: introScreen('위아래가 똑같은 오각형인 기둥 모양을 무엇이라고 할까요?', figure: const ElemSolidFigure('prism', sides: 5)),
  teach: [
    talk('각기둥', '밑면이 ■각형이면요?', '■각기둥이에요. 밑면은 2개, 옆면은 ■개의 직사각형이에요.', figure: const ElemSolidFigure('prism', sides: 5)),
    talk('구성 요소', '■각기둥의 면·모서리·꼭짓점은요?', '면 ■ + 2개, 모서리 ■ × 3개, 꼭짓점 ■ × 2개예요.', why: '밑면 두 개의 변과 꼭짓점이 각각 ■개씩이에요.'),
    talk('전개도', '각기둥을 펼치면요?', '밑면 2개와 옆면 ■개가 붙은 전개도가 돼요. 옆면의 세로는 각기둥의 높이예요.'),
  ],
  core: coreScreen('■각기둥: 면 ■+2, 모서리 3×■, 꼭짓점 2×■', '각기둥의 이름은 밑면의 모양으로'),
  check: checkScreen('육각기둥의 꼭짓점은 몇 개?', const ['6개', '12개', '18개'], 1, '6 × 2 = 12개예요.'),
  stages: [
    stage('초6-각기둥-01', 'compute', _c, '각기둥의 구성 요소', 10, 'E6-SOL-01-C', (r, i) {
      final n = rnd(r, 3, 10);
      final name = '${kPolyNames6[n - 3]}기둥';
      final k = rnd(r, 1, 5);
      return switch (i % 4) {
        0 => numQ('$name $k개의 면은 모두 몇 개일까요?', (n + 2) * k, '한 개에 ${n + 2}개, ${times(n + 2, k)} = ${(n + 2) * k}', figure: ElemSolidFigure('prism', sides: n)),
        1 => numQ('$name $k개의 모서리는 모두 몇 개일까요?', 3 * n * k, '한 개에 ${3 * n}개, ${times(3 * n, k)} = ${3 * n * k}', figure: ElemSolidFigure('prism', sides: n)),
        2 => numQ('$name $k개의 꼭짓점은 모두 몇 개일까요?', 2 * n * k, '한 개에 ${2 * n}개, ${times(2 * n, k)} = ${2 * n * k}', figure: ElemSolidFigure('prism', sides: n)),
        _ => pickWord(r, '모서리가 ${3 * n}개인 각기둥의 이름은?', name, [for (var m = 3; m <= 10; m++) '${kPolyNames6[m - 3]}기둥'],
            '${3 * n} ÷ 3 = $n, ${yeyo(name)}.'),
      };
    }),
  ],
);

final ElemTree _g6Pyramid = conceptTree(
  id: '초6-각기둥-02',
  title: '각뿔',
  codes: const ['6수03-05'],
  summary: '밑면이 다각형이고 옆면이 모두 삼각형인 뿔 모양 입체도형이 각뿔이에요.',
  legacy: const ['E-SOL-15'],
  intro: introScreen('피라미드는 어떤 모양일까요?', figure: const ElemSolidFigure('pyramid', sides: 4)),
  teach: [
    talk('각뿔', '밑면이 ■각형인 뿔은요?', '■각뿔이에요. 밑면 1개, 옆면은 ■개의 삼각형이에요.', figure: const ElemSolidFigure('pyramid', sides: 4)),
    talk('구성 요소', '■각뿔의 면·모서리·꼭짓점은요?', '면 ■ + 1개, 모서리 ■ × 2개, 꼭짓점 ■ + 1개예요.', why: '옆면이 모이는 꼭짓점(각뿔의 꼭짓점)이 하나 더 있어요.'),
    talk('높이', '각뿔의 높이는요?', '각뿔의 꼭짓점에서 밑면에 수직인 선분의 길이예요.'),
  ],
  core: coreScreen('■각뿔: 면 ■+1, 모서리 2×■, 꼭짓점 ■+1', '면의 수와 꼭짓점의 수가 같아요.'),
  check: checkScreen('사각뿔의 모서리는 몇 개?', const ['5개', '8개', '12개'], 1, '4 × 2 = 8개예요.'),
  stages: [
    stage('초6-각기둥-02', 'compute', _c, '각뿔의 구성 요소', 10, 'E6-SOL-02-C', (r, i) {
      final n = rnd(r, 3, 10);
      final name = '${kPolyNames6[n - 3]}뿔';
      final k = rnd(r, 1, 5);
      return switch (i % 4) {
        0 => numQ('$name $k개의 면은 모두 몇 개일까요?', (n + 1) * k, '한 개에 ${n + 1}개, ${times(n + 1, k)} = ${(n + 1) * k}', figure: ElemSolidFigure('pyramid', sides: n)),
        1 => numQ('$name $k개의 모서리는 모두 몇 개일까요?', 2 * n * k, '한 개에 ${2 * n}개, ${times(2 * n, k)} = ${2 * n * k}', figure: ElemSolidFigure('pyramid', sides: n)),
        2 => numQ('$name $k개의 꼭짓점은 모두 몇 개일까요?', (n + 1) * k, '한 개에 ${n + 1}개, ${times(n + 1, k)} = ${(n + 1) * k}', figure: ElemSolidFigure('pyramid', sides: n)),
        _ => pickWord(r, '모서리가 ${2 * n}개인 각뿔의 이름은?', name, [for (var m = 3; m <= 10; m++) '${kPolyNames6[m - 3]}뿔'],
            '${2 * n} ÷ 2 = $n, ${yeyo(name)}.'),
      };
    }),
  ],
);

final ElemTree _g6PrismApplied = appliedTree(
  id: '초6-각기둥-응용',
  title: '각기둥과 각뿔 응용·심화',
  codes: const ['6수03-05', '6수03-06'],
  summary: '구성 요소의 수로 도형 찾기, 전개도의 둘레, 모서리 길이의 합을 풀어요.',
  legacy: const ['E-SOL-15'],
  remember: '각기둥: 면 ■+2, 모서리 3■, 꼭짓점 2■',
  core: '각뿔: 면 ■+1, 모서리 2■, 꼭짓점 ■+1',
  typePrefix: 'E6-SOLX',
  titles: const ['□ 안의 수', '거꾸로 생각하기', '두 도형 비교', '모서리 길이의 합', '시간 단축 도전'],
  blank: (r, i) {
    final n = rnd(r, 3, 10), k = rnd(r, 2, 6);
    return numQ('${kPolyNames6[n - 3]}기둥 $k개의 옆면은 모두 □개', n * k, '옆면은 한 개에 $n개, ${times(n, k)} = ${n * k}');
  },
  reverse: (r, i) {
    final n = rnd(r, 3, 12), k = rnd(r, 1, 4);
    return i.isEven
        ? numQ('꼭짓점이 ${2 * n}개인 각기둥 $k개의 면은 모두 몇 개일까요?', (n + 2) * k, '밑면 $n각형, 면 ${n + 2}개씩, ${times(n + 2, k)} = ${(n + 2) * k}')
        : numQ('면이 ${n + 1}개인 각뿔 $k개의 모서리는 모두 몇 개일까요?', 2 * n * k, '밑면 $n각형, 모서리 ${2 * n}개씩, ${times(2 * n, k)} = ${2 * n * k}');
  },
  mix: (r, i) {
    final n = rnd(r, 3, 12), k = rnd(r, 1, 4);
    return numQ('$n각기둥 $k개와 $n각뿔 $k개의 꼭짓점 수의 차는 몇 개일까요?', (n - 1) * k, '(${2 * n} − ${n + 1}) × $k = ${(n - 1) * k}');
  },
  twoStep: (r, i) {
    final n = rnd(r, 3, 8), s = rnd(r, 2, 15), h = rnd(r, 2, 20);
    return numQ('밑면이 한 변 ${s}cm인 정${kPolyNames6[n - 3]}형이고 높이가 ${h}cm인 각기둥의 모든 모서리의 길이의 합은 몇 cm일까요?', 2 * n * s + n * h,
        '밑면 모서리 ${2 * n}개 × $s + 옆 모서리 $n개 × $h = ${2 * n * s + n * h}');
  },
  speed: (r, i) {
    final n = rnd(r, 3, 12), k = rnd(r, 1, 3);
    return numQ('$n각기둥 $k개 모서리 □개', 3 * n * k, '${3 * n * k}');
  },
  speedSeconds: 5,
);

final ElemUnit unitG6Prism = ElemUnit(
  id: 'g6-prism',
  grade: 6,
  term: 1,
  title: '각기둥과 각뿔',
  achievementCodes: const ['6수03-05', '6수03-06'],
  trees: [_g6Prism, _g6Pyramid],
  applied: _g6PrismApplied,
);

// ─────────────────────────────────────────────────────────────
// 3. 소수의 나눗셈 (1학기)
// ─────────────────────────────────────────────────────────────

final ElemTree _g6DecDivN = conceptTree(
  id: '초6-소나1-01',
  title: '(소수) ÷ (자연수)',
  codes: const ['6수01-15'],
  summary: '자연수의 나눗셈처럼 계산하고, 나누어지는 수의 소수점 위치에 맞추어 몫의 소수점을 찍어요.',
  legacy: const ['E-DD-01'],
  intro: introScreen('끈 4.8m를 3명이 똑같이 나누면?'),
  teach: [
    talk('자연수처럼', '4.8 ÷ 3은요?', '48 ÷ 3 = 16, 0.1이 16개라서 1.6이에요.'),
    talk('몫이 1보다 작으면', '2.45 ÷ 5는요?', '245 ÷ 5 = 49, 소수 두 자리라서 0.49예요. 일의 자리에 0을 써요.'),
    talk('0을 내려 계산', '3.4 ÷ 4는요?', '3.40으로 보고 계속 나누면 0.85예요.'),
  ],
  core: coreScreen('몫의 소수점은 나누어지는 수의 소수점 바로 위에', '나누어떨어지지 않으면 0을 내려 계속 나눠요.'),
  check: checkScreen('6.3 ÷ 3 = ?', const ['2.1', '21', '0.21'], 0, '63 ÷ 3 = 21, 2.1이에요.'),
  stages: [
    stage('초6-소나1-01', 'compute', _c, '소수 ÷ 자연수', 12, 'E6-DD-01-C', (r, i) {
      final k = rnd(r, 2, 9);
      final places = 1 + i % 2;
      var q = rnd(r, 2, places == 1 ? 99 : 999);
      if (q % 10 == 0) q++;
      return strQ('${dec(q * k, places)} ÷ $k = ?', dec(q, places), '${q * k} ÷ $k = $q, 소수 $places자리 → ${dec(q, places)}');
    }),
  ],
);

final ElemTree _g6QuotDec = conceptTree(
  id: '초6-소나1-02',
  title: '나눗셈의 몫을 소수로',
  codes: const ['6수01-14'],
  summary: '나누어떨어지지 않으면 0을 내려 계속 나누어 몫을 소수로 나타내요.',
  legacy: const ['E-DD-01'],
  intro: introScreen('물 3L를 4병에 똑같이 나누면 한 병에 몇 L일까요?'),
  teach: [
    talk('0을 내리기', '3 ÷ 4는요?', '3.00으로 보고 나누면 0.75예요.'),
    talk('분수로도', '3 ÷ 4 = 3/4 = 75/100', '그래서 0.75예요.'),
    talk('몫이 1보다 크면', '9 ÷ 4는요?', '2와 1/4 = 2.25예요.'),
  ],
  core: coreScreen('▲ ÷ ■ = ▲/■ → 소수로', '분모를 10, 100, 1000으로 바꾸면 소수가 돼요.'),
  check: checkScreen('7 ÷ 2 = ?', const ['3.5', '3.2', '0.35'], 0, '7/2 = 35/10 = 3.5예요.'),
  stages: [
    stage('초6-소나1-02', 'compute', _c, '몫을 소수로', 12, 'E6-DD-02-C', (r, i) {
      final b = pick(r, const [2, 4, 5, 8, 20, 25, 40, 50]);
      var a = rnd(r, 1, b * 9);
      if (a % b == 0) a++;
      final v = a * 1000 ~/ b;
      return strQ('$a ÷ $b의 몫을 소수로 나타내면?', dec(v, 3), '${fr(a, b)} = ${dec(v, 3)}');
    }),
    ...upperWordStages('초6-소나1-02', 'E6-DD-02', (r, i) {
      final k = rnd(r, 2, 8);
      var q = rnd(r, 11, 99);
      if (q % 10 == 0) q++;
      final t = pick(r, const [('주스', 'L', '컵'), ('리본', 'm', '명'), ('쌀', 'kg', '봉지'), ('우유', 'L', '병')]);
      return WordSpec(
        prompt: '${t.$1} ${eulReul('${dec(q * k, 1)} ${t.$2}')} $k${t.$3}에 똑같이 나누었어요. 한 ${t.$3}에 몇 ${t.$2}씩일까요?',
        answer: dec(q, 1),
        explanation: '${dec(q * k, 1)} ÷ $k = ${dec(q, 1)}',
        expr: '${dec(q * k, 1)} ÷ $k',
        wrongExprs: ['${dec(q * k, 1)} × $k', '${dec(q * k, 1)} − $k', '$k ÷ ${dec(q * k, 1)}'],
        figure: ElemTableFigure(const ['전체', '나눈 수', '하나'], [['${dec(q * k, 1)} ${t.$2}', '$k${t.$3}', '?']]),
        hint: '똑같이 나누니 나눗셈',
      );
    }),
  ],
);

final ElemTree _g6DecDiv1Applied = appliedTree(
  id: '초6-소나1-응용',
  title: '소수의 나눗셈 응용·심화(1학기)',
  codes: const ['6수01-14', '6수01-15'],
  summary: '□가 있는 식, 어떤 수 구하기, 평균과 소수의 나눗셈을 풀어요.',
  legacy: const ['E-DD-01'],
  remember: '몫의 소수점은 나누어지는 수의 소수점 위에',
  core: '나누어떨어지지 않으면 0을 내려 계산',
  typePrefix: 'E6-DD1X',
  titles: const ['□ 안의 수', '어떤 수 구하기', '평균 구하기', '두 단계 문장제', '시간 단축 도전'],
  blank: (r, i) {
    final k = rnd(r, 2, 9);
    var q = rnd(r, 11, 99);
    if (q % 10 == 0) q++;
    return strQ('□ × $k = ${dec(q * k, 1)}', dec(q, 1), '${dec(q * k, 1)} ÷ $k = ${dec(q, 1)}');
  },
  reverse: (r, i) {
    final k = rnd(r, 2, 9);
    var q = rnd(r, 11, 99);
    if (q % 10 == 0) q++;
    return strQ('어떤 수에 ${eulReul(k)} 곱했더니 ${iGa(dec(q * k, 1))} 되었어요. 어떤 수는?', dec(q, 1), '${dec(q * k, 1)} ÷ $k = ${dec(q, 1)}');
  },
  mix: (r, i) {
    final n = rnd(r, 3, 5);
    final xs = [for (var k = 0; k < n; k++) rnd(r, 11, 59)];
    final sum = xs.fold(0, (a, b) => a + b);
    final adj = (n - sum % n) % n;
    xs[n - 1] += adj;
    final total = sum + adj;
    return strQ('${[for (final x in xs) dec(x, 1)].join(', ')}의 평균은?', dec(total ~/ n, 1), '합 ${dec(total, 1)} ÷ $n = ${dec(total ~/ n, 1)}');
  },
  twoStep: (r, i) {
    final k = rnd(r, 2, 6), m = rnd(r, 2, 5);
    var q = rnd(r, 11, 99);
    if (q % 10 == 0) q++;
    return strQ('색 테이프 ${dec(q * k * m, 1)}m를 $k명이 똑같이 나눈 뒤, 한 사람이 받은 것을 다시 $m도막으로 똑같이 잘랐어요. 한 도막은 몇 m일까요?', dec(q, 1),
        '${dec(q * k * m, 1)} ÷ $k ÷ $m = ${dec(q, 1)}');
  },
  speed: (r, i) {
    final k = rnd(r, 2, 9), q = rnd(r, 1, 9);
    return strQ('${dec(q * k, 1)} ÷ $k = ?', dec(q, 1), dec(q, 1));
  },
  speedSeconds: 5,
);

final ElemUnit unitG6DecDiv1 = ElemUnit(
  id: 'g6-decdiv1',
  grade: 6,
  term: 1,
  title: '소수의 나눗셈',
  achievementCodes: const ['6수01-14', '6수01-15'],
  trees: [_g6DecDivN, _g6QuotDec],
  applied: _g6DecDiv1Applied,
);

// ─────────────────────────────────────────────────────────────
// 4. 비와 비율
// ─────────────────────────────────────────────────────────────

final ElemTree _g6Ratio = conceptTree(
  id: '초6-비율-01',
  title: '비와 비율',
  codes: const ['6수02-02', '6수02-03'],
  summary: '두 수를 나눗셈으로 비교할 때 기호 :를 써서 비로 나타내고, 기준량에 대한 비교하는 양의 크기를 비율이라고 해요.',
  legacy: const ['E-RT-01', 'E-RT-02', 'E-RT-05'],
  intro: introScreen('모둠 4명에게 연필 12자루, 연필 수는 모둠원 수의 몇 배일까요?'),
  teach: [
    talk('비', '연필 12자루와 모둠원 4명을 비교하면요?', '12 : 4라 쓰고 12 대 4라고 읽어요. 12는 비교하는 양, 4는 기준량이에요.'),
    talk('비율', '12 : 4의 비율은요?', '(비교하는 양) ÷ (기준량) = 12 ÷ 4 = 3이에요.'),
    talk('분수·소수로', '3 : 5의 비율은요?', '3/5 = 0.6으로 나타낼 수 있어요.', why: '기준량을 1로 볼 때 비교하는 양의 크기예요.'),
  ],
  core: coreScreen('비율 = 비교하는 양 ÷ 기준량', '▲ : ■에서 기준량은 뒤의 수 ■'),
  check: checkScreen('7 : 10의 비율을 소수로 나타내면?', const ['0.7', '1.4', '7.1'], 0, '7 ÷ 10 = 0.7이에요.'),
  stages: [
    stage('초6-비율-01', 'compute', _c, '비 · 비율', 12, 'E6-RT-01-C', (r, i) {
      final b = pick(r, const [2, 4, 5, 8, 10, 20, 25, 50]);
      var a = rnd(r, 1, b * 3);
      if (a % b == 0) a++;
      final v = a * 1000 ~/ b;
      return switch (i % 4) {
        0 => strQ('$a : $b의 비율을 소수로 나타내면?', dec(v, 3), '$a ÷ $b = ${dec(v, 3)}'),
        1 => fracAnyQ(r, '$a : $b의 비율을 분수로 나타내면? 1보다 크고 자연수가 아니면 대분수로 나타내세요.', a, b, '${fr(a, b)} = ${frMixedS(a, b)}'),
        2 => () {
            final boys = rnd(r, 5, 20), girls = rnd(r, 5, 20);
            return pickWord(r, '남학생 $boys명, 여학생 $girls명이에요. 여학생 수에 대한 남학생 수의 비는?', '$boys : $girls',
                ['$girls : $boys', '$boys : ${boys + girls}', '$girls : ${boys + girls}'], '기준량이 여학생 수라서 $boys : $girls');
          }(),
        _ => () {
            final x = rnd(r, 2, 30), y = rnd(r, 2, 30);
            final yy = y == x ? y + 1 : y;
            return numQ('$x : $yy에서 기준량은?', yy, ': 뒤의 수가 기준량');
          }(),
      };
    }),
  ],
);

final ElemTree _g6Percent = conceptTree(
  id: '초6-비율-02',
  title: '백분율',
  codes: const ['6수02-03'],
  summary: '기준량을 100으로 할 때의 비율을 백분율이라 하고 %로 나타내요.',
  legacy: const ['E-PCT-01', 'E-PCT-06', 'E-PCT-02', 'E-PCT-03', 'E-PCT-04', 'E-PCT-05', 'E-RT-07', 'E-RT-08', 'E-RT-11'],
  intro: introScreen('100칸 중 35칸에 색칠하면 몇 %일까요?', figure: const ElemFractionFigure(35, 100, shape: ElemFracShape.grid)),
  teach: [
    talk('백분율', '비율 0.35는요?', '× 100을 하면 35%예요. 35 퍼센트라고 읽어요.', figure: const ElemFractionFigure(35, 100, shape: ElemFracShape.grid)),
    talk('분수를 백분율로', '3/4은요?', '3/4 × 100 = 75%예요.'),
    talk('할인', '10000원짜리를 20% 할인하면요?', '할인 금액 10000 × 0.2 = 2000원, 판매가 8000원이에요.'),
  ],
  core: coreScreen('백분율 = 비율 × 100 (%)', '비교하는 양 = 기준량 × 비율'),
  check: checkScreen('0.08을 백분율로 나타내면?', const ['8%', '0.8%', '80%'], 0, '0.08 × 100 = 8%예요.'),
  stages: [
    stage('초6-비율-02', 'compute', _c, '백분율 구하기', 12, 'E6-PCT-01-C', (r, i) {
      final p = rnd(r, 1, 99);
      return switch (i % 4) {
        0 => numQ('비율 ${eulReul(dec(p, 2))} 백분율로 나타내면 몇 %일까요?', p, '${dec(p, 2)} × 100 = $p'),
        1 => () {
            final (n, d) = pick(r, const [(1, 2), (1, 4), (3, 4), (1, 5), (2, 5), (3, 5), (4, 5), (1, 10), (3, 10), (7, 10), (9, 10), (1, 20), (3, 20), (7, 20), (9, 20), (11, 20), (1, 25), (3, 25), (6, 25), (12, 25), (1, 50), (7, 50), (21, 50)]);
            return numQ('${eulReul(fr(n, d))} 백분율로 나타내면 몇 %일까요?', 100 * n ~/ d, '${fr(n, d)} × 100 = ${100 * n ~/ d}');
          }(),
        2 => () {
            final base = rnd(r, 2, 40) * 100;
            final pp = pick(r, const [5, 10, 15, 20, 25, 30, 40, 50]);
            return numQ('$base원짜리 물건을 $pp% 할인하면 판매 가격은 얼마일까요?', base * (100 - pp) ~/ 100, '$base × ${100 - pp}/100 = ${base * (100 - pp) ~/ 100}');
          }(),
        _ => () {
            final total = pick(r, const [20, 25, 40, 50]);
            final got = rnd(r, 1, total - 1);
            return numQ('$total문제 중 $got문제를 맞혔어요. 맞힌 문제는 전체의 몇 %일까요?', got * 100 ~/ total, '$got ÷ $total × 100 = ${got * 100 ~/ total}');
          }(),
      };
    }),
    ...upperWordStages('초6-비율-02', 'E6-PCT-01', (r, i) {
      if (i % 2 == 0) {
        final dist = rnd(r, 2, 30) * 10, hours = pick(r, const [2, 5, 10]);
        return WordSpec(
          prompt: '자동차가 ${dist * hours}km를 $hours시간 동안 달렸어요. 걸린 시간에 대한 간 거리의 비율(한 시간에 간 거리)은 얼마일까요?',
          answer: '$dist',
          explanation: '${dist * hours} ÷ $hours = $dist',
          expr: '${dist * hours} ÷ $hours',
          wrongExprs: ['$hours ÷ ${dist * hours}', '${dist * hours} × $hours', '${dist * hours} − $hours'],
          hint: '비율 = 비교하는 양 ÷ 기준량, 기준량은 시간',
        );
      }
      final water = pick(r, const [100, 200, 300, 400, 500]), salt = rnd(r, 1, 9) * water ~/ 100;
      return WordSpec(
        prompt: '소금물 ${water}g에 소금이 ${salt}g 녹아 있어요. 소금물 양에 대한 소금 양의 비율은 몇 %일까요?',
        answer: '${salt * 100 ~/ water}',
        explanation: '$salt ÷ $water × 100 = ${salt * 100 ~/ water}',
        expr: '$salt ÷ $water × 100',
        wrongExprs: ['$water ÷ $salt × 100', '$salt × $water ÷ 100', '($water − $salt) ÷ 100'],
        hint: '기준량은 소금물 전체예요.',
      );
    }),
  ],
);

final ElemTree _g6RatioApplied = appliedTree(
  id: '초6-비율-응용',
  title: '비와 비율 응용·심화',
  codes: const ['6수02-02', '6수02-03'],
  summary: '비율로 비교하는 양·기준량 구하기, 할인과 인상, 득표율 문제를 풀어요.',
  legacy: const ['E-PCT-11', 'E-PCT-13', 'E-PCT-14', 'E-PCT-09', 'E-PCT-10', 'E-RT-11'],
  remember: '비교하는 양 = 기준량 × 비율',
  core: '기준량 = 비교하는 양 ÷ 비율',
  typePrefix: 'E6-RTX',
  titles: const ['□ 안의 수', '기준량·정가 구하기', '비율 비교', '할인과 인상', '시간 단축 도전'],
  blank: (r, i) {
    final base = rnd(r, 2, 40) * 10, p = pick(r, const [10, 20, 30, 40, 50, 60, 70, 80, 90]);
    return numQ('$base의 $p% = □', base * p ~/ 100, '$base × $p/100 = ${base * p ~/ 100}');
  },
  reverse: (r, i) {
    if (i % 2 == 1) {
      final price = rnd(r, 2, 60) * 1000, d = pick(r, const [10, 20, 25, 30, 40, 50]);
      final sale = price * (100 - d) ~/ 100;
      return numQ('정가에서 $d% 할인한 가격이 $sale원이에요. 정가는 얼마일까요?', price,
          '판매 가격은 정가의 ${100 - d}%, $sale ÷ ${100 - d} × 100 = $price');
    }
    final base = rnd(r, 2, 60) * 10, p = pick(r, const [10, 20, 25, 50]);
    return numQ('어떤 수의 $p%는 ${yeyo('${base * p ~/ 100}')}. 어떤 수는?', base,
        '${base * p ~/ 100} ÷ $p × 100 = $base');
  },
  mix: (r, i) {
    final a1 = rnd(r, 2, 20), b1 = pick(r, const [20, 25, 50]);
    final a2 = rnd(r, 2, 20), b2 = pick(r, const [10, 40, 100]);
    final p1 = a1 * 100 / b1, p2 = a2 * 100 / b2;
    if (p1 == p2) return numQ('$a1 : $b1의 비율은 몇 %일까요?', a1 * 100 ~/ b1, '$a1 ÷ $b1 × 100');
    return choiceQ(r, '가 반은 $b1명 중 $a1명, 나 반은 $b2명 중 $a2명이 안경을 써요. 안경 쓴 학생의 비율이 더 높은 반은?', p1 > p2 ? '가 반' : '나 반', [p1 > p2 ? '나 반' : '가 반'],
        '가 반 ${elemDec(p1, digits: 1)}%, 나 반 ${elemDec(p2, digits: 1)}%', count: 2);
  },
  twoStep: (r, i) {
    final base = rnd(r, 5, 50) * 1000, up = pick(r, const [10, 20, 30]), down = pick(r, const [10, 20]);
    final raised = base * (100 + up) ~/ 100;
    final sale = raised * (100 - down) ~/ 100;
    return numQ('원가 $base원인 물건에 $up%의 이익을 붙여 정가를 정하고, 정가의 $down%를 할인해 팔았어요. 판매 가격은 얼마일까요?', sale,
        '정가 $raised원, $raised × ${100 - down}/100 = $sale');
  },
  speed: (r, i) {
    final p = rnd(r, 1, 99);
    return numQ('${dec(p, 2)} → □%', p, '$p%');
  },
  speedSeconds: 5,
);

final ElemUnit unitG6Ratio = ElemUnit(
  id: 'g6-ratio',
  grade: 6,
  term: 1,
  title: '비와 비율',
  achievementCodes: const ['6수02-02', '6수02-03'],
  trees: [_g6Ratio, _g6Percent],
  applied: _g6RatioApplied,
);

// ─────────────────────────────────────────────────────────────
// 5. 여러 가지 그래프
// ─────────────────────────────────────────────────────────────

const List<List<String>> kGraphTopics = [
  ['봄', '여름', '가을', '겨울'],
  ['축구', '야구', '농구', '배구'],
  ['사과', '포도', '귤', '배'],
  ['버스', '지하철', '도보', '자전거'],
];

/// 합이 100인 백분율 4개(5의 배수).
List<int> percents4(Random r) {
  final a = rnd(r, 2, 8) * 5, b = rnd(r, 2, 6) * 5, c = rnd(r, 1, 4) * 5;
  final d = 100 - a - b - c;
  return [a, b, c, d];
}

final ElemTree _g6Graphs = conceptTree(
  id: '초6-그래프-01',
  title: '띠그래프와 원그래프',
  codes: const ['6수04-02'],
  summary: '전체에 대한 각 부분의 비율을 띠나 원 모양에 나타낸 그래프를 읽고 그려요.',
  intro: introScreen('좋아하는 계절 조사 결과를 전체에 대한 비율로 한눈에 보려면?',
      figure: const ElemRatioGraphFigure(['봄', '여름', '가을', '겨울'], [35, 25, 30, 10])),
  teach: [
    talk('띠그래프', '띠 모양에 나타내면요?', '띠그래프예요. 전체를 100%로 보고 각 항목의 백분율만큼 나눠요.',
        figure: const ElemRatioGraphFigure(['봄', '여름', '가을', '겨울'], [35, 25, 30, 10])),
    talk('원그래프', '원 모양에 나타내면요?', '원그래프예요. 원을 100칸으로 보고 백분율만큼 나눠요.',
        figure: const ElemRatioGraphFigure(['봄', '여름', '가을', '겨울'], [35, 25, 30, 10], pie: true)),
    talk('그리는 순서', '어떻게 그릴까요?', '자료를 백분율로 바꾸고, 합계가 100%인지 확인한 뒤 큰 것부터 나눠요.'),
  ],
  core: coreScreen('각 항목의 백분율 = 항목 수 ÷ 전체 수 × 100', '백분율의 합계는 100%'),
  check: checkScreen('띠그래프에서 30%를 차지하는 항목은 전체 200명 중 몇 명?', const ['30명', '60명', '6명'], 1, '200 × 0.3 = 60명이에요.'),
  stages: [
    stage('초6-그래프-01', 'compute', _c, '띠그래프 · 원그래프 읽기', 12, 'E6-GR-01-C', (r, i) {
      final labels = kGraphTopics[r.nextInt(kGraphTopics.length)];
      final ps = percents4(r);
      final fig = ElemRatioGraphFigure(labels, ps, pie: i.isOdd);
      final k = r.nextInt(4), k2 = (k + 1 + r.nextInt(3)) % 4;
      final total = pick(r, const [20, 40, 60, 80, 100, 200, 300, 400, 500]);
      return switch (i % 4) {
        0 => numQ('${labels[k]}의 비율은 몇 %일까요?', ps[k], '그래프에서 ${labels[k]} ${ps[k]}%', figure: fig),
        1 => numQ('조사한 사람이 $total명일 때 ${eulReul(labels[k])} 고른 사람은 몇 명일까요?', total * ps[k] ~/ 100,
            '$total × ${ps[k]}/100 = ${total * ps[k] ~/ 100}', figure: fig),
        2 => numQ('${waGwa(labels[k])} ${labels[k2]}의 비율의 차는 몇 %일까요?', (ps[k] - ps[k2]).abs(), '${max(ps[k], ps[k2])} − ${min(ps[k], ps[k2])}',
            figure: fig),
        _ => numQ('${waGwa(labels[k])} ${labels[k2]}의 비율을 합하면 몇 %일까요?', ps[k] + ps[k2], '${ps[k]} + ${ps[k2]} = ${ps[k] + ps[k2]}', figure: fig),
      };
    }),
    stage('초6-그래프-01', 'story', _c, '비율 그래프로 판단하기', 32, 'E6-GR-01-W', (r, i) {
      final first = rnd(r, 4, 9) * 5;
      final second = rnd(r, 3, 6) * 5;
      final third = rnd(r, 2, 4) * 5;
      final ps = [first, second, third, 100 - first - second - third];
      final total = rnd(r, 3, 14) * 20;
      final fig = ElemRatioGraphFigure(const ['버스', '지하철', '도보', '자전거'], ps, pie: i.isOdd);
      if (i % 3 == 0) {
        return numQ('한 사람은 통학 방법 하나만 골랐어요. 전체 $total명 중 버스나 지하철을 고른 학생은 몇 명일까요?',
            total * (first + second) ~/ 100, '두 항목은 겹치지 않아서 $first% + $second%를 구해요. 전체 $total명의 ${first + second}%를 구하면 ${total * (first + second) ~/ 100}명이에요.', figure: fig);
      }
      if (i % 3 == 1) {
        final ride = total * first ~/ 100;
        return numQ('버스를 고른 학생은 $ride명이에요. 조사에 답한 학생은 모두 몇 명일까요?',
            total, '버스는 전체의 $first%예요. $ride명을 $first%에 해당하는 부분으로 보고 $ride ÷ $first × 100 = $total명을 구해요.', figure: fig);
      }
      final switched = total * rnd(r, 1, 2) ~/ 20;
      return numQ('응답자 $total명 중 버스에서 도보로 바꾼 학생이 $switched명이에요. 다른 응답은 그대로예요. 바꾼 뒤 도보를 고른 학생은 전체의 몇 %일까요?',
          third + switched * 100 ~/ total, '전체 인원은 그대로예요. 도보의 기존 비율 $third%에 $switched ÷ $total × 100 = ${switched * 100 ~/ total}%를 더해요.', figure: fig);
    }),
  ],
);

final ElemTree _g6GraphApplied = appliedTree(
  id: '초6-그래프-응용',
  title: '여러 가지 그래프 응용·심화',
  codes: const ['6수04-02', '6수04-03'],
  summary: '그래프의 빈칸 구하기, 항목 수로 백분율 만들기, 알맞은 그래프 고르기를 풀어요.',
  remember: '백분율의 합계는 100%',
  core: '비율 비교는 띠·원그래프, 변화는 꺾은선그래프, 양 비교는 막대그래프',
  typePrefix: 'E6-GRX',
  titles: const ['□ 안의 백분율', '백분율 만들기', '알맞은 그래프', '두 단계 해석', '시간 단축 도전'],
  blank: (r, i) {
    final labels = kGraphTopics[r.nextInt(kGraphTopics.length)];
    final ps = percents4(r);
    final k = r.nextInt(4);
    return numQ('${[for (var j = 0; j < 4; j++) '${labels[j]} ${j == k ? '□' : ps[j]}%'].join(', ')}일 때 □는?', ps[k], '100 − (나머지 합) = ${ps[k]}');
  },
  reverse: (r, i) {
    final total = pick(r, const [20, 25, 40, 50]);
    final part = rnd(r, 1, total - 1);
    return numQ('전체 $total명 중 $part명이 고른 항목은 띠그래프에서 몇 %를 차지할까요?', part * 100 ~/ total, '$part ÷ $total × 100 = ${part * 100 ~/ total}');
  },
  mix: (r, i) {
    const change = ['막대그래프', '그림그래프', '원그래프'];
    const ratio = ['꺾은선그래프', '막대그래프', '그림그래프'];
    const amount = ['꺾은선그래프', '띠그래프', '원그래프'];
    final cases = [
      ('하루 동안의 기온 변화', '꺾은선그래프', change, '시간에 따른 변화는 꺾은선그래프'),
      ('키우는 식물의 키 변화', '꺾은선그래프', change, '시간에 따른 변화는 꺾은선그래프'),
      ('우리 반 학생들이 좋아하는 과목의 비율', '원그래프', ratio, '전체에 대한 비율은 원그래프나 띠그래프'),
      ('한 달 용돈의 쓰임새 비율', '띠그래프', ratio, '전체에 대한 비율은 띠그래프나 원그래프'),
      ('반별 안경 쓴 학생 수 비교', '막대그래프', amount, '양의 크기 비교는 막대그래프'),
    ];
    final k = rnd(r, 2, 9);
    final (c, ans, wrongs, why) = cases[r.nextInt(cases.length)];
    return choiceQ(r, '$k모둠이 조사한 「$c」 자료를 나타내기에 알맞은 그래프는?', ans, [...wrongs]..shuffle(r), why, count: 4);
  },
  twoStep: (r, i) {
    final labels = kGraphTopics[r.nextInt(kGraphTopics.length)];
    final ps = percents4(r);
    final total = pick(r, const [200, 400, 500, 1000]);
    final k = r.nextInt(4);
    final sub = pick(r, const [20, 40, 50]);
    return numQ('$total명을 조사했더니 ${iGa(labels[k])} ${ps[k]}%였어요. 그중 $sub%가 학생이라면 ${eulReul(labels[k])} 고른 학생은 몇 명일까요?',
        total * ps[k] * sub ~/ 10000, '$total × ${ps[k]}/100 × $sub/100 = ${total * ps[k] * sub ~/ 10000}', figure: ElemRatioGraphFigure(labels, ps));
  },
  speed: (r, i) {
    final total = pick(r, const [100, 200, 300, 400, 500]), p = rnd(r, 1, 19) * 5;
    return numQ('$total명의 $p% → □명', total * p ~/ 100, '${total * p ~/ 100}');
  },
  speedSeconds: 6,
);

final ElemUnit unitG6Graph = ElemUnit(
  id: 'g6-graph',
  grade: 6,
  term: 1,
  title: '여러 가지 그래프',
  achievementCodes: const ['6수04-02', '6수04-03'],
  trees: [_g6Graphs],
  applied: _g6GraphApplied,
);

// ─────────────────────────────────────────────────────────────
// 6. 직육면체의 부피와 겉넓이
// ─────────────────────────────────────────────────────────────

final ElemTree _g6Surface = conceptTree(
  id: '초6-부피-01',
  title: '직육면체의 겉넓이',
  codes: const ['6수03-17'],
  summary: '여섯 면의 넓이를 모두 더해요. 마주 보는 세 쌍에서 한 면씩 골라 넓이를 더한 뒤 두 배 해도 돼요.',
  legacy: const ['E-SOL-03', 'E-SOL-01', 'E-SOL-02'],
  intro: introScreen('상자를 포장지로 빈틈없이 싸려면 포장지가 얼마나 필요할까요?', figure: const ElemCuboidFigure(w: '5cm', d: '3cm', h: '4cm')),
  teach: [
    talk('겉넓이', '여섯 면의 넓이의 합은요?', '겉넓이예요. 마주 보는 세 쌍에서 한 면씩 골라 넓이를 더한 뒤 두 배 해요.'),
    talk('계산', '가로 5, 세로 3, 높이 4이면요?', '(5 × 3 + 5 × 4 + 3 × 4) × 2 = 94cm²예요.', figure: const ElemCuboidFigure(w: '5cm', d: '3cm', h: '4cm')),
    talk('정육면체', '한 모서리 ■이면요?', '(■ × ■) × 6이에요.'),
  ],
  core: coreScreen('직육면체 겉넓이 = (가×세 + 가×높 + 세×높) × 2', '정육면체 겉넓이 = 한 면의 넓이 × 6'),
  check: checkScreen('한 모서리 3cm인 정육면체의 겉넓이는?', const ['27cm²', '54cm²', '36cm²'], 1, '9 × 6 = 54cm²예요.'),
  stages: [
    stage('초6-부피-01', 'compute', _c, '겉넓이 구하기', 14, 'E6-VOL-01-C', (r, i) {
      final w = rnd(r, 2, 15), d = rnd(r, 2, 12), h = rnd(r, 2, 12), s = rnd(r, 2, 20);
      return i % 3 == 2
          ? numQ('한 모서리가 ${s}cm인 정육면체의 겉넓이는 몇 cm²일까요?', 6 * s * s, '${times(s, s)} × 6 = ${6 * s * s}',
              figure: ElemCuboidFigure(w: '${s}cm', d: '${s}cm', h: '${s}cm', cube: true))
          : numQ('가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 직육면체의 겉넓이는 몇 cm²일까요?', 2 * (w * d + w * h + d * h),
              '(${w * d} + ${w * h} + ${d * h}) × 2 = ${2 * (w * d + w * h + d * h)}', figure: ElemCuboidFigure(w: '${w}cm', d: '${d}cm', h: '${h}cm'));
    }),
  ],
);

final ElemTree _g6Volume = conceptTree(
  id: '초6-부피-02',
  title: '직육면체의 부피',
  codes: const ['6수03-18', '6수03-19'],
  summary: '1cm³ 쌓기나무가 몇 개 들어가는지로 부피를 구하고, 1m³ = 1000000cm³를 알아요.',
  legacy: const ['E-SOL-05', 'E-SOL-18', 'E-SOL-06', 'E-SOL-07', 'E-SOL-09'],
  intro: introScreen('상자에 1cm³ 쌓기나무를 빈틈없이 넣으면 몇 개 들어갈까요?', figure: const ElemCuboidFigure(w: '4cm', d: '3cm', h: '2cm')),
  teach: [
    talk('1cm³', '한 모서리 1cm인 정육면체의 부피는요?', '1cm³, 1 세제곱센티미터라고 읽어요.'),
    talk('직육면체의 부피', '가로 4, 세로 3, 높이 2이면요?', '한 층에 4 × 3 = 12개, 2층이면 24개, 24cm³예요.', figure: const ElemCuboidFigure(w: '4cm', d: '3cm', h: '2cm')),
    talk('1m³', '한 모서리 1m인 정육면체는요?', '1m³ = 100 × 100 × 100 = 1000000cm³예요.'),
  ],
  core: coreScreen('직육면체 부피 = 가로 × 세로 × 높이', '정육면체 부피 = 한 모서리 × 한 모서리 × 한 모서리'),
  check: checkScreen('가로 5cm, 세로 2cm, 높이 3cm인 직육면체의 부피는?', const ['10cm³', '30cm³', '62cm³'], 1, '5 × 2 × 3 = 30cm³예요.'),
  stages: [
    stage('초6-부피-02', 'compute', _c, '부피 구하기', 12, 'E6-VOL-02-C', (r, i) {
      final w = rnd(r, 2, 15), d = rnd(r, 2, 12), h = rnd(r, 2, 12), s = rnd(r, 2, 15);
      return switch (i % 4) {
        0 || 1 => numQ('가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 직육면체의 부피는 몇 cm³일까요?', w * d * h, '$w × $d × $h = ${w * d * h}',
            figure: ElemCuboidFigure(w: '${w}cm', d: '${d}cm', h: '${h}cm')),
        2 => numQ('한 모서리가 ${s}cm인 정육면체의 부피는 몇 cm³일까요?', s * s * s, '$s × $s × $s = ${s * s * s}',
            figure: ElemCuboidFigure(w: '${s}cm', d: '${s}cm', h: '${s}cm', cube: true)),
        _ => () {
            final m = rnd(r, 2, 99);
            return numQ('$m m³는 몇 cm³일까요?', m * 1000000, '1m³ = 1000000cm³');
          }(),
      };
    }),
    ...upperWordStages('초6-부피-02', 'E6-VOL-02', (r, i) {
      final w = rnd(r, 10, 40), d = rnd(r, 10, 30), h = rnd(r, 5, 30);
      if (i % 2 == 0) {
        return WordSpec(
          prompt: '가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 상자 모양 어항에 물을 가득 채우면 물의 부피는 몇 cm³일까요?',
          answer: '${w * d * h}',
          explanation: '$w × $d × $h = ${w * d * h}',
          expr: '$w × $d × $h',
          wrongExprs: ['($w + $d + $h) × 4', '($w × $d + $w × $h + $d × $h) × 2', '$w × $d'],
          figure: ElemCuboidFigure(w: '${w}cm', d: '${d}cm', h: '${h}cm'),
          hint: '안을 채우는 양은 부피',
        );
      }
      return WordSpec(
        prompt: '가로 ${w}cm, 세로 ${d}cm, 높이 ${h}cm인 상자의 겉면을 모두 포장지로 싸려고 해요. 포장지는 적어도 몇 cm² 필요할까요?',
        answer: '${2 * (w * d + w * h + d * h)}',
        explanation: '(${w * d} + ${w * h} + ${d * h}) × 2 = ${2 * (w * d + w * h + d * h)}',
        expr: '($w × $d + $w × $h + $d × $h) × 2',
        wrongExprs: ['$w × $d × $h', '($w + $d + $h) × 4', '$w × $d × 6'],
        figure: ElemCuboidFigure(w: '${w}cm', d: '${d}cm', h: '${h}cm'),
        hint: '겉을 싸는 양은 겉넓이',
      );
    }),
  ],
);

final ElemTree _g6VolApplied = appliedTree(
  id: '초6-부피-응용',
  title: '직육면체의 부피와 겉넓이 응용·심화',
  codes: const ['6수03-17', '6수03-18', '6수03-19'],
  summary: '부피로 모서리 구하기, 물에 넣은 돌의 부피, 쌓기나무 개수를 풀어요.',
  legacy: const ['E-SOL-10', 'E-SOL-11', 'E-SOL-12'],
  remember: '부피 = 가로 × 세로 × 높이',
  core: '늘어난 물의 부피 = 넣은 물체의 부피',
  typePrefix: 'E6-VOLX',
  titles: const ['□ 안의 길이', '부피로 모서리 구하기', '물에 넣은 돌', '쌓기나무로 채우기', '시간 단축 도전'],
  blank: (r, i) {
    final w = rnd(r, 2, 15), d = rnd(r, 2, 12), h = rnd(r, 2, 12);
    return numQ('$w × $d × □ = ${w * d * h}', h, '${w * d * h} ÷ ${w * d} = $h');
  },
  reverse: (r, i) {
    final s = rnd(r, 2, 30);
    return i.isEven
        ? numQ('겉넓이가 ${6 * s * s}cm²인 정육면체의 부피는 몇 cm³일까요?', s * s * s, '한 면 ${s * s}, 한 모서리 $s, 부피 ${s * s * s}')
        : numQ('부피가 ${s * s * s}cm³인 정육면체의 한 모서리는 몇 cm일까요?', s, '$s × $s × $s = ${s * s * s}');
  },
  mix: (r, i) {
    final w = rnd(r, 10, 30), d = rnd(r, 10, 25), up = rnd(r, 1, 6);
    return numQ('가로 ${w}cm, 세로 ${d}cm인 직육면체 수조에 돌을 넣었더니 물의 높이가 ${up}cm 올라갔어요. 돌의 부피는 몇 cm³일까요?', w * d * up,
        '$w × $d × $up = ${w * d * up}', figure: ElemCuboidFigure(w: '${w}cm', d: '${d}cm', h: '?'));
  },
  twoStep: (r, i) {
    final k = pick(r, const [2, 3, 4, 5]), a = rnd(r, 2, 6), b = rnd(r, 2, 6), c = rnd(r, 2, 6);
    return numQ('가로 ${a * k}cm, 세로 ${b * k}cm, 높이 ${c * k}cm인 상자에 한 모서리 ${k}cm인 정육면체 쌓기나무를 빈틈없이 채우면 몇 개 들어갈까요?', a * b * c,
        '가로 $a개, 세로 $b개, 높이 $c개 → ${a * b * c}개');
  },
  speed: (r, i) {
    final w = rnd(r, 2, 10), d = rnd(r, 2, 10), h = rnd(r, 2, 10);
    return numQ('$w × $d × $h = □', w * d * h, '${w * d * h}');
  },
  speedSeconds: 6,
);

final ElemUnit unitG6Volume = ElemUnit(
  id: 'g6-volume',
  grade: 6,
  term: 1,
  title: '직육면체의 부피와 겉넓이',
  achievementCodes: const ['6수03-17', '6수03-18', '6수03-19'],
  trees: [_g6Surface, _g6Volume],
  applied: _g6VolApplied,
);
