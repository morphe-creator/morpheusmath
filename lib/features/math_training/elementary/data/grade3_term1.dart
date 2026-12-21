/// 초3 1학기: 덧셈과 뺄셈 · 평면도형 · 나눗셈 · 곱셈 · 길이와 시간 · 분수와 소수.
///
/// 근거: 경기도교육청 2025 초3 1학기 수업·평가계획 예시(단원 순서와 단원별 성취기준 연결표),
/// 교육부 고시 제2022-33호 별책 8 3~4학년군 성취기준. 단원 안 트리 순서는 근거 자료에 없어
/// 성취기준 문장 순서와 기존 연산 레벨(add_11·add_12·sub_11·sub_12 등)에 맞춘 앱 설계다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = kCompute;

int _digit(int n, int place) => (n ~/ place) % 10;

/// 받아올림 횟수(세 자리까지).
int carries(int a, int b) {
  var c = 0, carry = 0;
  for (final p in const [1, 10, 100]) {
    final s = _digit(a, p) + _digit(b, p) + carry;
    carry = s >= 10 ? 1 : 0;
    c += carry;
  }
  return c;
}

/// 받아내림 횟수(세 자리까지).
int borrows(int a, int b) {
  var c = 0, borrow = 0;
  for (final p in const [1, 10, 100]) {
    final s = _digit(a, p) - borrow - _digit(b, p);
    borrow = s < 0 ? 1 : 0;
    c += borrow;
  }
  return c;
}

/// 받아올림 횟수가 [want] 인 두 세 자리 수(합 [maxSum] 이하).
(int, int) addPair(Random r, int want, {int maxSum = 999, bool twoDigit = false}) {
  for (var t = 0; t < 400; t++) {
    final a = rnd(r, 101, 899);
    final b = twoDigit ? rnd(r, 11, 98) : rnd(r, 101, 899);
    if (a + b > maxSum) continue;
    if (a % 10 == 0 || b % 10 == 0) continue;
    final c = carries(a, b);
    if (want >= 2 ? c >= 2 : c == want) return (a, b);
  }
  return (234, 152);
}

(int, int) subPair(Random r, int want, {bool twoDigit = false, bool zero = false}) {
  for (var t = 0; t < 400; t++) {
    final a = zero ? rnd(r, 2, 9) * 100 + (r.nextBool() ? 0 : rnd(r, 1, 9)) : rnd(r, 201, 999);
    final b = twoDigit ? rnd(r, 11, 98) : rnd(r, 101, a - 50 < 101 ? 101 : a - 50);
    if (b >= a) continue;
    if (!zero && (a % 10 == 0 || b % 10 == 0)) continue;
    final c = borrows(a, b);
    if (zero || (want >= 1 ? c >= 1 : c == 0)) return (a, b);
  }
  return (586, 243);
}

int roundTo(int n, int unit) => ((n + unit ~/ 2) ~/ unit) * unit;

// ─────────────────────────────────────────────────────────────
// 1. 덧셈과 뺄셈
// ─────────────────────────────────────────────────────────────

typedef _Scene = (String Function(int a, int b), String);

final List<_Scene> _addScenes = [
  ((a, b) => '도서관에 책이 $a권 있었는데 $b권을 더 사 왔어요. 책은 모두 몇 권일까요?', '권'),
  ((a, b) => '줄넘기를 어제 $a번, 오늘 $b번 했어요. 이틀 동안 모두 몇 번 했을까요?', '번'),
  ((a, b) => '운동장에 남학생 $a명, 여학생 $b명이 모였어요. 모두 몇 명일까요?', '명'),
  ((a, b) => '과수원에서 사과를 $a개, 배를 $b개 땄어요. 딴 과일은 모두 몇 개일까요?', '개'),
  ((a, b) => '저금통에 $a원이 있었는데 $b원을 더 넣었어요. 모두 몇 원일까요?', '원'),
];

final List<_Scene> _subScenes = [
  ((a, b) => '색종이가 $a장 있었는데 $b장을 썼어요. 남은 색종이는 몇 장일까요?', '장'),
  ((a, b) => '기차에 $a명이 타고 있었는데 $b명이 내렸어요. 남은 사람은 몇 명일까요?', '명'),
  ((a, b) => '줄의 길이가 ${a}cm인데 ${b}cm를 잘라 냈어요. 남은 줄은 몇 cm일까요?', 'cm'),
  ((a, b) => '공책이 $a권, 연필이 $b자루 있어요. 공책은 연필보다 몇 개 더 많을까요?', '개'),
  ((a, b) => '$a원을 가지고 가서 $b원짜리 책을 샀어요. 남은 돈은 몇 원일까요?', '원'),
];

WordSpec addWord3(Random r, int i, {bool sub = false}) {
  if (!sub) {
    final (a, b) = addPair(r, i % 3, maxSum: 1500);
    final s = _addScenes[i % _addScenes.length];
    return WordSpec(
      prompt: s.$1(a, b),
      answer: '${a + b}',
      explanation: '${plus(a, b)} = ${a + b}, ${yeyo('${a + b}${s.$2}')}.',
      expr: plus(a, b),
      wrongExprs: [minus(max(a, b), min(a, b)), plus(a, b + 10), plus(a + 100, b)],
      figure: ElemPlaceValueFigure(hundreds: a ~/ 100 + b ~/ 100, tens: _digit(a, 10) + _digit(b, 10), ones: a % 10 + b % 10),
      hint: '모두 몇인지 구하면 더해요.',
    );
  }
  final (a, b) = subPair(r, i % 2, twoDigit: i % 5 == 4);
  final s = _subScenes[i % _subScenes.length];
  return WordSpec(
    prompt: s.$1(a, b),
    answer: '${a - b}',
    explanation: '${minus(a, b)} = ${a - b}, ${yeyo('${a - b}${s.$2}')}.',
    expr: minus(a, b),
    wrongExprs: [plus(a, b), minus(a, b + 10), minus(a - 100, b)],
    figure: ElemPlaceValueFigure(hundreds: a ~/ 100, tens: _digit(a, 10), ones: a % 10),
    hint: '남은 것, 더 많은 것을 구하면 빼요.',
  );
}

final ElemTree _g3Add = conceptTree(
  id: '초3-덧뺄-01',
  title: '세 자리 수의 덧셈',
  codes: const ['4수01-03'],
  summary: '일의 자리부터 더해요. 올린 수까지 합해 10 이상이면 윗자리로 1을 올려요.',
  legacy: const ['add_12', 'add_11'],
  intro: introScreen('도서관에 책이 248권 있는데 165권을 더 사 왔어요. 모두 몇 권일까요?',
      figure: const ElemPlaceValueFigure(hundreds: 3, tens: 10, ones: 13)),
  teach: [
    talk('받아올림 없는 덧셈', '246 + 351은요?', '같은 자리끼리 더해요. 6 + 1 = 7, 4 + 5 = 9, 2 + 3 = 5. 597이에요.'),
    talk('받아올림 한 번', '247 + 136은요?', '7 + 6 = 13이라 3을 쓰고 1을 십의 자리로 올려요. 4 + 3 + 1 = 8, 2 + 1 = 3. 383이에요.',
        why: '일 모형 10개는 십 모형 1개와 같기 때문이에요.'),
    talk('받아올림 여러 번', '672 + 459는요?', '2 + 9 = 11, 7 + 5 + 1 = 13, 6 + 4 + 1 = 11. 합은 1131, 네 자리 수가 돼요.'),
  ],
  core: coreScreen('일 → 십 → 백 순서로 더하고, 올린 수까지 합해 10 이상이면 1을 올려요.', '올린 1을 꼭 더해요.'),
  check: checkScreen('385 + 467 = ?', const ['742', '852', '842'], 1, '5 + 7 = 12, 8 + 6 + 1 = 15, 3 + 4 + 1 = 8. 852예요.'),
  stages: [
    stage('초3-덧뺄-01', 'compute', _c, '세 자리 수의 덧셈', 10, 'E3-ADD-01-C', (r, i) {
      final (a, b) = switch (i % 5) {
        0 => addPair(r, 0),
        1 || 2 => addPair(r, 1),
        3 => addPair(r, 2, maxSum: 1998),
        _ => addPair(r, 1, twoDigit: true),
      };
      return numQ('${plus(a, b)} = □', a + b, '일의 자리부터 더해요. ${plus(a, b)} = ${a + b}');
    }),
    ...upperWordStages('초3-덧뺄-01', 'E3-ADD-01', (r, i) => addWord3(r, i)),
  ],
);

final ElemTree _g3Sub = conceptTree(
  id: '초3-덧뺄-02',
  title: '세 자리 수의 뺄셈',
  codes: const ['4수01-03'],
  summary: '같은 자리끼리 빼고, 뺄 수 없으면 윗자리에서 10을 받아내려요.',
  legacy: const ['sub_12', 'sub_11', 'E-SUB-20'],
  intro: introScreen('색종이 652장 가운데 287장을 썼어요. 남은 색종이는 몇 장일까요?',
      figure: const ElemPlaceValueFigure(hundreds: 6, tens: 5, ones: 2)),
  teach: [
    talk('받아내림', '652 − 287에서 2 − 7은 못 빼요.', '십의 자리에서 10을 받아 12 − 7 = 5. 십의 자리는 4 − 8도 못 빼니 백에서 받아 14 − 8 = 6. 5 − 2 = 3. 365예요.'),
    talk('0이 있는 수에서 빼기', '500 − 173은요?', '500을 4백 9십 10으로 바꿔 생각해요. 10 − 3 = 7, 9 − 7 = 2, 4 − 1 = 3. 327이에요.',
        why: '일의 자리와 십의 자리가 0이라 백의 자리에서 차례로 받아내려요.'),
  ],
  core: coreScreen('뺄 수 없으면 윗자리에서 10을 받아내려요.', '받아내린 자리는 1 작아져요.'),
  check: checkScreen('734 − 58 = ?', const ['676', '686', '724'], 0, '14 − 8 = 6, 12 − 5 = 7, 6. 676이에요.'),
  stages: [
    stage('초3-덧뺄-02', 'compute', _c, '세 자리 수의 뺄셈', 10, 'E3-SUB-01-C', (r, i) {
      final (a, b) = switch (i % 5) {
        0 => subPair(r, 0),
        1 || 2 => subPair(r, 1),
        3 => subPair(r, 1, zero: true),
        _ => subPair(r, 1, twoDigit: true),
      };
      return numQ('${minus(a, b)} = □', a - b, '일의 자리부터 빼요. ${minus(a, b)} = ${a - b}');
    }),
    ...upperWordStages('초3-덧뺄-02', 'E3-SUB-01', (r, i) => addWord3(r, i, sub: true)),
  ],
);

