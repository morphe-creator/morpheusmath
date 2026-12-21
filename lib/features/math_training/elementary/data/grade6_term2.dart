/// 초6 2학기: 분수의 나눗셈 · 공간과 입체 · 소수의 나눗셈 · 비례식과 비례배분 · 원의 둘레와 넓이 · 원기둥, 원뿔, 구.
///
/// 근거: 경기도교육청 2026 초5~6 1·2학기 수업·평가계획 예시의 성취기준-단원 연결표(6-2 열),
/// 별책 8 5~6학년군 성취기준. 단원 안 트리 순서는 근거 자료에 없어 성취기준 문장 순서와
/// 기존 레벨(E-FD, E-SOL, E-DD, E-RT, E-CIR)에 맞춘 앱 설계다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade3_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade5_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = kCompute;

/// 1..d-1 중 d와 서로소인 분자 (기약분수만 문제에 나오게).
int _cop(Random r, int d) {
  var n = rnd(r, 1, d - 1);
  while (gcdInt(n, d) != 1) {
    n = n % (d - 1) + 1;
  }
  return n;
}

/// ▲/■ 의 역수 표기 (분자가 1이면 자연수).
String _inv(int n, int d) => n == 1 ? '$d' : fr(d, n);

// ─────────────────────────────────────────────────────────────
// 1. 분수의 나눗셈 (2학기)
// ─────────────────────────────────────────────────────────────

final ElemTree _g6FracDivSame = conceptTree(
  id: '초6-분나2-01',
  title: '분모가 같은 분수의 나눗셈',
  codes: const ['6수01-11'],
  summary: '분모가 같으면 분자끼리 나누고, (자연수) ÷ (분수)는 몇 번 들어가는지로 생각해요.',
  legacy: const ['E-FD-01'],
  intro: introScreen('6/7 안에 2/7이 몇 번 들어갈까요?', figure: const ElemFractionFigure(6, 7)),
  teach: [
    talk('분모가 같으면', '6/7 ÷ 2/7은요?', '1/7이 6개를 1/7이 2개씩 묶으면 3묶음, 6 ÷ 2 = 3이에요.', figure: const ElemFractionFigure(6, 7)),
    talk('나누어떨어지지 않으면', '5/9 ÷ 2/9는요?', '5 ÷ 2 = 5/2 = 2와 1/2이에요.'),
    talk('(자연수) ÷ (분수)', '6 ÷ 2/3은요?', '2/3이 6 안에 몇 번? 6 ÷ 2 × 3 = 9예요.', why: '1 안에 1/3이 3번, 2/3은 1.5번이에요.'),
  ],
  core: coreScreen('▲/■ ÷ ●/■ = ▲ ÷ ●', '● ÷ ▲/■ = ● ÷ ▲ × ■'),
  check: checkScreen('8/11 ÷ 4/11 = ?', const ['2', '32/11', '1/2'], 0, '8 ÷ 4 = 2예요.'),
  stages: [
    stage('초6-분나2-01', 'compute', _c, '분모가 같은 나눗셈', 12, 'E6-FD-11-C', (r, i) {
      final d = rnd(r, 3, 15);
      return switch (i % 3) {
        0 => () {
            final b = rnd(r, 1, 4), q = rnd(r, 2, 4);
            var dd = b * q + rnd(r, 1, 10);
            while (gcdInt(b * q, dd) != 1 || gcdInt(b, dd) != 1) {
              dd++;
            }
            return numQ('${fr(b * q, dd)} ÷ ${fr(b, dd)} = ?', q, '${b * q} ÷ $b = $q');
          }(),
        1 => () {
            final a = _cop(r, d), b = _cop(r, d);
            return fracAnyQ(r, '${fr(a, d)} ÷ ${fr(b, d)} = ?', a, b, '$a ÷ $b = ${frMixedS(a, b)}');
          }(),
        _ => () {
            final n = _cop(r, d), k = rnd(r, 1, 6);
            final w = n * k;
            return numQ('$w ÷ ${fr(n, d)} = ?', k * d, '$w ÷ $n × $d = ${k * d}');
          }(),
      };
    }),
  ],
);

final ElemTree _g6FracDivAny = conceptTree(
  id: '초6-분나2-02',
  title: '분모가 다른 (분수) ÷ (분수)',
  codes: const ['6수01-11'],
  summary: '통분해서 분자끼리 나누거나, 나누는 분수의 분모와 분자를 바꾸어 곱해요.',
  legacy: const ['E-FD-04', 'E-FD-05', 'E-FD-06'],
  intro: introScreen('3/4 L를 1/8 L씩 담으면 몇 컵일까요?'),
  teach: [
    talk('통분해서', '3/4 ÷ 1/8은요?', '6/8 ÷ 1/8 = 6 ÷ 1 = 6이에요.'),
    talk('곱셈으로 바꾸기', '2/3 ÷ 4/5는요?', '÷ 4/5는 × 5/4와 같아요. 2/3 × 5/4 = 10/12 = 5/6이에요.', why: '나누는 수의 분모와 분자를 바꾸어 곱해요.'),
    talk('대분수의 나눗셈', '1과 1/2 ÷ 3/4은요?', '3/2 × 4/3 = 2예요.'),
  ],
  core: coreScreen('▲/■ ÷ ●/◆ = ▲/■ × ◆/●', '대분수는 가분수로 바꾸어요.'),
  check: checkScreen('1/2 ÷ 1/6 = ?', const ['1/12', '3', '1/3'], 1, '1/2 × 6 = 3이에요.'),
  stages: [
    stage('초6-분나2-02', 'compute', _c, '분수 ÷ 분수', 14, 'E6-FD-12-C', (r, i) {
      final b = rnd(r, 2, 10), a = _cop(r, b), d = rnd(r, 2, 10), c = _cop(r, d);
      if (i % 3 == 2) {
        final w = rnd(r, 1, 3);
        return fracAnyQ(r, '${mixed(w, a, b)} ÷ ${fr(c, d)} = ?', (w * b + a) * d, b * c, '${fr(w * b + a, b)} × ${_inv(c, d)} = ${frMixedS((w * b + a) * d, b * c)}');
      }
      return fracAnyQ(r, '${fr(a, b)} ÷ ${fr(c, d)} = ?', a * d, b * c, '${fr(a, b)} × ${_inv(c, d)} = ${frMixedS(a * d, b * c)}');
    }),
    ...upperWordStages('초6-분나2-02', 'E6-FD-12', (r, i) {
      final unitD = pick(r, const [4, 5, 6, 8, 10]), unitN = 1, k = rnd(r, 2, 9);
      final total = unitN * k;
      final g = gcdInt(total, unitD);
      if (i % 2 == 0) {
        return WordSpec(
          prompt: '주스 ${frMixedS(total, unitD)} L를 한 컵에 ${fr(unitN, unitD)} L씩 담으면 몇 컵이 될까요?',
          answer: '$k',
          explanation: '${fr(total ~/ g, unitD ~/ g)} ÷ ${fr(unitN, unitD)} = $k',
          expr: '${frMixedS(total, unitD)} ÷ ${fr(unitN, unitD)}',
          wrongExprs: ['${frMixedS(total, unitD)} × ${fr(unitN, unitD)}', '${fr(unitN, unitD)} ÷ ${frMixedS(total, unitD)}', '${frMixedS(total, unitD)} − ${fr(unitN, unitD)}'],
          hint: '몇 번 들어가는지는 나눗셈이에요.',
        );
      }
      final b = rnd(r, 2, 9), a = _cop(r, b), d = rnd(r, 2, 9), c = _cop(r, d);
      return WordSpec(
        prompt: '${fr(c, d)} m²의 벽을 칠하는 데 페인트 ${fr(a, b)} L가 들었어요. 1m²를 칠하는 데 드는 페인트는 몇 L일까요?',
        answer: frS(a * d, b * c),
        explanation: '${fr(a, b)} ÷ ${fr(c, d)} = ${frS(a * d, b * c)}',
        expr: '${fr(a, b)} ÷ ${fr(c, d)}',
        wrongExprs: ['${fr(c, d)} ÷ ${fr(a, b)}', '${fr(a, b)} × ${fr(c, d)}', '${fr(a, b)} + ${fr(c, d)}'],
        hint: '1m²당 양 = 페인트 양 ÷ 넓이',
      );
    }),
  ],
);