final ElemTree _g3Estimate = conceptTree(
  id: '초3-덧뺄-03',
  title: '덧셈과 뺄셈 어림하기',
  codes: const ['4수01-08'],
  summary: '몇백으로 어림해 계산 결과가 맞는지 살펴요.',
  intro: introScreen('398 + 207은 대략 얼마쯤일까요? 정확히 계산하기 전에 어림해 봐요.'),
  teach: [
    talk('몇백으로 어림하기', '398은 몇백에 가까워요?', '400에 가까워요. 207은 200에 가까우니 합은 약 600이에요.',
        figure: const ElemNumberLineFigure(min: 300, max: 500, marks: [398])),
    talk('어림으로 확인하기', '실제 합 605는 맞는 답일까요?', '어림한 600과 가까우니 알맞은 답이에요.'),
  ],
  core: coreScreen('가까운 몇백으로 바꾸어 계산해요.', '어림한 값과 실제 값이 크게 다르면 다시 계산해요.'),
  check: checkScreen('512 + 289를 몇백으로 어림하면?', const ['약 700', '약 800', '약 900'], 1, '500 + 300 = 800, 약 800이에요.'),
  stages: [
    stage('초3-덧뺄-03', 'compute', _c, '몇백으로 어림하기', 12, 'E3-EST-01-C', (r, i) {
      int near() {
        final h = rnd(r, 1, 8) * 100;
        return h + pick<int>(r, [rnd(r, -40, -5), rnd(r, 5, 40)]);
      }
      final a = near(), b = near();
      final ra = roundTo(a, 100), rb = roundTo(b, 100);
      return switch (i % 4) {
        0 => numQ('${eunNeun(a)} 몇백에 가장 가까울까요?', ra, '$a에 가장 가까운 몇백은 ${yeyo('$ra')}.'),
        1 => numQ('${eulReul(plus(a, b))} 몇백으로 어림하면 약 □', ra + rb, '${plus(ra, rb)} = ${ra + rb}, 약 ${yeyo('${ra + rb}')}.'),
        2 => a > b
            ? numQ('${eulReul(minus(a, b))} 몇백으로 어림하면 약 □', ra - rb, '${minus(ra, rb)} = ${ra - rb}, 약 ${yeyo('${ra - rb}')}.')
            : numQ('${eulReul(minus(b, a))} 몇백으로 어림하면 약 □', rb - ra, '${minus(rb, ra)} = ${rb - ra}, 약 ${yeyo('${rb - ra}')}.'),
        _ => choiceQ(r, '${plus(a, b)}의 계산 결과로 알맞은 것은? (어림해서 골라요)', '${a + b}',
            ['${a + b + 100}', '${a + b - 100}', '${a + b + 200}']..shuffle(r), '어림하면 약 ${ra + rb}, 가까운 값은 ${yeyo('${a + b}')}.'),
      };
    }),
  ],
);

final ElemTree _g3AddSubApplied = appliedTree(
  id: '초3-덧뺄-응용',
  title: '덧셈과 뺄셈 응용·심화',
  codes: const ['4수01-03', '4수01-08'],
  summary: '□가 있는 식, 거꾸로 생각하기, 세 수 계산, 두 단계 문장제를 풀어요.',
  legacy: const ['E-ADD-20', 'E-SUB-20'],
  remember: '덧셈과 뺄셈은 서로 거꾸로예요. □ + 245 = 600 이면 □ = 600 − 245.',
  core: '받아올림·받아내림을 자리마다 확인해요.',
  typePrefix: 'E3-ASX',
  titles: const ['□가 있는 식', '거꾸로 생각하기', '세 수의 계산', '두 단계 문장제', '시간 단축 도전'],
  blank: (r, i) {
    final (a, b) = addPair(r, 1 + i % 2, maxSum: 999);
    return switch (i % 3) {
      0 => numQ('□ + $b = ${a + b}', a, '${minus(a + b, b)} = $a이므로 □는 ${yeyo('$a')}.'),
      1 => numQ('${a + b} $kMinus □ = $a', b, '${minus(a + b, a)} = $b이므로 □는 ${yeyo('$b')}.'),
      _ => numQ('□ $kMinus $b = $a', a + b, '${plus(a, b)} = ${a + b}이므로 □는 ${yeyo('${a + b}')}.'),
    };
  },
  reverse: (r, i) {
    final (a, b) = addPair(r, 1, maxSum: 999);
    return i.isEven
        ? numQ('어떤 수에 ${eulReul(b)} 더해야 할 것을 잘못하여 뺐더니 ${iGa(a)} 되었어요. 바르게 계산하면?', a + 2 * b,
            '어떤 수는 ${plus(a, b)} = ${a + b}, 바른 계산은 ${plus(a + b, b)} = ${a + 2 * b}')
        : numQ('어떤 수에서 ${eulReul(b)} 뺐더니 ${iGa(a)} 되었어요. 어떤 수는?', a + b, '${plus(a, b)} = ${a + b}');
  },
  mix: (r, i) {
    final a = rnd(r, 120, 480), b = rnd(r, 110, 450), c = rnd(r, 50, min(a + b - 10, 400));
    return i.isEven
        ? numQ('${plus(a, b)} $kMinus $c = □', a + b - c, '${plus(a, b)} = ${a + b}, ${minus(a + b, c)} = ${a + b - c}')
        : numQ('${minus(a + b, c)} + $b = □', a + 2 * b - c,
            '${minus(a + b, c)} = ${a + b - c}, ${plus(a + b - c, b)} = ${a + 2 * b - c}');
  },
  twoStep: (r, i) {
    final a = rnd(r, 300, 700), b = rnd(r, 120, 290), c = rnd(r, 100, 280);
    return i.isEven
        ? numQ('줄넘기를 첫째 날 $a번, 둘째 날은 첫째 날보다 $b번 더 했어요. 이틀 동안 모두 몇 번 했을까요?', 2 * a + b,
            '둘째 날 ${plus(a, b)} = ${a + b}, 모두 ${plus(a, a + b)} = ${2 * a + b}')
        : numQ('${a + b + c}원이 있었어요. $b원짜리 공책과 $c원짜리 연필을 샀어요. 남은 돈은 몇 원일까요?',
            a, '${minus(a + b + c, b)} = ${a + c}, ${minus(a + c, c)} = $a');
  },
  speed: (r, i) {
    final (a, b) = addPair(r, i % 3);
    return i.isEven ? numQ('${plus(a, b)} = □', a + b, '${plus(a, b)} = ${a + b}') : numQ('${minus(a + b, b)} = □', a, '${minus(a + b, b)} = $a');
  },
  speedSeconds: 8,
);

final ElemUnit unitG3AddSub = ElemUnit(
  id: 'g3-addsub',
  grade: 3,
  term: 1,
  title: '덧셈과 뺄셈',
  achievementCodes: const ['4수01-03', '4수01-08'],
  trees: [_g3Add, _g3Sub, _g3Estimate],
  applied: _g3AddSubApplied,
);

// ─────────────────────────────────────────────────────────────
// 2. 평면도형
// ─────────────────────────────────────────────────────────────

const List<(double, double)> kRectPts = [(0, 0.15), (1, 0.15), (1, 0.85), (0, 0.85)];
const List<(double, double)> kSquarePts = [(0.2, 0), (0.8, 0), (0.8, 1), (0.2, 1)];
const List<(double, double)> kRightTriPts = [(0.1, 0), (0.1, 1), (0.9, 1)];
const List<(double, double)> kAcuteTriPts = [(0.5, 0), (0.05, 1), (0.95, 1)];
const List<(double, double)> kObtuseTriPts = [(0.25, 0.45), (0, 1), (1, 1)];
const List<(double, double)> kTrapPts = [(0.25, 0.1), (0.75, 0.1), (1, 0.9), (0, 0.9)];
const List<(double, double)> kParaPts = [(0.25, 0.1), (1, 0.1), (0.75, 0.9), (0, 0.9)];
const List<(double, double)> kPentPts = [(0.5, 0), (1, 0.38), (0.81, 1), (0.19, 1), (0, 0.38)];
const List<(double, double)> kHexPts = [(0.25, 0), (0.75, 0), (1, 0.5), (0.75, 1), (0.25, 1), (0, 0.5)];

const List<String> _lineNames = ['선분', '반직선', '직선'];

final ElemTree _g3Lines = conceptTree(
  id: '초3-평면-01',
  title: '선분, 반직선, 직선',
  codes: const ['4수03-01'],
  summary: '끝점이 몇 개인지로 선분·반직선·직선을 구별해요.',
  legacy: const ['E-GEO-11'],
  intro: introScreen('두 점을 곧게 이은 선, 한쪽으로 끝없이 늘인 선, 양쪽으로 끝없이 늘인 선을 알아봐요.',
      figure: const ElemLinesFigure('segment')),
  teach: [
    talk('선분', '두 점을 곧게 이은 선은요?', '선분이에요. 끝점이 2개예요. 선분 ㄱㄴ이라고 읽어요.', figure: const ElemLinesFigure('segment')),
    talk('반직선', '한쪽으로 끝없이 늘인 선은요?', '반직선이에요. 끝점이 1개예요. 시작점을 먼저 읽어 반직선 ㄱㄴ이에요.',
        figure: const ElemLinesFigure('ray')),
    talk('직선', '양쪽으로 끝없이 늘이면요?', '직선이에요. 끝점이 없어요.', figure: const ElemLinesFigure('line')),
  ],
  core: coreScreen('끝점 2개 → 선분, 1개 → 반직선, 0개 → 직선', '반직선은 시작점을 먼저 읽어요.'),
  check: checkScreen('끝점이 하나인 곧은 선은?', _lineNames, 1, '한쪽으로만 끝없이 늘어나는 반직선이에요.'),
  stages: [
    stage('초3-평면-01', 'compute', _c, '선 구별하기', 6, 'E3-GEO-01-C', (r, i) {
      final k = r.nextInt(3);
      final kind = const ['segment', 'ray', 'line'][k];
      final labels = pick(r, const [['ㄱ', 'ㄴ'], ['ㄴ', 'ㄷ'], ['ㄷ', 'ㄹ'], ['ㄹ', 'ㅁ'], ['ㅁ', 'ㅂ'], ['ㅂ', 'ㅅ'], ['ㅅ', 'ㅇ'], ['ㅇ', 'ㅈ']]);
      final f = ElemLinesFigure(kind, labels: labels);
      return switch (i % 3) {
        0 => pickWord(r, '그림의 곧은 선의 이름은?', _lineNames[k], _lineNames, '끝점이 ${2 - k}개라서 ${yeyo(_lineNames[k])}.', figure: f),
        1 => numQ('${_lineNames[k]}의 끝점은 몇 개일까요?', 2 - k, '${eunNeun(_lineNames[k])} 끝점이 ${2 - k}개예요.', figure: f),
        _ => numQ('${_lineNames[k]} ${labels.join()}의 끝점은 몇 개일까요?', 2 - k, '${eunNeun(_lineNames[k])} 끝점이 ${2 - k}개예요.'),
      };
    }),
    stage('초3-평면-01', 'count', _c, '도형의 선분 세기', 7, 'E3-GEO-01-K', (r, i) {
      final shapes = [(kRightTriPts, '삼각형'), (kRectPts, '사각형'), (kPentPts, '오각형'), (kHexPts, '육각형'), (kTrapPts, '사각형')];
      final (pts, name) = shapes[r.nextInt(shapes.length)];
      final n = pts.length;
      final copies = rnd(r, 2, 9);
      return i.isEven
          ? numQ('${eunNeun(name)} 선분 몇 개로 둘러싸여 있을까요?', n, '변이 $n개, 선분 ${yeyo('$n개')}.', figure: ElemPolyFigure(pts))
          : numQ('$name $copies개를 겹치지 않게 그리려면 선분이 모두 몇 개 필요할까요?', n * copies,
              '${times(n, copies)} = ${n * copies}', figure: ElemPolyFigure(pts));
    }),
  ],
);