final ElemTree _g6FracDiv2Applied = appliedTree(
  id: '초6-분나2-응용',
  title: '분수의 나눗셈 응용·심화(2학기)',
  codes: const ['6수01-11'],
  summary: '□가 있는 식, 바르게 계산하기, 1시간 동안 간 거리 문제를 풀어요.',
  legacy: const ['E-FD-04', 'E-FD-05', 'E-FD-06'],
  remember: '÷ ●/◆ = × ◆/●',
  core: '1에 해당하는 양 = 주어진 양 ÷ 분수',
  typePrefix: 'E6-FD2X',
  titles: const ['□ 안의 분수', '바르게 계산하기', '1에 해당하는 양', '두 단계 문장제', '시간 단축 도전'],
  blank: (r, i) {
    final b = rnd(r, 2, 9), a = _cop(r, b), k = rnd(r, 2, 9);
    return fracAnyQ(r, '□ × ${fr(a, b)} = $k', k * b, a, '$k ÷ ${fr(a, b)} = ${frMixedS(k * b, a)}');
  },
  reverse: (r, i) {
    final b = rnd(r, 2, 9), a = _cop(r, b), x = rnd(r, 2, 12) * a;
    return fracAnyQ(r, '어떤 수에 ${eulReul(fr(a, b))} 곱해야 할 것을 잘못하여 나누었더니 ${iGa(x * b ~/ a)} 되었어요. 바르게 계산하면?', x * a, b,
        '어떤 수 $x, $x × ${fr(a, b)} = ${frMixedS(x * a, b)}');
  },
  mix: (r, i) {
    final d = pick(r, const [2, 3, 4, 5, 6]), n = _cop(r, d), speed = rnd(r, 2, 30) * n;
    return numQ('${fr(n, d)}시간 동안 ${speed}km를 달렸어요. 같은 빠르기로 1시간 동안 몇 km를 달릴까요?', speed * d ~/ n,
        '$speed ÷ ${fr(n, d)} = ${speed * d ~/ n}');
  },
  twoStep: (r, i) {
    final d = pick(r, const [3, 4, 5, 6]), n = _cop(r, d), whole = rnd(r, 2, 12) * d;
    final part = whole * n ~/ d;
    return numQ('어떤 끈의 ${iGa(fr(n, d))} ${part}m예요. 끈 전체의 길이는 몇 m일까요?', whole, '$part ÷ ${fr(n, d)} = $whole');
  },
  speed: (r, i) {
    final d = rnd(r, 2, 12), k = rnd(r, 2, 9);
    return numQ('$k ÷ ${fr(1, d)} = □', k * d, '${k * d}');
  },
  speedSeconds: 5,
);

final ElemUnit unitG6FracDiv2 = ElemUnit(
  id: 'g6-fracdiv2',
  grade: 6,
  term: 2,
  title: '분수의 나눗셈',
  achievementCodes: const ['6수01-11'],
  trees: [_g6FracDivSame, _g6FracDivAny],
  applied: _g6FracDiv2Applied,
);

// ─────────────────────────────────────────────────────────────
// 2. 공간과 입체
// ─────────────────────────────────────────────────────────────

/// 위에서 본 모양 각 칸에 쌓은 쌓기나무 수. rows × cols, 칸마다 1..maxH.
List<List<int>> _stacks(Random r, int rows, int cols, int maxH) => [
      for (var y = 0; y < rows; y++) [for (var x = 0; x < cols; x++) rnd(r, 1, maxH)],
    ];

ElemTableFigure _topView(List<List<int>> g, {int? blankRow, int? blankCol}) => ElemTableFigure(
      ['위에서 본 모양', for (var x = 0; x < g.first.length; x++) '${x + 1}열'],
      [
        for (var y = 0; y < g.length; y++) ['${y + 1}줄(앞에서 ${g.length - y}번째)', for (final v in g[y]) '$v'],
      ],
      blankRow: blankRow,
      blankCol: blankCol,
      caption: '칸의 수는 그 자리에 쌓은 쌓기나무 개수',
    );

int _sum(List<List<int>> g) => g.fold(0, (s, row) => s + row.fold(0, (a, b) => a + b));
List<int> _frontHeights(List<List<int>> g) => [for (var x = 0; x < g.first.length; x++) g.map((row) => row[x]).reduce(max)];
List<int> _sideHeights(List<List<int>> g) => [for (final row in g) row.reduce(max)];

final ElemTree _g6StackCount = conceptTree(
  id: '초6-공간-01',
  title: '쌓기나무의 개수',
  codes: const ['6수03-09'],
  summary: '위에서 본 모양에 쌓은 개수를 쓰면 쌓기나무 수를 정확히 셀 수 있어요.',
  legacy: const ['E-SOL-17'],
  intro: introScreen('보이지 않는 쌓기나무까지 정확히 세려면 어떻게 할까요?',
      figure: _topView(const [
        [2, 1],
        [3, 1],
      ])),
  teach: [
    talk('위에서 본 모양에 수 쓰기', '칸마다 몇 개씩 쌓았는지 써요.', '2, 1, 3, 1이면 모두 2 + 1 + 3 + 1 = 7개예요.'),
    talk('층별로 세기', '1층, 2층, 3층으로 나누어 세도 돼요.', '1층 4개, 2층 2개, 3층 1개, 모두 7개예요.'),
    talk('숨은 쌓기나무', '뒤쪽에 가려진 것도 있어요.', '위에서 본 모양의 수를 쓰면 가려진 것도 빠짐없이 세요.'),
  ],
  core: coreScreen('쌓기나무 수 = 위에서 본 모양 칸의 수를 모두 더한 값', '층별로 세어 더해도 같아요.'),
  check: checkScreen('위에서 본 모양의 칸에 1, 2, 2가 쓰여 있으면 쌓기나무는 몇 개일까요?', const ['3', '5', '4'], 1, '1 + 2 + 2 = 5개예요.'),
  stages: [
    stage('초6-공간-01', 'compute', _c, '쌓기나무 세기', 14, 'E6-SOL-17-C', (r, i) {
      final rows = rnd(r, 2, 3), cols = rnd(r, 2, 4);
      final g = _stacks(r, rows, cols, 4);
      if (i % 3 == 2) {
        final layer = rnd(r, 2, 3);
        final n = g.fold(0, (s, row) => s + row.where((v) => v >= layer).length);
        return numQ('표처럼 쌓았을 때 $layer층에 있는 쌓기나무는 몇 개일까요?', n, '$layer 이상인 칸의 수 = $n개', figure: _topView(g));
      }
      final total = _sum(g);
      return numQ('표처럼 쌓은 쌓기나무는 모두 몇 개일까요?', total, '칸의 수를 모두 더하면 $total개', figure: _topView(g));
    }),
  ],
);