final ElemTree _g3Angles = conceptTree(
  id: '초3-평면-02',
  title: '각과 직각, 예각과 둔각',
  codes: const ['4수03-02'],
  summary: '두 반직선으로 이루어진 각을 알고, 직각과 비교해 예각·둔각을 구별해요.',
  legacy: const ['E-ANG-01'],
  intro: introScreen('종이를 반듯하게 두 번 접으면 생기는 각이 직각이에요.', figure: const ElemAngleFigure(90)),
  teach: [
    talk('각', '각은 어떻게 생겼어요?', '한 점에서 그은 두 반직선으로 이루어진 도형이에요. 그 점이 꼭짓점, 반직선이 변이에요.',
        figure: const ElemAngleFigure(50)),
    talk('직각', '직각은요?', '종이를 반듯하게 두 번 접었을 때 생기는 각이에요. ㄴ 표시를 해요.', figure: const ElemAngleFigure(90)),
    talk('예각과 둔각', '직각보다 작거나 큰 각은요?', '직각보다 작으면 예각, 직각보다 크고 일직선보다 작으면 둔각이에요.',
        figure: const ElemAngleFigure(130)),
  ],
  core: coreScreen('직각보다 작다 → 예각, 크다 → 둔각', '각의 크기는 변의 길이와 상관없어요.'),
  check: checkScreen('그림의 각은?', const ['예각', '직각', '둔각'], 2, '직각보다 크니까 둔각이에요.', figure: const ElemAngleFigure(140)),
  stages: [
    stage('초3-평면-02', 'compute', _c, '직각 · 예각 · 둔각', 6, 'E3-ANG-01-C', (r, i) {
      final kind = i % 3;
      final deg = switch (kind) { 0 => rnd(r, 3, 16) * 5, 1 => 90, _ => rnd(r, 20, 34) * 5 };
      final name = const ['예각', '직각', '둔각'][kind];
      return pickWord(r, '그림의 각은 무엇일까요?', name, const ['예각', '직각', '둔각'],
          kind == 1 ? '반듯하게 꺾인 직각이에요.' : '직각보다 ${kind == 0 ? '작아서' : '커서'} ${yeyo(name)}.',
          figure: ElemAngleFigure(deg));
    }),
    stage('초3-평면-02', 'count', _c, '도형 속 각과 직각 세기', 8, 'E3-ANG-01-K', (r, i) {
      final shapes = [
        (kRectPts, 4, '직사각형'),
        (kSquarePts, 4, '정사각형'),
        (kRightTriPts, 1, '직각삼각형'),
        (kTrapPts, 0, '사다리꼴 모양'),
        (kAcuteTriPts, 0, '삼각형'),
        (kHexPts, 0, '육각형'),
        (kPentPts, 0, '오각형'),
      ];
      final (pts, right, _) = shapes[r.nextInt(shapes.length)];
      final rightIdx = [
        if (identical(pts, kRectPts) || identical(pts, kSquarePts)) ...[0, 1, 2, 3],
        if (identical(pts, kRightTriPts)) 1,
      ];
      final f = ElemPolyFigure(pts, rightAngles: rightIdx);
      final k = rnd(r, 1, 3);
      return switch (i % 3) {
        0 => numQ('도형에서 각은 모두 몇 개일까요?', pts.length, '꼭짓점마다 각이 있어 ${yeyo('${pts.length}개')}.', figure: f),
        1 => numQ('도형에서 직각은 몇 개일까요?', right, '직각 표시를 세면 ${yeyo('$right개')}.', figure: f),
        _ => numQ('이 도형 $k개의 각은 모두 몇 개일까요?', pts.length * k, '${times(pts.length, k)} = ${pts.length * k}', figure: f),
      };
    }),
  ],
);

final ElemTree _g3RightShapes = conceptTree(
  id: '초3-평면-03',
  title: '직각삼각형, 직사각형, 정사각형',
  codes: const ['4수03-09', '4수03-10'],
  summary: '직각이 있는 도형의 이름과 성질을 알아요.',
  legacy: const ['E-GEO-11'],
  intro: introScreen('공책, 타일, 삼각자에서 직각을 찾아봐요.', figure: const ElemPolyFigure(kRectPts, rightAngles: [0, 1, 2, 3])),
  teach: [
    talk('직각삼각형', '한 각이 직각인 삼각형은요?', '직각삼각형이에요.', figure: const ElemPolyFigure(kRightTriPts, rightAngles: [1])),
    talk('직사각형', '네 각이 모두 직각인 사각형은요?', '직사각형이에요. 마주 보는 두 변의 길이가 같아요.',
        figure: const ElemPolyFigure(kRectPts, rightAngles: [0, 1, 2, 3], sideLabels: ['8cm', '4cm', '', ''])),
    talk('정사각형', '네 변의 길이까지 모두 같으면요?', '정사각형이에요. 정사각형도 직사각형이에요.',
        why: '네 각이 모두 직각이라는 직사각형의 조건을 갖추었기 때문이에요.',
        figure: const ElemPolyFigure(kSquarePts, rightAngles: [0, 1, 2, 3], sideLabels: ['5cm', '5cm', '5cm', '5cm'])),
  ],
  core: coreScreen('직각삼각형: 직각 1개 · 직사각형: 직각 4개 · 정사각형: 직각 4개 + 네 변이 같음',
      '정사각형은 직사각형이지만, 직사각형이 모두 정사각형은 아니에요.'),
  check: checkScreen('네 각이 모두 직각이고 네 변의 길이가 같은 사각형은?', const ['직사각형', '정사각형', '직각삼각형'], 1, '정사각형이에요.'),
  stages: [
    stage('초3-평면-03', 'compute', _c, '도형 이름 · 성질', 7, 'E3-GEO-02-C', (r, i) {
      const names = ['직각삼각형', '직사각형', '정사각형'];
      final k = r.nextInt(3);
      final f = switch (k) {
        0 => ElemPolyFigure(kRightTriPts, rightAngles: const [1], sideLabels: ['${rnd(r, 3, 9)}cm', '', '']),
        1 => ElemPolyFigure(kRectPts, rightAngles: const [0, 1, 2, 3], sideLabels: ['${rnd(r, 7, 12)}cm', '${rnd(r, 3, 6)}cm', '', '']),
        _ => ElemPolyFigure(kSquarePts, rightAngles: const [0, 1, 2, 3], sideLabels: ['${rnd(r, 3, 9)}cm', '', '', '']),
      };
      final facts = [
        ('직각이 1개인 삼각형은?', 0),
        ('네 각이 모두 직각인 사각형 가운데 네 변의 길이가 같지 않을 수도 있는 것은?', 1),
        ('네 각이 모두 직각이고 네 변의 길이가 모두 같은 사각형은?', 2),
      ];
      return switch (i % 3) {
        0 => pickWord(r, '그림의 도형 이름은?', names[k], names, '직각과 변의 길이를 보면 ${yeyo(names[k])}.', figure: f),
        1 => pickWord(r, facts[k].$1, names[facts[k].$2], names, '${yeyo(names[facts[k].$2])}.'),
        _ => () {
            final n = rnd(r, 2, 9), each = k == 0 ? 1 : 4;
            return numQ('${names[k]} $n개에 있는 직각은 모두 몇 개일까요?', each * n, '하나에 직각이 $each개, ${times(each, n)} = ${each * n}');
          }(),
      };
    }),
    stage('초3-평면-03', 'side', _c, '변의 길이 구하기', 9, 'E3-GEO-02-S', (r, i) {
      final w = rnd(r, 6, 19), h = rnd(r, 2, w - 1), s = rnd(r, 3, 15);
      return switch (i % 4) {
        0 => numQ('직사각형의 □ 안의 길이는 몇 cm일까요?', w, '마주 보는 변은 길이가 같아 ${yeyo('${w}cm')}.',
            figure: ElemPolyFigure(kRectPts, rightAngles: const [0, 1, 2, 3], sideLabels: ['${w}cm', '${h}cm', '□', ''])),
        1 => numQ('정사각형의 한 변이 ${s}cm예요. □ 안의 길이는 몇 cm일까요?', s, '정사각형은 네 변이 같아요.',
            figure: ElemPolyFigure(kSquarePts, rightAngles: const [0, 1, 2, 3], sideLabels: ['${s}cm', '', '□', ''])),
        2 => numQ('직사각형의 가로가 ${w}cm, 세로가 ${h}cm예요. 네 변의 길이를 모두 더하면 몇 cm일까요?', 2 * (w + h),
            '${w}cm 2개와 ${h}cm 2개: ${w + w + h + h}cm',
            figure: ElemPolyFigure(kRectPts, rightAngles: const [0, 1, 2, 3], sideLabels: ['${w}cm', '${h}cm', '', ''])),
        _ => numQ('정사각형 네 변의 길이를 모두 더했더니 ${4 * s}cm예요. 한 변은 몇 cm일까요?', s, '네 변이 같아요. ${times(s, 4)} = ${4 * s}이므로 한 변은 ${yeyo('${s}cm')}.',
            figure: const ElemPolyFigure(kSquarePts, rightAngles: [0, 1, 2, 3])),
      };
    }),
  ],
);