final ElemTree _g6StackView = conceptTree(
  id: '초6-공간-02',
  title: '앞과 옆에서 본 모양',
  codes: const ['6수03-10'],
  summary: '앞에서 보면 열마다 가장 높은 층, 옆에서 보면 줄마다 가장 높은 층이 보여요.',
  legacy: const ['E-SOL-17'],
  intro: introScreen('앞에서 보면 몇 층으로 보일까요?',
      figure: _topView(const [
        [1, 3],
        [2, 1],
      ])),
  teach: [
    talk('앞에서 본 모양', '열마다 무엇을 보나요?', '같은 열에서 가장 높은 수만큼 보여요. 1열은 2층, 2열은 3층이에요.'),
    talk('옆에서 본 모양', '줄마다 무엇을 보나요?', '같은 줄에서 가장 높은 수만큼 보여요.'),
    talk('보이는 면의 칸 수', '앞에서 본 모양은 몇 칸일까요?', '열마다 가장 높은 수를 더하면 2 + 3 = 5칸이에요.'),
  ],
  core: coreScreen('앞에서 본 모양 = 열마다 가장 큰 수', '옆에서 본 모양 = 줄마다 가장 큰 수'),
  check: checkScreen('한 열의 칸에 2, 4가 쓰여 있으면 앞에서 볼 때 그 열은 몇 층일까요?', const ['2층', '6층', '4층'], 2, '가장 큰 수 4만큼 보여요.'),
  stages: [
    stage('초6-공간-02', 'compute', _c, '앞과 옆에서 본 모양', 15, 'E6-SOL-18-C', (r, i) {
      final rows = rnd(r, 2, 3), cols = rnd(r, 2, 4);
      final g = _stacks(r, rows, cols, 5);
      return switch (i % 3) {
        0 => () {
            final x = rnd(r, 0, cols - 1);
            final h = _frontHeights(g)[x];
            return numQ('앞에서 본 모양에서 ${x + 1}열은 몇 층으로 보일까요?', h, '${x + 1}열에서 가장 큰 수 $h', figure: _topView(g));
          }(),
        1 => () {
            final n = _frontHeights(g).reduce((a, b) => a + b);
            return numQ('앞에서 본 모양은 정사각형 몇 칸으로 보일까요?', n, '열마다 가장 큰 수를 더하면 $n칸', figure: _topView(g));
          }(),
        _ => () {
            final n = _sideHeights(g).reduce((a, b) => a + b);
            return numQ('옆에서 본 모양은 정사각형 몇 칸으로 보일까요?', n, '줄마다 가장 큰 수를 더하면 $n칸', figure: _topView(g));
          }(),
      };
    }),
  ],
);

final ElemTree _g6SpaceApplied = appliedTree(
  id: '초6-공간-응용',
  title: '공간과 입체 응용·심화',
  codes: const ['6수03-09', '6수03-10'],
  summary: '빈칸의 개수, 직육면체를 만드는 데 더 필요한 개수, 층별 개수 문제를 풀어요.',
  legacy: const ['E-SOL-17'],
  remember: '위에서 본 모양 칸의 수를 더하면 전체 개수',
  core: '앞은 열마다, 옆은 줄마다 가장 큰 수',
  typePrefix: 'E6-SPCX',
  titles: const ['빈칸의 개수', '더 필요한 쌓기나무', '보이는 칸 수', '두 단계 개수', '시간 단축 도전'],
  blank: (r, i) {
    final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 4), 5);
    final by = rnd(r, 0, g.length - 1), bx = rnd(r, 0, g.first.length - 1);
    final total = _sum(g);
    return numQ('모두 $total개를 쌓았어요. 빈칸에 쌓은 쌓기나무는 몇 개일까요?', g[by][bx], '$total − (나머지 칸의 합 ${total - g[by][bx]}) = ${g[by][bx]}',
        figure: _topView(g, blankRow: by, blankCol: bx + 1));
  },
  reverse: (r, i) {
    final rows = rnd(r, 2, 3), cols = rnd(r, 2, 4);
    final g = _stacks(r, rows, cols, 4);
    final h = g.expand((row) => row).reduce(max);
    final need = rows * cols * h - _sum(g);
    return numQ('쌓기나무를 더 쌓아 가로 $cols, 세로 $rows, 높이 $h인 직육면체를 만들려면 몇 개가 더 필요할까요?', need,
        '$cols × $rows × $h = ${cols * rows * h}, ${cols * rows * h} − ${_sum(g)} = $need', figure: _topView(g));
  },
  mix: (r, i) {
    final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 4), 5);
    final f = _frontHeights(g).reduce((a, b) => a + b), s = _sideHeights(g).reduce((a, b) => a + b);
    return numQ('앞에서 본 모양과 옆에서 본 모양의 정사각형은 모두 몇 칸일까요?', f + s, '앞 $f칸 + 옆 $s칸 = ${f + s}칸', figure: _topView(g));
  },
  twoStep: (r, i) {
    final g = _stacks(r, rnd(r, 2, 3), rnd(r, 2, 4), 4);
    final one = g.fold(0, (s, row) => s + row.where((v) => v == 1).length);
    final total = _sum(g);
    return numQ('표처럼 쌓은 뒤 1개만 쌓은 칸의 쌓기나무를 모두 뺐어요. 남은 쌓기나무는 몇 개일까요?', total - one, '$total − $one = ${total - one}',
        figure: _topView(g));
  },
  speed: (r, i) {
    final g = _stacks(r, 2, rnd(r, 2, 3), 6);
    return numQ('쌓기나무는 모두 몇 개?', _sum(g), '칸의 합 ${_sum(g)}', figure: _topView(g));
  },
  speedSeconds: 8,
);

final ElemUnit unitG6Space = ElemUnit(
  id: 'g6-space',
  grade: 6,
  term: 2,
  title: '공간과 입체',
  achievementCodes: const ['6수03-09', '6수03-10'],
  trees: [_g6StackCount, _g6StackView],
  applied: _g6SpaceApplied,
);

// ─────────────────────────────────────────────────────────────
// 3. 소수의 나눗셈 (2학기)
// ─────────────────────────────────────────────────────────────

final ElemTree _g6DecByDec = conceptTree(
  id: '초6-소나2-01',
  title: '(소수) ÷ (소수)',
  codes: const ['6수01-15'],
  summary: '나누는 수와 나누어지는 수의 소수점을 똑같이 옮겨 자연수의 나눗셈으로 바꿔요.',
  legacy: const ['E-DD-02'],
  intro: introScreen('리본 4.8m를 0.6m씩 자르면 몇 도막일까요?'),
  teach: [
    talk('10배씩 하기', '4.8 ÷ 0.6은요?', '둘 다 10배 하면 48 ÷ 6 = 8이에요.', why: '나누어지는 수와 나누는 수에 같은 수를 곱해도 몫은 같아요.'),
    talk('자릿수가 다르면', '3.42 ÷ 1.8은요?', '나누는 수가 자연수가 되게 둘 다 10배, 34.2 ÷ 18 = 1.9예요.'),
    talk('(자연수) ÷ (소수)', '12 ÷ 1.5는요?', '120 ÷ 15 = 8이에요.'),
  ],
  core: coreScreen('소수점을 같은 자리만큼 오른쪽으로', '나누는 수를 자연수로 만들어요.'),
  check: checkScreen('2.56 ÷ 0.32 = ?', const ['0.8', '8', '80'], 1, '256 ÷ 32 = 8이에요.'),
  stages: [
    stage('초6-소나2-01', 'compute', _c, '소수 ÷ 소수', 14, 'E6-DD-11-C', (r, i) {
      final q = rnd(r, 2, 9);
      return switch (i % 3) {
        0 => () {
            final b = rnd(r, 2, 9);
            return numQ('${dec(b * q, 1)} ÷ ${dec(b, 1)} = ?', q, '${b * q} ÷ $b = $q');
          }(),
        1 => () {
            var b = rnd(r, 11, 99);
            if (b % 10 == 0) b++;
            return numQ('${dec(b * q, 2)} ÷ ${dec(b, 2)} = ?', q, '${b * q} ÷ $b = $q');
          }(),
        _ => () {
            var b = rnd(r, 11, 49);
            if (b % 10 == 0) b++;
            final w = b * q;
            final ok = w % 10 == 0;
            return ok
                ? numQ('${w ~/ 10} ÷ ${dec(b, 1)} = ?', q, '$w ÷ $b = $q')
                : numQ('${dec(w, 1)} ÷ ${dec(b, 1)} = ?', q, '$w ÷ $b = $q');
          }(),
      };
    }),
  ],
);