final ElemTree _g3PlaneApplied = appliedTree(
  id: '초3-평면-응용',
  title: '평면도형 응용·심화',
  codes: const ['4수03-01', '4수03-02', '4수03-09', '4수03-10'],
  summary: '도형 속 선분·각·직각을 세고, 변의 길이로 문제를 풀어요.',
  legacy: const ['E-GEO-11', 'E-ANG-01'],
  remember: '선분: 끝점 2개, 반직선: 1개, 직선: 0개. 직각보다 작으면 예각, 크면 둔각.',
  core: '직사각형은 마주 보는 변이 같고, 정사각형은 네 변이 모두 같아요.',
  figure: const ElemPolyFigure(kRectPts, rightAngles: [0, 1, 2, 3]),
  typePrefix: 'E3-GEOX',
  titles: const ['빈칸의 길이', '거꾸로 생각하기', '도형 이어 붙이기', '두 단계 문제', '시간 단축 도전'],
  blank: (r, i) {
    final w = rnd(r, 5, 20), h = rnd(r, 2, w - 1);
    final total = 2 * (w + h);
    return numQ('직사각형의 네 변의 길이의 합이 ${total}cm이고 가로가 ${w}cm예요. 세로는 몇 cm일까요?', h,
        '$total에서 가로 두 개 ${eulReul(2 * w)} 빼면 ${2 * h}, 세로 하나는 ${yeyo('${h}cm')}.',
        figure: ElemPolyFigure(kRectPts, rightAngles: const [0, 1, 2, 3], sideLabels: ['${w}cm', '□', '', '']));
  },
  reverse: (r, i) {
    final s = rnd(r, 3, 25);
    final n = pick(r, const [3, 4]);
    return n == 4
        ? numQ('정사각형 하나를 만드는 데 철사 ${4 * s}cm를 모두 썼어요. 한 변은 몇 cm일까요?', s, '${times(s, 4)} = ${4 * s}이므로 ${yeyo('${s}cm')}.')
        : numQ('세 변의 길이가 같은 삼각형 하나를 만드는 데 철사 ${3 * s}cm를 썼어요. 한 변은 몇 cm일까요?', s, '${times(s, 3)} = ${3 * s}이므로 ${yeyo('${s}cm')}.');
  },
  mix: (r, i) {
    final s = rnd(r, 2, 12), n = rnd(r, 2, 6);
    return i.isEven
        ? numQ('한 변이 ${s}cm인 정사각형 $n개를 옆으로 나란히 붙여 직사각형을 만들었어요. 가로는 몇 cm일까요?', s * n, '${times(s, n)} = ${s * n}',
            figure: ElemArrayFigure(1, n))
        : numQ('한 변이 ${s}cm인 정사각형 $n개를 옆으로 붙여 만든 직사각형의 네 변의 길이의 합은 몇 cm일까요?', 2 * (s * n + s),
            '가로 ${s * n}cm, 세로 ${s}cm. ${s * n} + $s + ${s * n} + $s = ${2 * (s * n + s)}', figure: ElemArrayFigure(1, n));
  },
  twoStep: (r, i) {
    final a = rnd(r, 2, 6), b = rnd(r, 2, 6);
    return i.isEven
        ? numQ('직사각형 $a개와 직각삼각형 $b개가 있어요. 직각은 모두 몇 개일까요?', 4 * a + b, '${times(4, a)} + $b = ${4 * a + b}')
        : numQ('정사각형 $a개와 삼각형 $b개가 있어요. 꼭짓점은 모두 몇 개일까요?', 4 * a + 3 * b, '${times(4, a)} + ${times(3, b)} = ${4 * a + 3 * b}');
  },
  speed: (r, i) {
    final kind = r.nextInt(3);
    final deg = switch (kind) { 0 => rnd(r, 3, 16) * 5, 1 => 90, _ => rnd(r, 20, 34) * 5 };
    const names = ['예각', '직각', '둔각'];
    return pickWord(r, '어떤 각일까요?', names[kind], names, yeyo(names[kind]), figure: ElemAngleFigure(deg));
  },
  speedSeconds: 4,
);

final ElemUnit unitG3Plane = ElemUnit(
  id: 'g3-plane',
  grade: 3,
  term: 1,
  title: '평면도형',
  achievementCodes: const ['4수03-01', '4수03-02', '4수03-09', '4수03-10'],
  trees: [_g3Lines, _g3Angles, _g3RightShapes],
  applied: _g3PlaneApplied,
);

// ─────────────────────────────────────────────────────────────
// 3. 나눗셈
// ─────────────────────────────────────────────────────────────

const List<ElemThing> _divThings = [
  ElemThing.cookie,
  ElemThing.apple,
  ElemThing.candy,
  ElemThing.tangerine,
  ElemThing.ball,
  ElemThing.flower,
  ElemThing.balloon,
];

ElemGroupsFigure _groups(ElemThing t, int each, int groups) =>
    ElemGroupsFigure([for (var k = 0; k < groups; k++) ElemGroup(t, each)]);

WordSpec divWord(Random r, int i, {int maxQ = 9}) {
  final b = rnd(r, 2, 9), q = rnd(r, 2, maxQ);
  final n = b * q;
  final t = pick(r, _divThings);
  final share = i % 4 < 2;
  return share
      ? WordSpec(
          prompt: '${t.nameKo} ${eulReul('$n${t.counter}')} $b명에게 똑같이 나누어 주면 한 명에게 몇 ${t.counter}씩 줄 수 있을까요?',
          answer: '$q',
          explanation: '${divide(n, b)} = $q, 한 명에게 ${yeyo('$q${t.counter}씩')}.',
          expr: divide(n, b),
          wrongExprs: [divide(n, q == b ? b + 1 : q), times(n, b), minus(n, b)],
          figure: _groups(t, q, b),
          hint: '똑같이 나누면 나눗셈이에요.',
        )
      : WordSpec(
          prompt: '${t.nameKo} ${eulReul('$n${t.counter}')} 한 봉지에 $b${t.counter}씩 담으면 몇 봉지가 될까요?',
          answer: '$q',
          explanation: '${divide(n, b)} = $q, ${yeyo('$q봉지')}.',
          expr: divide(n, b),
          wrongExprs: [times(n, b), minus(n, b), plus(n, b)],
          figure: _groups(t, b, q),
          hint: '$b${t.counter}씩 몇 번 덜어 낼 수 있는지 생각해요.',
        );
}

final ElemTree _g3DivMeaning = conceptTree(
  id: '초3-나눗-01',
  title: '똑같이 나누기',
  codes: const ['4수01-05'],
  summary: '똑같이 나누는 상황과 몇씩 덜어 내는 상황을 나눗셈식으로 나타내요.',
  legacy: const ['div_02'],
  intro: introScreen('사탕 12개를 3명이 똑같이 나누어 가지려고 해요.', figure: _groups(ElemThing.candy, 4, 3)),
  teach: [
    talk('똑같이 나누기', '12개를 3명이 똑같이 나누면요?', '한 명에게 4개씩이에요. 12 ÷ 3 = 4라고 써요.',
        figure: _groups(ElemThing.candy, 4, 3)),
    talk('몇씩 덜어 내기', '12개를 3개씩 담으면 몇 봉지예요?', '3개씩 4번 덜어 낼 수 있어서 4봉지예요. 이것도 12 ÷ 3 = 4예요.',
        figure: _groups(ElemThing.candy, 3, 4)),
    talk('읽기', '12 ÷ 3 = 4는 어떻게 읽어요?', '12 나누기 3은 4와 같아요. 4를 몫, 12를 나누어지는 수, 3을 나누는 수라고 해요.'),
  ],
  core: coreScreen('■ ÷ ▲ = ● : ■를 ▲묶음으로 똑같이 / ▲씩 덜어 내면 ●', '나눗셈의 답을 몫이라고 해요.'),
  check: checkScreen('15 ÷ 5 = ?', const ['3', '5', '10'], 0, '15를 5씩 덜어 내면 3번이에요.'),
  stages: [
    stage('초3-나눗-01', 'compute', _c, '나눗셈의 뜻', 8, 'E3-DIV-01-C', (r, i) {
      final b = rnd(r, 2, 9), q = rnd(r, 2, 9);
      final t = pick(r, _divThings);
      return switch (i % 3) {
        0 => numQ('${divide(b * q, b)} = □', q, '${eulReul(b * q)} $b묶음으로 똑같이 나누면 하나에 ${yeyo('$q')}.',
            figure: _groups(t, q, b)),
        1 => numQ('${b * q}에서 $b씩 몇 번 빼면 0이 될까요?', q,
            '${b * q}에서 $b씩 $q번 빼면 0이 돼요. ${divide(b * q, b)} = $q', figure: _groups(t, b, q)),
        _ => choiceQ(r, '${t.nameKo} ${eulReul('${b * q}${t.counter}')} $b${t.counter}씩 묶은 그림이에요. 알맞은 나눗셈식은?', '${divide(b * q, b)} = $q',
            ['${divide(b * q, q)} = $b', '${times(b, q)} = ${b * q}', '${minus(b * q, b)} = ${b * q - b}']..removeWhere((e) => e == '${divide(b * q, b)} = $q'),
            '$b${t.counter}씩 $q묶음이에요.', figure: _groups(t, b, q)),
      };
    }),
    ...upperWordStages('초3-나눗-01', 'E3-DIV-01', (r, i) => divWord(r, i)),
  ],
);

final ElemTree _g3DivMul = conceptTree(
  id: '초3-나눗-02',
  title: '곱셈과 나눗셈의 관계',
  codes: const ['4수01-05'],
  summary: '곱셈식 하나로 나눗셈식 두 개를 만들어요.',
  legacy: const ['E-EQ-03', 'E-EQ-04', 'E-EQ-12'],
  intro: introScreen('의자가 한 줄에 4개씩 3줄 있어요. 곱셈식과 나눗셈식으로 나타내 봐요.', figure: const ElemArrayFigure(3, 4)),
  teach: [
    talk('곱셈식에서 나눗셈식으로', '3 × 4 = 12에서요?', '12 ÷ 3 = 4, 12 ÷ 4 = 3을 만들 수 있어요.', figure: const ElemArrayFigure(3, 4)),
    talk('□ 구하기', '□ × 6 = 42는요?', '42 ÷ 6 = 7이라서 □는 7이에요.', why: '곱셈과 나눗셈은 서로 거꾸로 하는 계산이에요.'),
  ],
  core: coreScreen('▲ × ● = ■ → ■ ÷ ▲ = ●, ■ ÷ ● = ▲', '나눗셈의 몫은 곱셈구구로 찾아요.'),
  check: checkScreen('6 × 7 = 42일 때 42 ÷ 7 = ?', const ['6', '7', '8'], 0, '42 ÷ 7 = 6이에요.'),
  stages: [
    stage('초3-나눗-02', 'compute', _c, '곱셈식 ↔ 나눗셈식', 7, 'E3-DIV-02-C', (r, i) {
      final a = rnd(r, 2, 9), b = rnd(r, 2, 9);
      final p = a * b;
      return switch (i % 4) {
        0 => numQ('${times(a, b)} = $p 이면 $p ÷ $a = □', b, '곱셈식을 거꾸로 보면 ${yeyo('$b')}.', figure: ElemArrayFigure(a, b)),
        1 => numQ('□ × $b = $p', a, '${divide(p, b)} = $a'),
        2 => numQ('$a × □ = $p', b, '${divide(p, a)} = $b'),
        _ => numQ('$p ÷ □ = $a', b, '${times(a, b)} = $p이므로 □는 ${yeyo('$b')}.'),
      };
    }),
  ],
);