final ElemTree _g6DecQuot = conceptTree(
  id: '초6-소나2-02',
  title: '몫의 반올림과 나머지',
  codes: const ['6수01-15'],
  summary: '몫이 소수로 나오면 소수점을 맞추고, 필요하면 반올림하거나 나머지를 구해요.',
  legacy: const ['E-DD-02', 'E-DD-03'],
  intro: introScreen('쌀 13.5kg을 2kg씩 담으면 몇 봉지가 되고 몇 kg이 남을까요?'),
  teach: [
    talk('몫이 소수', '5.12 ÷ 3.2는요?', '51.2 ÷ 32 = 1.6이에요.'),
    talk('반올림', '7 ÷ 3을 반올림하여 소수 첫째 자리까지 나타내면?', '2.33…에서 둘째 자리 3을 버려 2.3이에요.'),
    talk('나머지', '13.5 ÷ 2의 몫을 자연수까지 구하면?', '6봉지, 남는 양은 13.5 − 12 = 1.5kg이에요.', why: '나머지의 소수점은 나누어지는 수의 소수점 위치 그대로예요.'),
  ],
  core: coreScreen('몫의 소수점은 옮긴 소수점 위치에', '반올림은 구하려는 자리 바로 아래 자리를 봐요.'),
  check: checkScreen('11 ÷ 6을 반올림하여 소수 첫째 자리까지 나타내면?', const ['1.8', '1.9', '1.83'], 0, '1.83…에서 1.8이에요.'),
  stages: [
    stage('초6-소나2-02', 'compute', _c, '몫이 소수 · 반올림', 15, 'E6-DD-12-C', (r, i) {
      return switch (i % 3) {
        0 => () {
            var q = rnd(r, 11, 99);
            if (q % 10 == 0) q++;
            final b = rnd(r, 11, 49);
            return strQ('${dec(b * q, 2)} ÷ ${dec(b, 1)} = ?', dec(q, 1), '${dec(b * q, 1)} ÷ $b = ${dec(q, 1)}');
          }(),
        1 => () {
            final b = pick(r, const [3, 6, 7, 9, 11, 12]);
            var a = rnd(r, b + 1, b * 9);
            if (a % b == 0) a++;
            final v = (a * 100 ~/ b + 5) ~/ 10;
            return strQ('$a ÷ $b의 몫을 반올림하여 소수 첫째 자리까지 나타내면?', dec(v, 1), '${dec(a * 100 ~/ b, 2)}… → ${dec(v, 1)}');
          }(),
        _ => () {
            final b = rnd(r, 2, 9), q = rnd(r, 2, 12), rem = rnd(r, 1, b * 10 - 1);
            final remV = rem % 10 == 0 ? rem + 1 : rem;
            final w = b * q * 10 + remV;
            return strQ('${dec(w, 1)} ÷ $b의 몫을 자연수까지 구할 때 남는 수는?', dec(remV, 1), '몫 $q, ${dec(w, 1)} − ${b * q} = ${dec(remV, 1)}');
          }(),
      };
    }),
    ...upperWordStages('초6-소나2-02', 'E6-DD-12', (r, i) {
      final b = rnd(r, 2, 5), q = rnd(r, 3, 15);
      var rem = rnd(r, 1, b * 10 - 1);
      if (rem % 10 == 0) rem++;
      final w = b * q * 10 + rem;
      final t = pick(r, const [('쌀', 'kg', '봉지'), ('물', 'L', '병'), ('밀가루', 'kg', '통'), ('식용유', 'L', '병')]);
      return WordSpec(
        prompt: '${t.$1} ${eulReul('${dec(w, 1)}${t.$2}')} 한 ${t.$3}에 $b${t.$2}씩 담으려고 해요. 몇 ${t.$3}까지 가득 담을 수 있을까요?',
        answer: '$q',
        explanation: '${dec(w, 1)} ÷ $b = $q … ${dec(rem, 1)}',
        expr: '${dec(w, 1)} ÷ $b',
        wrongExprs: ['${dec(w, 1)} × $b', '${dec(w, 1)} − $b', '$b ÷ ${dec(w, 1)}'],
        hint: '몇 번 담을 수 있는지는 나눗셈의 몫이에요.',
      );
    }),
  ],
);

final ElemTree _g6DecDiv2Applied = appliedTree(
  id: '초6-소나2-응용',
  title: '소수의 나눗셈 응용·심화(2학기)',
  codes: const ['6수01-15'],
  summary: '□가 있는 식, 잘못 계산한 수, 몫과 나머지 문제를 풀어요.',
  legacy: const ['E-DD-02', 'E-DD-03'],
  remember: '소수점을 같은 자리만큼 옮겨 나눠요.',
  core: '나누어지는 수 = 나누는 수 × 몫 + 나머지',
  typePrefix: 'E6-DD2X',
  titles: const ['□ 안의 소수', '바르게 계산하기', '몫과 나머지', '두 단계 문장제', '시간 단축 도전'],
  blank: (r, i) {
    var b = rnd(r, 11, 99);
    if (b % 10 == 0) b++;
    final q = rnd(r, 2, 30);
    return strQ('□ ÷ ${dec(b, 1)} = $q', dec(b * q, 1), '$q × ${dec(b, 1)} = ${dec(b * q, 1)}');
  },
  reverse: (r, i) {
    final b = rnd(r, 2, 9), x = rnd(r, 11, 99) * b;
    return strQ('어떤 수에 ${eulReul(dec(b, 1))} 곱해야 할 것을 잘못하여 나누었더니 ${iGa('${x ~/ b * 10}')} 되었어요. 바르게 계산하면?', dec(x * b, 1),
        '어떤 수 = ${x ~/ b * 10} × ${dec(b, 1)} = $x, $x × ${dec(b, 1)} = ${dec(x * b, 1)}');
  },
  mix: (r, i) {
    final b = rnd(r, 2, 9);
    var w = rnd(r, 101, 999);
    if (w % 10 == 0) w++;
    if (w % b == 0) w++;
    final q = w ~/ (b * 10), rem = w - q * b * 10;
    return strQ('철사 ${dec(w, 1)}m를 ${b}m씩 자르면 몇 m가 남을까요?', dec(rem, 1), '${dec(w, 1)} ÷ $b = $q … ${dec(rem, 1)}');
  },
  twoStep: (r, i) {
    final per = rnd(r, 11, 30), dist = rnd(r, 2, 20) * per;
    final price = rnd(r, 15, 19) * 100;
    return numQ('자동차가 ${dec(per, 1)}km를 가는 데 휘발유 0.1L가 들어요. ${dec(dist, 1)}km를 가려면 휘발유값은 몇 원일까요? (1L에 $price원)', dist ~/ per * price ~/ 10,
        '${dec(dist, 1)} ÷ ${dec(per, 1)} = ${dist ~/ per}, 0.1L × ${dist ~/ per} = ${dec(dist ~/ per, 1)}L, ${dec(dist ~/ per, 1)} × $price = ${dist ~/ per * price ~/ 10}');
  },
  speed: (r, i) {
    final b = rnd(r, 2, 9), q = rnd(r, 2, 30);
    return numQ('${dec(b * q, 1)} ÷ ${dec(b, 1)} = □', q, '${b * q} ÷ $b = $q');
  },
  speedSeconds: 6,
);

final ElemUnit unitG6DecDiv2 = ElemUnit(
  id: 'g6-decdiv2',
  grade: 6,
  term: 2,
  title: '소수의 나눗셈',
  achievementCodes: const ['6수01-15'],
  trees: [_g6DecByDec, _g6DecQuot],
  applied: _g6DecDiv2Applied,
);

// ─────────────────────────────────────────────────────────────
// 4. 비례식과 비례배분
// ─────────────────────────────────────────────────────────────

final ElemTree _g6RatioProp = conceptTree(
  id: '초6-비례-01',
  title: '비의 성질과 간단한 자연수의 비',
  codes: const ['6수02-04'],
  summary: '전항과 후항에 0이 아닌 같은 수를 곱하거나 나누어도 비율은 같아요.',
  legacy: const ['E-RT-03', 'E-RT-04', 'E-RT-06'],
  intro: introScreen('12 : 18과 2 : 3은 비율이 같을까요?'),
  teach: [
    talk('비의 성질', '2 : 3의 전항과 후항에 6을 곱하면?', '12 : 18이에요. 비율은 똑같이 2/3예요.'),
    talk('간단한 자연수의 비', '12 : 18을 간단히 하면?', '최대공약수 6으로 나누어 2 : 3이에요.'),
    talk('소수와 분수의 비', '0.4 : 0.6과 1/2 : 1/3은요?', '10배 하면 4 : 6 = 2 : 3, 분모의 최소공배수 6을 곱하면 3 : 2예요.'),
  ],
  core: coreScreen('▲ : ■ = (▲ × ●) : (■ × ●)', '자연수의 비는 최대공약수로, 소수는 10배, 분수는 분모의 최소공배수를 곱해요.'),
  check: checkScreen('15 : 25를 간단한 자연수의 비로 나타내면?', const ['3 : 5', '5 : 3', '3 : 4'], 0, '5로 나누어 3 : 5예요.'),
  stages: [
    stage('초6-비례-01', 'compute', _c, '간단한 자연수의 비', 14, 'E6-RT-11-C', (r, i) {
      var a = rnd(r, 1, 9), b = rnd(r, 2, 9);
      if (a == b) b++;
      final g = gcdInt(a, b);
      a ~/= g;
      b ~/= g;
      return switch (i % 3) {
        0 => () {
            final k = rnd(r, 2, 12);
            return numQ('${a * k} : ${eulReul('${b * k}')} 간단한 자연수의 비로 나타내면 $a : □', b, '최대공약수 ${euro(k)} 나누면 $a : $b');
          }(),
        1 => () {
            final k = rnd(r, 1, 5);
            return numQ('${dec(a * k, 1)} : ${eulReul(dec(b * k, 1))} 간단한 자연수의 비로 나타내면 $a : □', b, '10배 하면 ${a * k} : ${b * k} = $a : $b');
          }(),
        _ => () {
            final p = rnd(r, 2, 9), q = rnd(r, 2, 9);
            final l = lcmInt(p, q);
            final x = l ~/ p, y = l ~/ q, g2 = gcdInt(x, y);
            return numQ('${fr(1, p)} : ${eulReul(fr(1, q))} 간단한 자연수의 비로 나타내면 ${x ~/ g2} : □', y ~/ g2, '분모의 최소공배수 ${eulReul(l)} 곱하면 $x : $y${g2 > 1 ? ' = ${x ~/ g2} : ${y ~/ g2}' : ''}');
          }(),
      };
    }),
  ],
);

final ElemTree _g6Proportion = conceptTree(
  id: '초6-비례-02',
  title: '비례식과 비례배분',
  codes: const ['6수02-04', '6수02-05'],
  summary: '비례식에서 외항의 곱과 내항의 곱은 같고, 비례배분은 전체를 비율만큼 나누어요.',
  legacy: const ['E-RT-09', 'E-RT-10', 'E-RT-12'],
  intro: introScreen('사탕 35개를 3 : 4로 나누면 몇 개씩일까요?'),
  teach: [
    talk('비례식', '3 : 4 = 9 : 12처럼 비율이 같은 두 비를 등호로 쓴 식이에요.', '바깥 3, 12는 외항, 안쪽 4, 9는 내항이에요.'),
    talk('외항의 곱 = 내항의 곱', '3 : 4 = □ : 20이면?', '3 × 20 = 4 × □, □ = 15예요.'),
    talk('비례배분', '35를 3 : 4로 나누면?', '35 × 3/7 = 15, 35 × 4/7 = 20이에요.', why: '전체를 3 + 4 = 7로 보고 나눠요.'),
  ],
  core: coreScreen('외항의 곱 = 내항의 곱', '■를 ▲ : ●로 나누면 ■ × ▲/(▲ + ●)'),
  check: checkScreen('2 : 5 = 6 : □', const ['10', '15', '12'], 1, '2 × □ = 5 × 6, □ = 15예요.'),
  stages: [
    stage('초6-비례-02', 'compute', _c, '비례식과 비례배분', 15, 'E6-RT-12-C', (r, i) {
      final a = rnd(r, 1, 9), b = rnd(r, 2, 12), k = rnd(r, 2, 9);
      if (i % 3 == 2) {
        final whole = (a + b) * rnd(r, 2, 15);
        return numQ('${eulReul(whole)} $a : ${euro(b)} 비례배분하면 앞의 수는?', whole * a ~/ (a + b), '$whole × ${fr(a, a + b)} = ${whole * a ~/ (a + b)}');
      }
      return i.isEven
          ? numQ('$a : $b = □ : ${b * k}', a * k, '$a × ${b * k} = $b × □, □ = ${a * k}')
          : numQ('$a : □ = ${a * k} : ${b * k}', b, '$a × ${b * k} = □ × ${a * k}, □ = $b');
    }),
    ...upperWordStages('초6-비례-02', 'E6-RT-12', (r, i) {
      final a = rnd(r, 1, 7), b = rnd(r, 1, 7), unit = rnd(r, 2, 30);
      final whole = (a + b) * unit;
      final names = pick(r, const [('형', '동생'), ('언니', '동생'), ('민수', '지아'), ('1반', '2반')]);
      return WordSpec(
        prompt: '구슬 $whole개를 ${waGwa(names.$1)} ${iGa(names.$2)} $a : ${euro(b)} 나누어 가지려고 해요. ${eunNeun(names.$1)} 몇 개를 가질까요?',
        answer: '${unit * a}',
        explanation: '$whole × ${fr(a, a + b)} = ${unit * a}',
        expr: '$whole × ${fr(a, a + b)}',
        wrongExprs: ['$whole × ${fr(a, b)}', '$whole × ${fr(b, a + b)}', '$whole ÷ $a'],
        hint: '전체를 $a + $b = ${euro(a + b)} 보고 나눠요.',
      );
    }),
  ],
);