final ElemTree _g3DivFacts = conceptTree(
  id: '초3-나눗-03',
  title: '곱셈구구로 몫 구하기',
  codes: const ['4수01-05'],
  summary: '나누는 수의 단 곱셈구구로 몫을 빠르게 찾아요.',
  legacy: const ['div_02', 'div_03', 'div_04', 'div_05', 'div_06', 'div_07', 'div_08', 'div_09'],
  intro: introScreen('56 ÷ 8은 8단에서 56을 찾으면 돼요.'),
  teach: [
    talk('나누는 수의 단', '56 ÷ 8은요?', '8 × 7 = 56이니까 몫은 7이에요.'),
    talk('0과 1', '0 ÷ 5와 7 ÷ 1은요?', '0을 나누면 몫은 0, 1로 나누면 나누어지는 수 그대로예요.'),
  ],
  core: coreScreen('■ ÷ ▲ → ▲단에서 ■를 찾아요.', '나누는 수가 같을 때 나누어지는 수가 커지면 몫도 커져요.'),
  check: checkScreen('63 ÷ 9 = ?', const ['6', '7', '8'], 1, '9 × 7 = 63이에요.'),
  stages: [
    stage('초3-나눗-03', 'compute', _c, '구구 나눗셈', 5, 'E3-DIV-03-C', (r, i) {
      final b = rnd(r, 2, 9), q = rnd(r, 1, 9);
      return numQ('${divide(b * q, b)} = □', q, '${times(b, q)} = ${b * q}이므로 몫은 ${yeyo('$q')}.');
    }),
    ...upperWordStages('초3-나눗-03', 'E3-DIV-03', (r, i) => divWord(r, i + 1)),
  ],
);

final ElemTree _g3Div1Applied = appliedTree(
  id: '초3-나눗-응용',
  title: '나눗셈 응용·심화',
  codes: const ['4수01-05', '4수01-06'],
  summary: '□가 있는 나눗셈, 어떤 수 구하기, 곱셈과 섞인 두 단계 문제를 풀어요.',
  legacy: const ['E-INEQ-07', 'E-EQ-15', 'E-EQ-16'],
  remember: '▲ × ● = ■ 이면 ■ ÷ ▲ = ●',
  core: '나눗셈 문장제: 똑같이 나누기, 몇씩 덜어 내기',
  typePrefix: 'E3-DIVX',
  titles: const ['□가 있는 나눗셈', '어떤 수 구하기', '나눗셈과 곱셈 섞기', '두 단계 문장제', '시간 단축 도전'],
  blank: (r, i) {
    final b = rnd(r, 2, 9), q = rnd(r, 2, 9);
    return i.isEven ? numQ('□ ÷ $b = $q', b * q, '${times(b, q)} = ${b * q}') : numQ('${b * q} ÷ □ = $q', b, '${divide(b * q, q)} = $b');
  },
  reverse: (r, i) {
    final b = rnd(r, 2, 9), q = rnd(r, 2, 9);
    return i.isEven
        ? numQ('어떤 수를 ${euro(b)} 나누었더니 몫이 ${iGa(q)} 되었어요. 어떤 수는?', b * q, '${times(b, q)} = ${b * q}')
        : numQ('어떤 수에 ${eulReul(b)} 곱해야 할 것을 잘못하여 나누었더니 ${iGa(q)} 되었어요. 바르게 계산하면?', b * q * b,
            '어떤 수는 ${times(b, q)} = ${b * q}, 바른 계산은 ${times(b * q, b)} = ${b * q * b}');
  },
  mix: (r, i) {
    final b = rnd(r, 2, 9), q = rnd(r, 2, 9), c = rnd(r, 2, 5);
    return i.isEven
        ? numQ('${divide(b * q, b)} × $c = □', q * c, '${divide(b * q, b)} = $q, ${times(q, c)} = ${q * c}')
        : numQ('${divide(b * q, b)} + ${divide(b * c, c)} = □', q + b, '$q + $b = ${q + b}');
  },
  twoStep: (r, i) {
    final b = rnd(r, 2, 6), q = rnd(r, 3, 9), extra = rnd(r, 1, b * q - 2);
    return i.isEven
        ? numQ('구슬을 형이 ${b * q - extra}개, 동생이 $extra개 가지고 있어요. 모두 모아 $b명이 똑같이 나누면 한 명이 몇 개씩 가질까요?', q,
            '${plus(b * q - extra, extra)} = ${b * q}, ${divide(b * q, b)} = $q')
        : numQ('한 상자에 $b개씩 든 빵이 $q상자 있어요. 이 빵을 $q명에게 똑같이 나누면 한 명이 몇 개씩 받을까요?', b,
            '${times(b, q)} = ${b * q}, ${divide(b * q, q)} = $b');
  },
  speed: (r, i) {
    final b = rnd(r, 2, 9), q = rnd(r, 1, 9);
    return numQ('${divide(b * q, b)} = □', q, '${times(b, q)} = ${b * q}');
  },
  speedSeconds: 3,
);

final ElemUnit unitG3Div1 = ElemUnit(
  id: 'g3-div1',
  grade: 3,
  term: 1,
  title: '나눗셈',
  achievementCodes: const ['4수01-05', '4수01-06'],
  trees: [_g3DivMeaning, _g3DivMul, _g3DivFacts],
  applied: _g3Div1Applied,
);

// ─────────────────────────────────────────────────────────────
// 4. 곱셈 (1학기): (두 자리 수) × (한 자리 수)
// ─────────────────────────────────────────────────────────────

WordSpec mulWord(Random r, int i, int a, int b) {
  final scenes = <(String, String)>[
    ('한 상자에 연필이 $a자루씩 들어 있어요. $b상자에는 연필이 모두 몇 자루일까요?', '자루'),
    ('버스 한 대에 $a명씩 탔어요. 버스 $b대에는 모두 몇 명이 탔을까요?', '명'),
    ('하루에 줄넘기를 $a번씩 했어요. $b일 동안 모두 몇 번 했을까요?', '번'),
    ('한 묶음에 색종이가 $a장이에요. $b묶음은 모두 몇 장일까요?', '장'),
    ('구슬을 한 줄에 $a개씩 $b줄 꿰었어요. 구슬은 모두 몇 개일까요?', '개'),
  ];
  final s = scenes[i % scenes.length];
  return WordSpec(
    prompt: s.$1,
    answer: '${a * b}',
    explanation: '${times(a, b)} = ${a * b}, ${yeyo('${a * b}${s.$2}')}.',
    expr: times(a, b),
    wrongExprs: [plus(a, b), times(a, b + 1), divide(a, b)],
    figure: ElemTableFigure(const ['한 묶음', '묶음 수', '모두'], [
      ['$a', '$b', '?'],
    ]),
    hint: '같은 수씩 여러 번 → 곱셈',
  );
}

final ElemTree _g3Mul1 = conceptTree(
  id: '초3-곱셈1-01',
  title: '(두 자리 수) × (한 자리 수)',
  codes: const ['4수01-04'],
  summary: '십의 자리와 일의 자리를 따로 곱해 더해요. 올림이 있으면 윗자리에 더해요.',
  legacy: const ['E-MUL-10'],
  intro: introScreen('한 상자에 사과가 23개씩 3상자 있어요. 모두 몇 개일까요?',
      figure: const ElemPlaceValueFigure(tens: 6, ones: 9)),
  teach: [
    talk('올림이 없는 곱셈', '23 × 3은요?', '20 × 3 = 60, 3 × 3 = 9, 합쳐서 69예요.', figure: const ElemPlaceValueFigure(tens: 6, ones: 9)),
    talk('일의 자리에서 올림', '16 × 4는요?', '6 × 4 = 24, 4를 쓰고 2를 올려요. 1 × 4 + 2 = 6. 64예요.'),
    talk('십의 자리에서 올림', '52 × 3은요?', '2 × 3 = 6, 50 × 3 = 150. 156이에요.', why: '십 모형 15개는 백 모형 1개와 십 모형 5개예요.'),
  ],
  core: coreScreen('(몇십 × 몇) + (몇 × 몇)', '올림한 수는 윗자리 곱에 더해요.'),
  check: checkScreen('34 × 2 = ?', const ['68', '64', '86'], 0, '30 × 2 = 60, 4 × 2 = 8. 68이에요.'),
  stages: [
    stage('초3-곱셈1-01', 'compute', _c, '(두 자리) × (한 자리)', 9, 'E3-MUL-01-C', (r, i) {
      final (a, b) = switch (i % 4) {
        0 => (rnd(r, 1, 4) * 10 + rnd(r, 1, 2), rnd(r, 2, 3)),
        1 => (rnd(r, 1, 4) * 10 + rnd(r, 4, 9), rnd(r, 2, 5)),
        2 => (rnd(r, 4, 9) * 10 + rnd(r, 1, 2), rnd(r, 3, 4)),
        _ => (rnd(r, 3, 9) * 10 + rnd(r, 3, 9), rnd(r, 3, 9)),
      };
      return numQ('${times(a, b)} = □', a * b,
          '${times(a ~/ 10 * 10, b)} = ${a ~/ 10 * 10 * b}, ${times(a % 10, b)} = ${a % 10 * b}, 합은 ${yeyo('${a * b}')}.');
    }),
    stage('초3-곱셈1-01', 'tens', _c, '(몇십) × (몇)', 5, 'E3-MUL-01-T', (r, i) {
      final a = rnd(r, 1, 9) * 10, b = rnd(r, 2, 9);
      return i.isEven
          ? numQ('${times(a, b)} = □', a * b, '${times(a ~/ 10, b)} = ${a ~/ 10 * b}에 0을 붙여 ${yeyo('${a * b}')}.')
          : numQ('$b × □ = ${a * b}', a, '${times(b, a)} = ${a * b}');
    }),
    ...upperWordStages('초3-곱셈1-01', 'E3-MUL-01', (r, i) => mulWord(r, i, rnd(r, 12, 49), rnd(r, 2, 6))),
  ],
);

final ElemTree _g3MulEstimate = conceptTree(
  id: '초3-곱셈1-02',
  title: '곱셈 어림하기',
  codes: const ['4수01-08'],
  summary: '두 자리 수를 몇십으로 어림해 곱을 짐작해요.',
  intro: introScreen('한 묶음 29장인 색종이 4묶음은 대략 몇 장일까요?'),
  teach: [
    talk('몇십으로 어림', '29 × 4는 대략요?', '29를 30으로 보면 30 × 4 = 120, 약 120장이에요.'),
    talk('확인하기', '실제로는요?', '29 × 4 = 116이에요. 어림한 120과 가까우니 알맞아요.'),
  ],
  core: coreScreen('가까운 몇십 × 몇 으로 어림해요.', '어림은 계산 결과가 맞는지 확인할 때 써요.'),
  check: checkScreen('41 × 5를 어림하면?', const ['약 150', '약 200', '약 250'], 1, '40 × 5 = 200이에요.'),
  stages: [
    stage('초3-곱셈1-02', 'compute', _c, '몇십으로 어림하기', 8, 'E3-MUL-02-C', (r, i) {
      final t = rnd(r, 2, 9);
      final a = t * 10 + pick<int>(r, const [-2, -1, 1, 2]);
      final b = rnd(r, 2, 9);
      return i.isEven
          ? numQ('${eulReul(times(a, b))} 몇십 × 몇으로 어림하면 약 □', t * 10 * b, '$a → ${t * 10}, ${times(t * 10, b)} = ${t * 10 * b}')
          : choiceQ(r, '${times(a, b)}의 값에 가장 가까운 것은?', '${t * 10 * b}',
              ['${(t + 1) * 10 * b}', '${(t - 1) * 10 * b}', '${t * b}']..shuffle(r), '${eunNeun(a)} 약 ${t * 10}, ${times(t * 10, b)} = ${t * 10 * b}');
    }),
  ],
);

final ElemTree _g3Mul1Applied = appliedTree(
  id: '초3-곱셈1-응용',
  title: '곱셈 응용·심화(1학기)',
  codes: const ['4수01-04', '4수01-08'],
  summary: '□가 있는 곱셈, 거꾸로 생각하기, 덧셈과 섞인 두 단계 문제를 풀어요.',
  legacy: const ['E-MUL-10'],
  remember: '(두 자리) × (한 자리) = (몇십 × 몇) + (몇 × 몇)',
  core: '올림한 수를 잊지 말아요.',
  typePrefix: 'E3-MUL1X',
  titles: const ['□가 있는 곱셈', '거꾸로 생각하기', '곱셈과 덧셈·뺄셈', '두 단계 문장제', '시간 단축 도전'],
  blank: (r, i) {
    final a = rnd(r, 11, 49), b = rnd(r, 2, 9);
    return i.isEven ? numQ('□ × $b = ${a * b}', a, '${divide(a * b, b)} = $a') : numQ('$a × □ = ${a * b}', b, '${divide(a * b, a)} = $b');
  },
  reverse: (r, i) {
    final a = rnd(r, 12, 39), b = rnd(r, 2, 6);
    return numQ('어떤 수에 ${eulReul(b)} 더해야 할 것을 잘못하여 곱했더니 ${iGa(a * b)} 되었어요. 바르게 계산하면?', a + b,
        '어떤 수는 ${a * b} ÷ $b = $a, 바른 계산은 ${plus(a, b)} = ${a + b}');
  },
  mix: (r, i) {
    final a = rnd(r, 12, 49), b = rnd(r, 2, 6), c = rnd(r, 5, 23);
    return i.isEven
        ? numQ('${times(a, b)} + $c = □', a * b + c, '${times(a, b)} = ${a * b}, ${plus(a * b, c)} = ${a * b + c}')
        : numQ('${times(a, b)} $kMinus $c = □', a * b - c, '${times(a, b)} = ${a * b}, ${minus(a * b, c)} = ${a * b - c}');
  },
  twoStep: (r, i) {
    final a = rnd(r, 12, 35), b = rnd(r, 3, 6), c = rnd(r, 2, 9);
    return i.isEven
        ? numQ('한 봉지에 귤이 $a개씩 $b봉지 있고, 낱개로 $c개가 더 있어요. 귤은 모두 몇 개일까요?', a * b + c, '${times(a, b)} + $c = ${a * b + c}')
        : numQ('한 상자에 $a개씩 든 공책을 $b상자 사서 $c권을 나누어 주었어요. 남은 공책은 몇 권일까요?', a * b - c, '${times(a, b)} $kMinus $c = ${a * b - c}');
  },
  speed: (r, i) {
    final a = rnd(r, 11, 49), b = rnd(r, 2, 5);
    return numQ('${times(a, b)} = □', a * b, '${times(a, b)} = ${a * b}');
  },
  speedSeconds: 7,
);

final ElemUnit unitG3Mul1 = ElemUnit(
  id: 'g3-mul1',
  grade: 3,
  term: 1,
  title: '곱셈',
  achievementCodes: const ['4수01-04', '4수01-08'],
  trees: [_g3Mul1, _g3MulEstimate],
  applied: _g3Mul1Applied,
);

// ─────────────────────────────────────────────────────────────
// 5. 길이와 시간
// ─────────────────────────────────────────────────────────────

final ElemTree _g3MmKm = conceptTree(
  id: '초3-길이시간-01',
  title: '1 mm와 1 km',
  codes: const ['4수03-13', '4수03-14'],
  summary: '1 cm = 10 mm, 1 km = 1000 m를 알고 단위를 바꾸어요.',
  legacy: const ['E-UNIT-01'],
  intro: introScreen('클립의 길이는 cm로 재기에 애매하고, 학교에서 공원까지는 m로 재기에 너무 멀어요.',
      figure: const ElemRulerFigure(length: 3, about: true, label: '클립')),
  teach: [
    talk('1 mm', '1 cm보다 작은 단위는요?', '1 cm를 10칸으로 똑같이 나눈 한 칸이 1 mm예요. 1 cm = 10 mm.'),
    talk('몇 cm 몇 mm', '3 cm 4 mm는 몇 mm예요?', '30 mm와 4 mm, 34 mm예요.'),
    talk('1 km', '1000 m는요?', '1 km(1 킬로미터)예요. 2 km 300 m는 2300 m예요.'),
  ],
  core: coreScreen('1 cm = 10 mm, 1 km = 1000 m', '큰 단위를 작은 단위로 바꾸면 수가 커져요.'),
  check: checkScreen('5 cm 2 mm = □ mm', const ['52', '502', '25'], 0, '50 mm + 2 mm = 52 mm예요.'),
  stages: [
    stage('초3-길이시간-01', 'compute', _c, '단위 바꾸기', 9, 'E3-LEN-01-C', (r, i) {
      final cm = rnd(r, 1, 29), mm = rnd(r, 1, 9), km = rnd(r, 1, 9), m = rnd(r, 1, 99) * 10;
      return switch (i % 5) {
        0 => numQ('$cm cm $mm mm = □ mm', cm * 10 + mm, '$cm cm = ${cm * 10} mm, 더하면 ${cm * 10 + mm} mm'),
        1 => numQ('${cm * 10 + mm} mm = □ cm $mm mm', cm, '${cm * 10 + mm} mm = ${cm * 10} mm + $mm mm'),
        2 => numQ('$km km $m m = □ m', km * 1000 + m, '$km km = ${km * 1000} m, 더하면 ${km * 1000 + m} m'),
        3 => numQ('${km * 1000 + m} m = $km km □ m', m, '${km * 1000 + m} m = ${km * 1000} m + $m m'),
        _ => () {
            final (what, unit) = pick(r, const [
              ('서울에서 부산까지의 거리', 'km'),
              ('마라톤 코스의 길이', 'km'),
              ('개미의 몸길이', 'mm'),
              ('동전의 두께', 'mm'),
              ('교실 문의 높이', 'm'),
              ('수영장의 길이', 'm'),
              ('공책의 긴 쪽 길이', 'cm'),
              ('필통의 길이', 'cm'),
            ]);
            return pickWord(r, '$what에 알맞은 단위는?', unit, const ['mm', 'cm', 'm', 'km'], '${eunNeun(what)} $unit로 나타내기 알맞아요.',
                count: 4);
          }(),
      };
    }),
  ],
);

String hm(int h, int m) => m == 0 ? '$h시' : '$h시 $m분';
String dur(int h, int m) => h == 0 ? '$m분' : (m == 0 ? '$h시간' : '$h시간 $m분');
String ms(int m, int s) => m == 0 ? '$s초' : (s == 0 ? '$m분' : '$m분 $s초');

final ElemTree _g3Seconds = conceptTree(
  id: '초3-길이시간-02',
  title: '1초와 시간의 단위',
  codes: const ['4수03-15'],
  summary: '초침을 읽고, 1분 = 60초로 시간의 단위를 바꾸어요.',
  legacy: const ['E-TIME-02'],
  intro: introScreen('100 m 달리기 기록은 분으로 재기엔 너무 짧아요. 더 작은 단위가 필요해요.',
      figure: const ElemClockFigure(3, 10, second: 25)),
  teach: [
    talk('초바늘', '가장 가늘고 빨리 도는 바늘은요?', '초바늘이에요. 작은 눈금 한 칸이 1초예요.', figure: const ElemClockFigure(3, 10, second: 25)),
    talk('1분 = 60초', '초바늘이 한 바퀴 돌면요?', '60초가 지나요. 60초는 1분이에요.'),
    talk('바꾸기', '2분 15초는 몇 초예요?', '120초와 15초, 135초예요.'),
  ],
  core: coreScreen('1분 = 60초, 1시간 = 60분', '초바늘이 숫자 1을 가리키면 5초, 2를 가리키면 10초예요.'),
  check: checkScreen('1분 30초 = □초', const ['90', '130', '70'], 0, '60초 + 30초 = 90초예요.'),
  stages: [
    stage('초3-길이시간-02', 'compute', _c, '초 읽기 · 바꾸기', 9, 'E3-TIME-01-C', (r, i) {
      final m = rnd(r, 1, 5), s = rnd(r, 1, 59), h = rnd(r, 1, 12), mm = rnd(r, 0, 59);
      final sec = rnd(r, 1, 11) * 5 + pick<int>(r, const [0, 0, 1, 2, 3, 4]);
      return switch (i % 3) {
        0 => numQ('초바늘이 가리키는 시각은 몇 초일까요?', sec, '작은 눈금 한 칸이 1초, 숫자 한 칸이 5초예요. ${yeyo('$sec초')}.',
            figure: ElemClockFigure(h, mm, second: sec)),
        1 => numQ('${ms(m, s)} = □초', m * 60 + s, '${m * 60}초 + $s초 = ${m * 60 + s}초'),
        _ => numQ('${m * 60 + s}초 = $m분 □초', s, '${m * 60 + s}초에서 ${m * 60}초가 $m분, 남은 ${yeyo('$s초')}.'),
      };
    }),
  ],
);