final ElemTree _g6ProportionApplied = appliedTree(
  id: '초6-비례-응용',
  title: '비례식과 비례배분 응용·심화',
  codes: const ['6수02-04', '6수02-05'],
  summary: '지도의 축척, 톱니바퀴, 전체 구하기 같은 비례식 활용 문제를 풀어요.',
  legacy: const ['E-RT-09', 'E-RT-10', 'E-RT-12'],
  remember: '외항의 곱 = 내항의 곱',
  core: '비례배분 = 전체 × (내 몫의 비)/(비의 합)',
  typePrefix: 'E6-PRPX',
  titles: const ['□ 안의 수', '전체 구하기', '비례식 활용', '두 단계 문장제', '시간 단축 도전'],
  blank: (r, i) {
    final a = rnd(r, 2, 9), b = rnd(r, 2, 9), k = rnd(r, 2, 15);
    return numQ('${a * k} : □ = $a : $b', b * k, '${a * k} × $b = □ × $a, □ = ${b * k}');
  },
  reverse: (r, i) {
    final a = rnd(r, 1, 9), b = rnd(r, 1, 9), unit = rnd(r, 2, 40);
    return numQ('어떤 수를 $a : ${euro(b)} 비례배분했더니 앞의 수는 ${yeyo('${a * unit}')}. 어떤 수는?', (a + b) * unit,
        '${a * unit} ÷ ${fr(a, a + b)} = ${(a + b) * unit}');
  },
  mix: (r, i) {
    return switch (i % 3) {
      0 => () {
          final cm = rnd(r, 2, 40), scale = pick(r, const [1000, 5000, 10000, 20000, 50000]);
          final m = cm * scale ~/ 100;
          return numQ('축척 1 : $scale인 지도에서 ${cm}cm는 실제로 몇 m일까요?', m, '1 : $scale = $cm : □, □ = ${cm * scale}cm = ${m}m');
        }(),
      1 => () {
          final a = rnd(r, 2, 9), b = rnd(r, 2, 9), k = rnd(r, 2, 12);
          return numQ('간장과 물을 $a : ${euro(b)} 섞어요. 간장을 ${a * k}mL 넣으면 물은 몇 mL를 넣어야 할까요?', b * k, '$a : $b = ${a * k} : □, □ = ${b * k}');
        }(),
      _ => () {
          final t1 = rnd(r, 2, 9) * 2, t2 = rnd(r, 2, 9) * 3, turns = rnd(r, 1, 10) * t2;
          return numQ('톱니 $t1개인 바퀴 가와 톱니 $t2개인 바퀴 나가 맞물려 돌아요. 가가 $turns바퀴 돌 때 나는 몇 바퀴일까요?', turns * t1 ~/ t2,
              '맞물린 톱니 수가 같으니 $t1 × $turns = $t2 × □, □ = ${turns * t1 ~/ t2}');
        }(),
    };
  },
  twoStep: (r, i) {
    final a = rnd(r, 1, 6), b = rnd(r, 1, 6), unit = rnd(r, 2, 30) * 100;
    final whole = (a + b) * unit;
    return numQ('$whole원을 $a : ${euro(b)} 나누었어요. 두 사람이 받은 돈의 차는 몇 원일까요?', (a - b).abs() * unit,
        '${unit * a}원, ${unit * b}원 → 차 ${(a - b).abs() * unit}원');
  },
  speed: (r, i) {
    final a = rnd(r, 1, 9), b = rnd(r, 2, 9), k = rnd(r, 2, 9);
    return numQ('$a : $b = ${a * k} : □', b * k, '$b × $k = ${b * k}');
  },
  speedSeconds: 5,
);

final ElemUnit unitG6Proportion = ElemUnit(
  id: 'g6-proportion',
  grade: 6,
  term: 2,
  title: '비례식과 비례배분',
  achievementCodes: const ['6수02-04', '6수02-05'],
  trees: [_g6RatioProp, _g6Proportion],
  applied: _g6ProportionApplied,
);

// ─────────────────────────────────────────────────────────────
// 5. 원의 둘레와 넓이 (원주율 3.14)
// ─────────────────────────────────────────────────────────────

/// v × 3.14 를 소수로 (v 는 자연수).
String pi314(int v) => dec(v * 314, 2);

final ElemTree _g6Circum = conceptTree(
  id: '초6-원-01',
  title: '원주와 원주율',
  codes: const ['6수03-15'],
  summary: '원주율 π는 원주 ÷ 지름의 일정한 값이에요. 원주는 정확히 지름 × π이고, π를 3.14로 어림하면 근삿값을 구할 수 있어요.',
  legacy: const ['E-CIR-01', 'E-CIR-02', 'E-CIR-03', 'E-CIR-04', 'E-CIR-05'],
  intro: introScreen('바퀴가 한 바퀴 구르면 얼마나 갈까요?', figure: const ElemCircleFigure(diameterLabel: '지름')),
  teach: [
    talk('원주', '원의 둘레를 원주라고 해요.', '지름이 길수록 원주도 길어요.'),
    talk('원주율', '원주 ÷ 지름은요?', '원의 크기와 상관없이 약 3.14예요. 이것을 원주율이라고 해요.'),
    talk('원주 구하기', '지름 10cm인 원의 원주는?', '10 × 3.14 = 31.4cm예요. 반지름이면 × 2를 먼저 해요.', figure: const ElemCircleFigure(diameterLabel: '10 cm')),
  ],
  core: coreScreen('원주 = 지름 × π (π ≈ 3.14)', '지름 = 원주 ÷ 3.14'),
  check: checkScreen('반지름 5cm인 원의 원주는?', const ['15.7cm', '31.4cm', '78.5cm'], 1, '10 × 3.14 = 31.4cm예요.'),
  stages: [
    stage('초6-원-01', 'compute', _c, '원주 구하기', 14, 'E6-CIR-01-C', (r, i) {
      final d = rnd(r, 2, 40);
      return switch (i % 3) {
        0 => strQ('지름이 ${d}cm인 원의 원주는 몇 cm일까요? (원주율 3.14)', pi314(d), '$d × 3.14 = ${pi314(d)}이므로 원주는 약 ${pi314(d)} cm예요.',
            figure: ElemCircleFigure(diameterLabel: '$d cm')),
        1 => () {
            final rr = rnd(r, 2, 30);
            return strQ('반지름이 ${rr}cm인 원의 원주는 몇 cm일까요? (원주율 3.14)', pi314(rr * 2), '${rr * 2} × 3.14 = ${pi314(rr * 2)}이므로 원주는 약 ${pi314(rr * 2)} cm예요.',
                figure: ElemCircleFigure(radiusLabel: '$rr cm'));
          }(),
        _ => numQ('원주가 ${pi314(d)}cm인 원의 지름은 몇 cm일까요? (원주율 3.14)', d, '${pi314(d)} ÷ 3.14 = $d cm'),
      };
    }),
  ],
);