WordSpec timeWord(Random r, int i) {
  final h = rnd(r, 8, 15), m = rnd(r, 1, 11) * 5, dh = rnd(r, 1, 3), dm = rnd(r, 1, 11) * 5;
  final endM = h * 60 + m + dh * 60 + dm;
  final act = pick(r, const ['영화', '박물관 견학', '축구 경기', '요리 수업', '등산']);
  if (i.isOdd) {
    return WordSpec(
      prompt: '${eulReul(act)} ${hm(h, m)}에 시작해서 ${dur(dh, dm)} 동안 했어요. 끝난 시각의 분은 몇 분일까요?',
      answer: '${endM % 60}',
      explanation: '${hm(h, m)} + ${dur(dh, dm)} = ${hm(endM ~/ 60, endM % 60)}',
      expr: '${hm(h, m)} + ${dur(dh, dm)}',
      wrongExprs: ['${hm(h, m)} − ${dur(dh, dm)}', '${hm(h, m)} + ${dur(dh + 1, dm)}'],
      figure: ElemClockFigure(h, m),
      hint: '분끼리 더해 60분이 넘으면 1시간으로 바꿔요.',
    );
  }
  return WordSpec(
    prompt: '${eulReul(act)} ${hm(h, m)}에 시작해서 ${hm(endM ~/ 60, endM % 60)}에 끝냈어요. 모두 몇 분 동안 했을까요?',
    answer: '${dh * 60 + dm}',
    explanation: '${dur(dh, dm)} = ${dh * 60 + dm}분',
    expr: '${hm(endM ~/ 60, endM % 60)} − ${hm(h, m)}',
    wrongExprs: ['${hm(endM ~/ 60, endM % 60)} + ${hm(h, m)}', '${hm(h, m)} − ${hm(endM ~/ 60, endM % 60)}'],
    figure: ElemClockFigure(endM ~/ 60, endM % 60),
    hint: '끝난 시각에서 시작한 시각을 빼요.',
  );
}

final ElemTree _g3TimeCalc = conceptTree(
  id: '초3-길이시간-03',
  title: '시간의 덧셈과 뺄셈',
  codes: const ['4수03-16'],
  summary: '시는 시끼리, 분은 분끼리, 초는 초끼리 계산하고 60이 넘으면 바꾸어요.',
  legacy: const ['E-TIME-04', 'E-TIME-05'],
  intro: introScreen('9시 40분에 시작한 수업이 1시간 35분 걸리면 언제 끝날까요?', figure: const ElemClockFigure(9, 40)),
  teach: [
    talk('시각 + 시간', '9시 40분 + 1시간 35분은요?', '분끼리 40 + 35 = 75분 = 1시간 15분. 9 + 1 + 1 = 11시. 11시 15분이에요.'),
    talk('시각 − 시각', '3시 20분 − 1시 45분은요?', '20분에서 45분을 못 빼니 1시간을 60분으로 바꿔요. 80 − 45 = 35분, 2 − 1 = 1시간. 1시간 35분이에요.'),
  ],
  core: coreScreen('같은 단위끼리 계산하고, 60분 = 1시간, 60초 = 1분으로 바꿔요.', '시각 + 시간 = 시각, 시각 − 시각 = 시간'),
  check: checkScreen('2분 40초 + 1분 30초 = ?', const ['3분 70초', '4분 10초', '3분 10초'], 1, '70초 = 1분 10초, 모두 4분 10초예요.'),
  stages: [
    stage('초3-길이시간-03', 'compute', _c, '시간 계산', 12, 'E3-TIME-02-C', (r, i) {
      final a = rnd(r, 1, 5), b = rnd(r, 10, 55), c = rnd(r, 1, 3), d = rnd(r, 10, 55);
      return switch (i % 4) {
        0 => () {
            final t = (a + c) * 60 + b + d;
            return choiceQ(r, '${ms(a, b)} + ${ms(c, d)} = ?', ms(t ~/ 60, t % 60),
                [ms(a + c, b + d), ms(t ~/ 60 + 1, t % 60), ms(t ~/ 60, (t + 10) % 60)], '초끼리 ${b + d}초, 60초가 넘으면 1분으로 바꿔요.');
          }(),
        1 => () {
            final h = rnd(r, 7, 13), m = b, t = h * 60 + m + c * 60 + d;
            return numQ('${hm(h, m)} + ${dur(c, d)} = □시${t % 60 == 0 ? '' : ' ${t % 60}분'}', t ~/ 60,
                '분끼리 ${m + d}분, 시끼리 더해 ${hm(t ~/ 60, t % 60)}');
          }(),
        2 => () {
            final total = (a + c) * 60 + b + d, big = max(total, a * 60 + b), small = min(total, a * 60 + b);
            return numQ('${ms(big ~/ 60, big % 60)} − ${ms(small ~/ 60, small % 60)} = □초', big - small,
                '$big초 − $small초 = ${big - small}초');
          }(),
        _ => () {
            final h = rnd(r, 9, 16), m = rnd(r, 1, 11) * 5, dm = rnd(r, 20, 110);
            final s = h * 60 + m - dm;
            return numQ('${hm(h, m)} − ${hm(s ~/ 60, s % 60)} = □분', dm, '두 시각의 차는 ${yeyo('$dm분')}.');
          }(),
      };
    }),
    ...upperWordStages('초3-길이시간-03', 'E3-TIME-02', timeWord),
  ],
);

final ElemTree _g3LenTimeApplied = appliedTree(
  id: '초3-길이시간-응용',
  title: '길이와 시간 응용·심화',
  codes: const ['4수03-13', '4수03-14', '4수03-15', '4수03-16'],
  summary: '길이와 시간을 단위에 맞추어 더하고 빼는 생활 문제를 풀어요.',
  legacy: const ['E-UNIT-01', 'E-TIME-04'],
  remember: '1 cm = 10 mm, 1 km = 1000 m, 1분 = 60초',
  core: '같은 단위끼리 계산해요.',
  typePrefix: 'E3-LTX',
  titles: const ['단위가 섞인 □', '거꾸로 생각하기', '길이 더하고 빼기', '두 단계 문제', '시간 단축 도전'],
  blank: (r, i) {
    final km = rnd(r, 1, 5), m = rnd(r, 1, 9) * 100, m2 = rnd(r, 1, 9) * 100;
    final t = km * 1000 + m + m2;
    return i.isEven
        ? numQ('$km km $m m + $m2 m = □ m', t, '${km * 1000 + m} m + $m2 m = $t m')
        : numQ('$km km $m m + □ m = ${t ~/ 1000} km ${t % 1000} m', m2, '$t m − ${km * 1000 + m} m = $m2 m');
  },
  reverse: (r, i) {
    final h = rnd(r, 9, 15), m = rnd(r, 0, 11) * 5, dh = rnd(r, 1, 2), dm = rnd(r, 1, 11) * 5;
    final s = h * 60 + m - dh * 60 - dm;
    return numQ('${dur(dh, dm)} 동안 공부했더니 ${iGa(hm(h, m))} 되었어요. 공부를 시작한 시각은 □시${s % 60 == 0 ? '' : ' ${s % 60}분'}',
        s ~/ 60, '${hm(h, m)} − ${dur(dh, dm)} = ${hm(s ~/ 60, s % 60)}');
  },
  mix: (r, i) {
    final a = rnd(r, 2, 9), b = rnd(r, 1, 9), c = rnd(r, 1, a - 1), d = rnd(r, 1, 9);
    return i.isEven
        ? numQ('$a cm $b mm + $c cm $d mm = □ mm', (a + c) * 10 + b + d, '${a * 10 + b} mm + ${c * 10 + d} mm = ${(a + c) * 10 + b + d} mm')
        : numQ('$a cm $b mm − $c cm $d mm = □ mm', (a - c) * 10 + b - d, '${a * 10 + b} mm − ${c * 10 + d} mm = ${(a - c) * 10 + b - d} mm');
  },
  twoStep: (r, i) {
    final a = rnd(r, 1, 3) * 1000 + rnd(r, 1, 9) * 100, b = rnd(r, 1, 2) * 1000 + rnd(r, 1, 9) * 50;
    if (i.isEven) {
      return numQ('집에서 도서관까지 $a m, 도서관에서 공원까지 $b m예요. 집에서 도서관을 거쳐 공원까지 갔다가 같은 길로 돌아오면 모두 몇 m일까요?',
          2 * (a + b), '${plus(a, b)} = ${a + b}, 왕복이라 ${times(a + b, 2)} = ${2 * (a + b)}');
    }
    final m = rnd(r, 1, 3), sec = rnd(r, 1, 11) * 5, days = rnd(r, 2, 5);
    final one = m * 60 + sec;
    return numQ('하루에 줄넘기를 ${ms(m, sec)}씩 $days일 동안 했어요. 모두 몇 초 동안 했을까요?', one * days,
        '하루 $one초, ${times(one, days)} = ${one * days}');
  },
  speed: (r, i) {
    final cm = rnd(r, 1, 19), mm = rnd(r, 1, 9), mi = rnd(r, 1, 9);
    return i.isEven ? numQ('$cm cm $mm mm = □ mm', cm * 10 + mm, '${cm * 10 + mm} mm') : numQ('$mi분 $mm초 = □초', mi * 60 + mm, '${mi * 60 + mm}초');
  },
  speedSeconds: 5,
);

final ElemUnit unitG3LenTime = ElemUnit(
  id: 'g3-lentime',
  grade: 3,
  term: 1,
  title: '길이와 시간',
  achievementCodes: const ['4수03-13', '4수03-14', '4수03-15', '4수03-16'],
  trees: [_g3MmKm, _g3Seconds, _g3TimeCalc],
  applied: _g3LenTimeApplied,
);

// ─────────────────────────────────────────────────────────────
// 6. 분수와 소수
// ─────────────────────────────────────────────────────────────

ElemFracShape _shape(Random r) => pick(r, const [ElemFracShape.bar, ElemFracShape.circle]);

final ElemTree _g3FracIntro = conceptTree(
  id: '초3-분소-01',
  title: '똑같이 나누기와 분수',
  codes: const ['4수01-09', '4수01-10'],
  summary: '전체를 똑같이 나눈 것 중의 몇을 분수로 나타내요.',
  intro: introScreen('피자 한 판을 4조각으로 똑같이 나누어 1조각을 먹었어요.', figure: const ElemFractionFigure(1, 4, shape: ElemFracShape.circle)),
  teach: [
    talk('똑같이 나누기', '모양이 같으면 똑같이 나눈 거예요?', '모양은 달라도 괜찮아요. 나눈 각 조각의 양이 같아야 해요.'),
    talk('분수', '4로 똑같이 나눈 것 중의 1은요?', '1/4(4분의 1)이라고 써요. 아래가 분모 4, 위가 분자 1이에요.',
        figure: const ElemFractionFigure(1, 4)),
    talk('남은 부분', '먹고 남은 부분은요?', '4조각 중 3조각, 3/4이에요.', figure: const ElemFractionFigure(3, 4, shape: ElemFracShape.circle)),
  ],
  core: coreScreen('전체를 ■로 똑같이 나눈 것 중의 ▲ → ▲/■', '분모는 나눈 수, 분자는 가리키는 수예요. 답은 3/4처럼 써요.'),
  check: checkScreen('색칠한 부분은 전체의 얼마?', const ['2/5', '3/5', '2/3'], 0, '5칸 중 2칸이에요.', figure: const ElemFractionFigure(2, 5)),
  stages: [
    stage('초3-분소-01', 'compute', _c, '분수로 나타내기', 7, 'E3-FR-01-C', (r, i) {
      final d = rnd(r, 2, 10), n = rnd(r, 1, d - 1);
      final f = ElemFractionFigure(n, d, shape: _shape(r));
      return switch (i % 4) {
        0 => strQ('색칠한 부분은 전체의 얼마일까요?', fr(n, d), '$d칸 중 $n칸이라 ${yeyo(fr(n, d))}.', figure: f),
        1 => strQ('색칠하지 않은 부분은 전체의 얼마일까요?', fr(d - n, d), '$d칸 중 ${d - n}칸이라 ${yeyo(fr(d - n, d))}.', figure: f),
        2 => numQ('${fr(n, d)}의 분모는 무엇일까요?', d, '아래에 있는 수 ${iGa(d)} 분모예요.'),
        _ => numQ('${fr(n, d)}에서 분자는 무엇일까요?', n, '위에 있는 수가 분자예요.'),
      };
    }),
  ],
);