final ElemTree _g6CircleArea = conceptTree(
  id: '초6-원-02',
  title: '원의 넓이',
  codes: const ['6수03-16'],
  summary: '원을 잘게 잘라 붙이면 직사각형에 가까워져요. 원의 넓이는 반지름 × 반지름 × π이고, π 대신 3.14를 쓰면 근삿값이에요.',
  legacy: const ['E-CIR-06', 'E-CIR-07', 'E-CIR-08', 'E-CIR-09'],
  intro: introScreen('원을 피자처럼 잘게 잘라 엇갈려 붙이면 어떤 모양이 될까요?', figure: const ElemCircleFigure(radiusLabel: '반지름')),
  teach: [
    talk('직사각형으로 바꾸기', '가로와 세로는요?', '가로는 원주의 절반(반지름 × 3.14), 세로는 반지름이에요.'),
    talk('넓이 공식', '그래서 넓이는?', '반지름 × 반지름 × 3.14예요.'),
    talk('예시', '반지름 10cm인 원의 넓이는?', '10 × 10 × 3.14 = 314cm²예요.', figure: const ElemCircleFigure(radiusLabel: '10 cm')),
  ],
  core: coreScreen('원의 넓이 = 반지름 × 반지름 × 3.14', '지름이 주어지면 반으로 나누어 반지름부터'),
  check: checkScreen('반지름 3cm인 원의 넓이는?', const ['18.84cm²', '28.26cm²', '9.42cm²'], 1, '3 × 3 × 3.14 = 28.26cm²예요.'),
  stages: [
    stage('초6-원-02', 'compute', _c, '원의 넓이', 15, 'E6-CIR-06-C', (r, i) {
      final rr = rnd(r, 2, 30);
      return switch (i % 3) {
        0 => strQ('반지름이 ${rr}cm인 원의 넓이는 몇 cm²일까요? (원주율 3.14)', pi314(rr * rr), '$rr × $rr × 3.14 = ${pi314(rr * rr)}',
            figure: ElemCircleFigure(radiusLabel: '$rr cm')),
        1 => strQ('지름이 ${rr * 2}cm인 원의 넓이는 몇 cm²일까요? (원주율 3.14)', pi314(rr * rr), '반지름 $rr, $rr × $rr × 3.14 = ${pi314(rr * rr)}',
            figure: ElemCircleFigure(diameterLabel: '${rr * 2} cm')),
        _ => numQ('넓이가 ${pi314(rr * rr)}cm²인 원의 반지름은 몇 cm일까요? (원주율 3.14)', rr, '${pi314(rr * rr)} ÷ 3.14 = ${rr * rr} = $rr × $rr'),
      };
    }),
    ...upperWordStages('초6-원-02', 'E6-CIR-06', (r, i) {
      final rr = rnd(r, 2, 30);
      if (i % 2 == 0) {
        final turns = rnd(r, 2, 10);
        return WordSpec(
          prompt: '지름이 ${rr * 2}cm인 굴렁쇠를 $turns바퀴 굴렸어요. 굴렁쇠가 굴러간 거리는 몇 cm일까요? (원주율 3.14)',
          answer: pi314(rr * 2 * turns),
          explanation: '${rr * 2} × 3.14 × $turns = ${pi314(rr * 2 * turns)}',
          expr: '${rr * 2} × 3.14 × $turns',
          wrongExprs: ['$rr × $rr × 3.14 × $turns', '${rr * 2} × 3.14 ÷ $turns', '${rr * 2} × $turns'],
          figure: ElemCircleFigure(diameterLabel: '${rr * 2} cm'),
          hint: '한 바퀴 = 원주',
        );
      }
      return WordSpec(
        prompt: '반지름이 ${rr}m인 원 모양 꽃밭의 넓이는 몇 m²일까요? (원주율 3.14)',
        answer: pi314(rr * rr),
        explanation: '$rr × $rr × 3.14 = ${pi314(rr * rr)}',
        expr: '$rr × $rr × 3.14',
        wrongExprs: ['${rr * 2} × 3.14', '$rr × 3.14', '${rr * 2} × ${rr * 2} × 3.14'],
        figure: ElemCircleFigure(radiusLabel: '$rr m'),
        hint: '넓이 = 반지름 × 반지름 × 3.14',
      );
    }),
  ],
);

final ElemTree _g6CircleApplied = appliedTree(
  id: '초6-원-응용',
  title: '원의 둘레와 넓이 응용·심화',
  codes: const ['6수03-15', '6수03-16'],
  summary: '반원·고리 모양의 넓이와 둘레, 원주에서 넓이 구하기를 풀어요.',
  legacy: const ['E-CIR-08', 'E-CIR-09', 'E-CIR-10', 'E-CIR-11'],
  remember: '원주 = 지름 × 3.14, 넓이 = 반지름 × 반지름 × 3.14',
  core: '복잡한 모양은 원, 반원, 직사각형으로 나누어 더하거나 빼요.',
  typePrefix: 'E6-CIRX',
  titles: const ['□ 안의 반지름', '원주로 넓이', '반원과 고리', '두 단계 문장제', '시간 단축 도전'],
  blank: (r, i) {
    final rr = rnd(r, 2, 40);
    return numQ('□ × 2 × 3.14 = ${pi314(rr * 2)}', rr, '${pi314(rr * 2)} ÷ 3.14 ÷ 2 = $rr');
  },
  reverse: (r, i) {
    final rr = rnd(r, 2, 50);
    return strQ('원주가 ${pi314(rr * 2)}cm인 원의 넓이는 몇 cm²일까요? (원주율 3.14)', pi314(rr * rr), '지름 ${rr * 2}, 반지름 $rr, $rr × $rr × 3.14 = ${pi314(rr * rr)}');
  },
  mix: (r, i) {
    final rr = rnd(r, 2, 30) * 2;
    return switch (i % 3) {
      0 => strQ('반지름이 ${rr}cm인 반원의 넓이는 몇 cm²일까요? (원주율 3.14)', pi314(rr * rr ~/ 2), '$rr × $rr × 3.14 ÷ 2 = ${pi314(rr * rr ~/ 2)}'),
      1 => strQ('지름이 ${rr}cm인 반원의 둘레는 몇 cm일까요? (원주율 3.14)', dec(rr * 314 ~/ 2 + rr * 100, 2), '$rr × 3.14 ÷ 2 + $rr = ${dec(rr * 314 ~/ 2 + rr * 100, 2)}'),
      _ => () {
          final small = rnd(r, 1, rr - 1);
          return strQ('반지름 ${rr}cm인 원 안에서 반지름 ${small}cm인 원을 뺀 고리 모양의 넓이는 몇 cm²일까요? (원주율 3.14)', pi314(rr * rr - small * small),
              '$rr × $rr × 3.14 − $small × $small × 3.14 = ${pi314(rr * rr - small * small)}');
        }(),
    };
  },
  twoStep: (r, i) {
    final side = rnd(r, 2, 50) * 2;
    final rr = side ~/ 2;
    return strQ('한 변이 ${side}cm인 정사각형 안에 꼭 맞는 원을 그렸어요. 정사각형에서 원을 뺀 넓이는 몇 cm²일까요? (원주율 3.14)', dec(side * side * 100 - rr * rr * 314, 2),
        '${side * side} − $rr × $rr × 3.14 = ${dec(side * side * 100 - rr * rr * 314, 2)}');
  },
  speed: (r, i) {
    final d = rnd(r, 2, 40);
    return strQ('지름 ${d}cm, 원주는? (3.14)', pi314(d), '$d × 3.14 = ${pi314(d)}');
  },
  speedSeconds: 8,
);

final ElemUnit unitG6Circle = ElemUnit(
  id: 'g6-circle',
  grade: 6,
  term: 2,
  title: '원의 둘레와 넓이',
  achievementCodes: const ['6수03-15', '6수03-16'],
  trees: [_g6Circum, _g6CircleArea],
  applied: _g6CircleApplied,
);

// ─────────────────────────────────────────────────────────────
// 6. 원기둥, 원뿔, 구
// ─────────────────────────────────────────────────────────────