final ElemTree _g3UnitFrac = conceptTree(
  id: '초3-분소-02',
  title: '단위분수와 분수의 크기',
  codes: const ['4수01-10', '4수01-11'],
  summary: '단위분수가 몇 개인지 알고, 분모가 같은 분수와 단위분수의 크기를 비교해요.',
  intro: introScreen('같은 크기의 빵을 3명이 나누는 것과 5명이 나누는 것, 한 사람 몫은 어느 쪽이 클까요?',
      figure: const ElemFractionFigure(1, 3, shape: ElemFracShape.circle)),
  teach: [
    talk('단위분수', '1/3, 1/5처럼 분자가 1인 분수는요?', '단위분수라고 해요.'),
    talk('단위분수의 크기', '1/3과 1/5 중 어느 것이 커요?', '1/3이 커요. 분모가 작을수록 한 조각이 커요.',
        why: '똑같이 나누는 수가 많을수록 한 조각은 작아지기 때문이에요.', figure: const ElemFractionFigure(1, 5)),
    talk('분모가 같은 분수', '3/7과 5/7은요?', '1/7이 3개와 5개, 5/7이 더 커요.', figure: const ElemFractionFigure(5, 7)),
  ],
  core: coreScreen('분모가 같으면 분자가 큰 쪽이 커요. 단위분수는 분모가 작은 쪽이 커요.', '▲/■는 1/■가 ▲개예요.'),
  check: checkScreen('더 큰 분수는?', const ['1/4', '1/6'], 0, '분모가 작은 1/4이 더 커요.'),
  stages: [
    stage('초3-분소-02', 'compute', _c, '분수의 크기 비교', 7, 'E3-FR-02-C', (r, i) {
      final d = rnd(r, 3, 12), a = rnd(r, 1, d - 1);
      var b = rnd(r, 1, d - 1);
      if (b == a) b = a == 1 ? 2 : a - 1;
      final e = rnd(r, 2, 12);
      final f = e == d ? (d == 12 ? 11 : d + 1) : e;
      return switch (i % 4) {
        0 => choiceQ(r, '더 큰 분수는?', fr(max(a, b), d), [fr(min(a, b), d)], '분모가 같으면 분자가 큰 ${yeyo(fr(max(a, b), d))}.', count: 2),
        1 => choiceQ(r, '더 큰 분수는?', fr(1, min(d, f)), [fr(1, max(d, f))], '단위분수는 분모가 작을수록 커요.', count: 2),
        2 => numQ('${eunNeun(fr(a, d))} ${iGa(fr(1, d))} 몇 개일까요?', a, '분자가 ${raseo(a)} ${yeyo('$a개')}.'),
        _ => strQ('${iGa(fr(1, d))} $a개이면 얼마일까요?', fr(a, d), '분자가 $a인 ${yeyo(fr(a, d))}.'),
      };
    }),
  ],
);

final ElemTree _g3Decimal = conceptTree(
  id: '초3-분소-03',
  title: '소수 알아보기',
  codes: const ['4수01-12', '4수01-14'],
  summary: '1/10을 0.1로 쓰고, 소수 한 자리 수를 읽고 크기를 비교해요.',
  intro: introScreen('1 cm를 10칸으로 나눈 한 칸, 1 mm는 몇 cm일까요?', figure: const ElemFractionFigure(1, 10, shape: ElemFracShape.grid)),
  teach: [
    talk('0.1', '1/10을 다르게 쓸 수 있어요?', '0.1(영 점 일)이라고 써요. 0.1, 0.2, 0.3처럼 쓰는 수를 소수라고 해요.',
        figure: const ElemFractionFigure(3, 10, shape: ElemFracShape.grid)),
    talk('몇 점 몇', '3 cm 7 mm는 몇 cm예요?', '7 mm = 0.7 cm라서 3.7 cm예요. 3.7은 0.1이 37개예요.'),
    talk('크기 비교', '2.4와 2.7은요?', '자연수 부분이 같으면 소수 부분을 비교해요. 2.7이 더 커요.'),
  ],
  core: coreScreen('1/10 = 0.1, ■ cm ▲ mm = ■.▲ cm', '소수점(.)은 자판의 점 단추로 써요.'),
  check: checkScreen('0.1이 8개이면?', const ['0.8', '8', '0.08'], 0, '0.8이에요.'),
  stages: [
    stage('초3-분소-03', 'compute', _c, '소수 쓰기 · 바꾸기', 8, 'E3-DEC-01-C', (r, i) {
      final a = rnd(r, 0, 19), b = rnd(r, 1, 9);
      final v = dec(a * 10 + b, 1);
      return switch (i % 5) {
        0 => strQ('색칠한 부분을 소수로 나타내면?', dec(b, 1), '10칸 중 $b칸, ${fr(b, 10)} = ${yeyo(dec(b, 1))}.',
            figure: ElemFractionFigure(b, 10, shape: ElemFracShape.grid)),
        1 => strQ('$a cm $b mm = □ cm', v, '$b mm = ${dec(b, 1)} cm, 그래서 ${yeyo('$v cm')}.'),
        2 => numQ('${eunNeun(v)} 0.1이 몇 개일까요?', a * 10 + b, '$a은 0.1이 ${a * 10}개, ${dec(b, 1)}은 $b개, 모두 ${yeyo('${a * 10 + b}개')}.'),
        3 => strQ('0.1이 ${a * 10 + b}개이면?', v, yeyo(v)),
        _ => strQ('${fr(b, 10)}을 소수로 쓰면?', dec(b, 1), yeyo(dec(b, 1))),
      };
    }),
    stage('초3-분소-03', 'compare', _c, '소수의 크기 비교', 6, 'E3-DEC-01-K', (r, i) {
      final a = rnd(r, 1, 99);
      var b = rnd(r, 1, 99);
      if (b == a) b = a + 1;
      return choiceQ(r, '더 큰 수는?', dec(max(a, b), 1), [dec(min(a, b), 1)],
          '자연수 부분, 그다음 소수 부분을 비교해요. ${eunNeun(dec(max(a, b), 1))} 더 커요.', count: 2);
    }),
  ],
);

final ElemTree _g3FracDecApplied = appliedTree(
  id: '초3-분소-응용',
  title: '분수와 소수 응용·심화',
  codes: const ['4수01-09', '4수01-10', '4수01-11', '4수01-12', '4수01-14'],
  summary: '분수와 소수를 바꾸고, 크기를 비교하고, 생활 장면에 써요.',
  remember: '1/10 = 0.1, 분모가 같으면 분자가 큰 분수가 커요.',
  core: '단위분수는 분모가 작을수록 커요.',
  figure: const ElemFractionFigure(7, 10, shape: ElemFracShape.grid),
  typePrefix: 'E3-FDX',
  titles: const ['□ 안의 수', '거꾸로 생각하기', '분수·소수 섞어 비교', '두 단계 문제', '시간 단축 도전'],
  blank: (r, i) {
    final d = rnd(r, 3, 12), a = rnd(r, 1, d - 1);
    if (i.isEven) {
      return numQ('${eunNeun(fr(a, d))} 1/□이 $a개예요. □는?', d, '분모가 ${yeyo('$d')}.');
    }
    final n = a * 10 + rnd(r, 1, 9);
    return numQ('0.1이 □개이면 ${yeyo(dec(n, 1))}.', n, '0.1이 ${yeyo('$n개')}.');
  },
  reverse: (r, i) {
    final d = rnd(r, 3, 12), a = rnd(r, 1, d - 1);
    return i.isEven
        ? numQ('케이크를 똑같이 나눈 것 중 $a조각을 먹었더니 전체의 ${fr(a, d)}만큼 먹은 셈이에요. 케이크를 몇 조각으로 나누었을까요?', d,
            '분모가 나눈 수, ${yeyo('$d조각')}.')
        : strQ('색 테이프의 ${eulReul(fr(a, d))} 썼어요. 남은 부분은 전체의 얼마일까요?', fr(d - a, d),
            '${fr(d, d)}에서 ${eulReul(fr(a, d))} 빼면 ${yeyo(fr(d - a, d))}.');
  },
  mix: (r, i) {
    final b = rnd(r, 1, 9);
    var c = rnd(r, 1, 9);
    if (c == b) c = b == 9 ? 8 : b + 1;
    return choiceQ(r, '더 큰 수는?', c > b ? dec(c, 1) : fr(b, 10), [c > b ? fr(b, 10) : dec(c, 1)],
        '${fr(b, 10)} = ${dec(b, 1)}로 바꾸어 비교해요.', count: 2);
  },
  twoStep: (r, i) {
    final a = rnd(r, 1, 9), b = rnd(r, 1, 9), c = rnd(r, 1, 5);
    if (i.isEven) {
      return strQ('끈이 $c cm $a mm 있어요. 친구에게 $b mm를 더 받았어요. 끈은 몇 cm일까요?', dec(c * 10 + a + b, 1),
          '${c * 10 + a} mm + $b mm = ${c * 10 + a + b} mm = ${dec(c * 10 + a + b, 1)} cm');
    }
    final d = rnd(r, 5, 12), x = rnd(r, 1, d ~/ 2), y = rnd(r, 1, d - x - 1);
    return strQ('피자 한 판을 $d조각으로 똑같이 나누어 형이 $x조각, 동생이 $y조각 먹었어요. 남은 피자는 전체의 얼마일까요?', fr(d - x - y, d),
        '먹은 것은 ${fr(x + y, d)}, 남은 것은 ${yeyo(fr(d - x - y, d))}.');
  },
  speed: (r, i) {
    final a = rnd(r, 1, 9), b = rnd(r, 0, 9);
    return strQ('$b cm $a mm = □ cm', dec(b * 10 + a, 1), '${dec(b * 10 + a, 1)} cm');
  },
  speedSeconds: 5,
);

final ElemUnit unitG3FracDec = ElemUnit(
  id: 'g3-fracdec',
  grade: 3,
  term: 1,
  title: '분수와 소수',
  achievementCodes: const ['4수01-09', '4수01-10', '4수01-11', '4수01-12', '4수01-14'],
  trees: [_g3FracIntro, _g3UnitFrac, _g3Decimal],
  applied: _g3FracDecApplied,
);