final ElemTree _g6RoundSolids = conceptTree(
  id: '초6-원기둥-01',
  title: '원기둥, 원뿔, 구의 구성 요소',
  codes: const ['6수03-07'],
  summary: '원기둥은 밑면이 2개, 원뿔은 밑면 1개와 꼭짓점 1개, 구는 중심과 반지름이 있어요.',
  legacy: const ['E-SOL-16'],
  intro: introScreen('음료수 캔, 고깔모자, 공은 각각 어떤 입체도형일까요?', figure: const ElemSolidFigure('cylinder')),
  teach: [
    talk('원기둥', '위아래 원 모양 면은요?', '서로 평행하고 합동인 두 밑면이에요. 옆을 둘러싼 굽은 면은 옆면이에요.', figure: const ElemSolidFigure('cylinder')),
    talk('원뿔', '뾰족한 점은요?', '원뿔의 꼭짓점이에요. 꼭짓점에서 밑면 둘레의 한 점까지는 모선이에요.', figure: const ElemSolidFigure('cone')),
    talk('구', '공 모양은요?', '구의 가장 안쪽 점이 중심, 중심에서 겉면까지가 반지름이에요.', figure: const ElemSolidFigure('sphere')),
  ],
  core: coreScreen('원기둥: 밑면 2개 · 원뿔: 밑면 1개, 꼭짓점 1개 · 구: 중심, 반지름', '돌리면 생기는 입체: 직사각형 → 원기둥, 직각삼각형 → 원뿔, 반원 → 구'),
  check: checkScreen('밑면이 1개이고 꼭짓점이 있는 입체도형은?', const ['원기둥', '원뿔', '구'], 1, '원뿔이에요.'),
  stages: [
    stage('초6-원기둥-01', 'compute', _c, '구성 요소와 앞에서 본 모양', 14, 'E6-SOL-16-C', (r, i) {
      final rr = rnd(r, 2, 20), h = rnd(r, 2, 30);
      return switch (i % 3) {
        0 => numQ('밑면 반지름 ${rr}cm, 높이 ${h}cm인 원기둥을 앞에서 보면 직사각형이에요. 이 직사각형의 둘레는 몇 cm일까요?', (rr * 2 + h) * 2,
            '가로 ${rr * 2}, 세로 $h, (${rr * 2} + $h) × 2 = ${(rr * 2 + h) * 2}', figure: const ElemSolidFigure('cylinder')),
        1 => numQ('밑면 지름 ${rr * 2}cm, 높이 ${h}cm인 원뿔을 앞에서 본 삼각형의 넓이는 몇 cm²일까요?', rr * 2 * h ~/ 2,
            '${rr * 2} × $h ÷ 2 = ${rr * h}', figure: const ElemSolidFigure('cone')),
        _ => numQ('반지름이 ${rr}cm인 구를 앞에서 본 원의 지름은 몇 cm일까요?', rr * 2, '$rr × 2 = ${rr * 2}', figure: const ElemSolidFigure('sphere')),
      };
    }),
  ],
);

final ElemTree _g6CylNet = conceptTree(
  id: '초6-원기둥-02',
  title: '원기둥의 전개도와 회전체',
  codes: const ['6수03-08', '6수03-07'],
  summary: '원기둥 전개도의 옆면은 직사각형이고, 가로는 밑면의 둘레, 세로는 높이예요.',
  legacy: const ['E-SOL-16'],
  intro: introScreen('원기둥 캔의 옆면 종이를 펼치면 어떤 모양일까요?', figure: const ElemSolidFigure('cylinder')),
  teach: [
    talk('전개도', '원기둥을 펼치면?', '원 2개와 직사각형 1개가 나와요.'),
    talk('옆면의 가로', '직사각형 가로는요?', '밑면의 둘레와 같아요. 지름 × 3.14예요.'),
    talk('회전체', '직사각형을 한 변을 축으로 돌리면?', '원기둥이 돼요. 축이 아닌 변이 밑면의 반지름이에요.'),
  ],
  core: coreScreen('옆면 가로 = 밑면 지름 × 3.14, 옆면 세로 = 높이', '돌린 직사각형의 축이 아닌 변 = 반지름'),
  check: checkScreen('밑면 지름 10cm인 원기둥 전개도에서 옆면의 가로는?', const ['31.4cm', '10cm', '62.8cm'], 0, '10 × 3.14 = 31.4cm예요.'),
  stages: [
    stage('초6-원기둥-02', 'compute', _c, '전개도와 회전체', 15, 'E6-SOL-19-C', (r, i) {
      final rr = rnd(r, 2, 25), h = rnd(r, 2, 30);
      return switch (i % 3) {
        0 => strQ('밑면 반지름 ${rr}cm인 원기둥의 전개도에서 옆면의 가로는 몇 cm일까요? (원주율 3.14)', pi314(rr * 2), '${rr * 2} × 3.14 = ${pi314(rr * 2)}',
            figure: const ElemSolidFigure('cylinder')),
        1 => strQ('밑면 반지름 ${rr}cm, 높이 ${h}cm인 원기둥 전개도에서 옆면의 넓이는 몇 cm²일까요? (원주율 3.14)', pi314(rr * 2 * h),
            '${pi314(rr * 2)} × $h = ${pi314(rr * 2 * h)}', figure: const ElemSolidFigure('cylinder')),
        _ => numQ('가로 ${rr}cm, 세로 ${h}cm인 직사각형을 세로를 축으로 한 바퀴 돌렸어요. 생기는 원기둥의 밑면 지름은 몇 cm일까요?', rr * 2,
            '반지름 $rr, 지름 ${rr * 2}', figure: ElemPolyFigure(kRectPts, sideLabels: ['$rr cm', '$h cm', '', ''])),
      };
    }),
  ],
);

final ElemTree _g6RoundApplied = appliedTree(
  id: '초6-원기둥-응용',
  title: '원기둥, 원뿔, 구 응용·심화',
  codes: const ['6수03-07', '6수03-08'],
  summary: '전개도에서 높이·반지름·옆면의 둘레 구하기, 회전체 문제를 풀어요.',
  legacy: const ['E-SOL-16'],
  remember: '옆면 가로 = 밑면의 둘레',
  core: '옆면 가로 = 밑면 지름 × 3.14, 옆면 세로 = 높이',
  typePrefix: 'E6-SOL16X',
  titles: const ['□ 안의 높이', '옆면에서 반지름', '회전체', '옆면의 둘레', '시간 단축 도전'],
  blank: (r, i) {
    final rr = rnd(r, 2, 20), h = rnd(r, 2, 30);
    return numQ('밑면 반지름 ${rr}cm인 원기둥의 옆면 넓이가 ${pi314(rr * 2 * h)}cm²예요. 높이는 몇 cm일까요? (원주율 3.14)', h,
        '${pi314(rr * 2 * h)} ÷ ${pi314(rr * 2)} = $h');
  },
  reverse: (r, i) {
    final rr = rnd(r, 2, 40);
    return numQ('원기둥 전개도에서 옆면의 가로가 ${pi314(rr * 2)}cm예요. 밑면의 반지름은 몇 cm일까요? (원주율 3.14)', rr, '${pi314(rr * 2)} ÷ 3.14 ÷ 2 = $rr');
  },
  mix: (r, i) {
    final a = rnd(r, 2, 20), b = rnd(r, 2, 30);
    return i.isEven
        ? numQ('밑변 ${a}cm, 높이 ${b}cm인 직각삼각형을 높이를 축으로 돌려 만든 원뿔의 밑면 지름은 몇 cm일까요?', a * 2, '반지름 $a, 지름 ${a * 2}',
            figure: ElemPolyFigure(kRightTriPts, sideLabels: ['$a cm', '', '$b cm']))
        : numQ('지름이 ${a * 2}cm인 반원을 지름을 축으로 돌려 만든 구의 반지름은 몇 cm일까요?', a, '${a * 2} ÷ 2 = $a');
  },
  twoStep: (r, i) {
    final rr = rnd(r, 1, 20), h = rnd(r, 2, 30);
    final side = (rr * 2 * 314 + h * 100) * 2;
    return strQ('밑면 반지름 ${rr}cm, 높이 ${h}cm인 원기둥의 전개도에서 옆면(직사각형)의 둘레는 몇 cm일까요? (원주율 3.14)', dec(side, 2),
        '가로 ${rr * 2} × 3.14 = ${pi314(rr * 2)}, 세로 $h, (${pi314(rr * 2)} + $h) × 2 = ${dec(side, 2)}');
  },
  speed: (r, i) {
    final rr = rnd(r, 2, 40);
    return numQ('반지름 ${rr}cm인 구의 지름은?', rr * 2, '$rr × 2');
  },
  speedSeconds: 5,
);

final ElemUnit unitG6Round = ElemUnit(
  id: 'g6-round',
  grade: 6,
  term: 2,
  title: '원기둥, 원뿔, 구',
  achievementCodes: const ['6수03-07', '6수03-08'],
  trees: [_g6RoundSolids, _g6CylNet],
  applied: _g6RoundApplied,
);
