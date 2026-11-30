/// 초2 수 단원: 세 자리 수(1학기) · 네 자리 수(2학기) (+ 단원별 2순환).
///
/// 단원·성취기준 근거: 경기도교육청 2024 1학기 평가계획 예시 「1. 세 자리 수」[2수01-02][2수01-03],
/// 2학기 수업·평가계획 예시 「1. 네 자리 수」[2수01-02][2수01-03]. 성취기준 문장은 별책 8.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade1_addsub.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = ElemStageKind.compute;

const List<String> _digitKo = ['', '일', '이', '삼', '사', '오', '육', '칠', '팔', '구'];

/// 수를 한자어로 읽기(0~9999). 1은 자리 이름 앞에서 생략한다(천, 백, 십).
String readKo(int n) {
  if (n == 0) return '영';
  final out = StringBuffer();
  const units = [(1000, '천'), (100, '백'), (10, '십')];
  var rest = n;
  for (final (v, name) in units) {
    final d = rest ~/ v;
    rest %= v;
    if (d == 0) continue;
    if (d > 1) out.write(_digitKo[d]);
    out.write(name);
  }
  if (rest > 0) out.write(_digitKo[rest]);
  return out.toString();
}

/// 자릿값 그림.
ElemPlaceValueFigure pv(int n) => ElemPlaceValueFigure(
      thousands: n ~/ 1000,
      hundreds: n ~/ 100 % 10,
      tens: n ~/ 10 % 10,
      ones: n % 10,
    );

const List<String> _placeName = ['일', '십', '백', '천'];

/// [digits] 자리 수 하나(맨 앞 자리는 0이 아님). [zeroChance] 로 가운데 0을 섞는다.
int randomNumber(Random r, int digits, {bool allowZero = true}) {
  var n = rnd(r, 1, 9);
  for (var k = 1; k < digits; k++) {
    final d = allowZero && r.nextInt(5) == 0 ? 0 : rnd(r, 1, 9);
    n = n * 10 + d;
  }
  return n;
}

/// 자릿값 문항(만들기·숫자·값·가르기·읽기).
ElemProblem placeValueQ(Random r, int i, int digits) {
  final n = randomNumber(r, digits);
  final ds = [for (var k = 0; k < digits; k++) n ~/ pow(10, k).toInt() % 10];
  switch (i % 5) {
    case 0:
      final parts = [
        for (var k = digits - 1; k >= 0; k--)
          if (ds[k] > 0) '${pow(10, k).toInt()}이 ${ds[k]}개',
      ];
      return numQ('${parts.join(', ')}이면 얼마일까요?', n, '모두 합하면 ${yeyo('$n')}.', figure: pv(n));
    case 1:
      var k = rnd(r, 0, digits - 1);
      if (ds[k] == 0) k = digits - 1;
      return numQ('$n에서 ${_placeName[k]}의 자리 숫자는?', ds[k], '$n의 ${_placeName[k]}의 자리 숫자는 ${yeyo('${ds[k]}')}.');
    case 2:
      var k = rnd(r, 1, digits - 1);
      if (ds[k] == 0) k = digits - 1;
      final v = ds[k] * pow(10, k).toInt();
      return numQ('$n에서 ${_placeName[k]}의 자리 숫자 ${eunNeun(ds[k])} 얼마를 나타낼까요?', v,
          '${_placeName[k]}의 자리 숫자 ${eunNeun(ds[k])} ${eulReul(v)} 나타내요.');
    case 3:
      final terms = [
        for (var k = digits - 1; k >= 0; k--)
          if (ds[k] > 0) ds[k] * pow(10, k).toInt(),
      ];
      final hide = r.nextInt(terms.length);
      final shown = [for (var j = 0; j < terms.length; j++) j == hide ? '□' : '${terms[j]}'];
      return numQ('$n = ${shown.join(' + ')}', terms[hide], '$n = ${terms.join(' + ')}');
    default:
      final k = rnd(r, 0, digits - 2);
      final bump = pow(10, k).toInt();
      final wrong = <String>{readKo(ds[k] < 9 ? n + bump : n - bump), readKo(n ~/ 10 == 0 ? n + 1 : (n % 10) * pow(10, digits - 1).toInt() + n ~/ 10)};
      return choiceQ(r, '${eulReul(n)} 바르게 읽은 것은?', readKo(n), wrong.where((w) => w != readKo(n)),
          '${eunNeun(n)} ${readKo(n)}${hasBatchim(readKo(n)) ? '이라고' : '라고'} 읽어요.');
  }
}

/// 뛰어 세기 다음 수 / 사이 수.
ElemProblem skipQ(Random r, int digits) {
  final steps = [for (var k = 0; k < digits; k++) pow(10, k).toInt()];
  final step = pick(r, steps);
  final lo = pow(10, digits - 1).toInt();
  final hi = pow(10, digits).toInt() - 1 - step * 4;
  final s = rnd(r, lo, hi);
  final seq = [for (var j = 0; j < 4; j++) s + step * j];
  final k = rnd(r, 1, 3);
  return numQ(
    '$step씩 뛰어 세었어요.\n${[for (var j = 0; j < 4; j++) j == k ? '□' : '${seq[j]}'].join(', ')}',
    seq[k],
    '$step씩 커지니까 □는 ${yeyo('${seq[k]}')}.',
    figure: ElemPatternFigure([for (final v in seq) '$v'], blank: k),
  );
}

/// 두 수 크기 비교(자리 숫자를 바꾼 수와 비교).
ElemProblem compareQ(Random r, int digits) {
  final a = randomNumber(r, digits, allowZero: false);
  // 앞자리는 같게, 아래 두 자리를 바꾸거나 한 자리만 바꾼다.
  var b = a;
  while (b == a) {
    final k = rnd(r, 0, digits - 2);
    final p = pow(10, k).toInt();
    final d = a ~/ p % 10;
    final nd = rnd(r, 1, 9);
    b = a - d * p + nd * p;
  }
  final big = r.nextBool();
  final ans = big ? max(a, b) : min(a, b);
  final other = big ? min(a, b) : max(a, b);
  return choiceQ(
    r,
    '${waGwa(a)} $b 가운데 더 ${big ? '큰' : '작은'} 수는?',
    '$ans',
    ['$other'],
    '높은 자리부터 차례로 비교하면 ${eunNeun(ans)} 더 ${big ? '커요' : '작아요'}.',
    count: 2,
  );
}

/// 세 수 가운데 가장 큰/작은 수.
ElemProblem compareThreeQ(Random r, int digits) {
  final set = <int>{};
  final head = rnd(r, 1, 9);
  while (set.length < 3) {
    var n = head;
    for (var k = 1; k < digits; k++) {
      n = n * 10 + rnd(r, 0, 9);
    }
    set.add(n);
  }
  final l = set.toList();
  final big = r.nextBool();
  final ans = big ? l.reduce(max) : l.reduce(min);
  return choiceQ(r, '${l.join(', ')} 가운데 가장 ${big ? '큰' : '작은'} 수는?', '$ans',
      [for (final v in l) if (v != ans) '$v'], '맨 앞자리가 같으면 그다음 자리를 비교해요. 답은 ${yeyo('$ans')}.');
}

/// 수 카드로 가장 큰/작은 수 만들기.
ElemProblem cardsQ(Random r, int digits) {
  final cards = <int>{};
  while (cards.length < digits) {
    cards.add(rnd(r, 1, 9));
  }
  final l = cards.toList()..sort();
  final big = r.nextBool();
  final ordered = big ? l.reversed.toList() : l;
  final ans = int.parse(ordered.join());
  final shown = [...l]..shuffle(r);
  return numQ('수 카드 ${iGa(shown.join(', '))} 있어요. 한 번씩 써서 만들 수 있는 가장 ${big ? '큰' : '작은'} ${digits == 3 ? '세' : '네'} 자리 수는?',
      ans, '${big ? '큰' : '작은'} 숫자부터 높은 자리에 놓으면 ${yeyo('$ans')}.',
      figure: ElemPatternFigure([for (final d in shown) '$d']));
}

// ─────────────────────────────────────────────────────────────
// 세 자리 수 (1학기)
// ─────────────────────────────────────────────────────────────

final ElemTree _num3Hundred = ElemTree(
  id: '초2-세자리-01',
  title: '백과 몇백',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-02'],
  summary: '10이 10개인 100, 100이 몇 개인 몇백을 알아요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '색종이 100장, 줄넘기 300번처럼 큰 수를 세어 봐요.')],
      figure: ElemPlaceValueFigure(hundreds: 3),
    ),
    ElemScreen(
      title: '100',
      lines: [
        ElemLine(ElemLineKind.student, '99보다 1 큰 수는요?'),
        ElemLine(ElemLineKind.teacher, '100이에요. 백이라고 읽어요.'),
      ],
      figure: ElemPlaceValueFigure(tens: 9, ones: 10),
    ),
    ElemScreen(
      title: '10이 10개',
      lines: [
        ElemLine(ElemLineKind.student, '10이 10개이면요?'),
        ElemLine(ElemLineKind.teacher, '100이에요. 십 모형 10개는 백 모형 1개와 같아요.'),
        ElemLine(ElemLineKind.why, '10씩 10번 세면 100이 되기 때문이에요.'),
      ],
      figure: ElemRowFigure([ElemPlaceValueFigure(tens: 10), ElemPlaceValueFigure(hundreds: 1)], joiner: '='),
    ),
    ElemScreen(
      title: '몇백',
      lines: [
        ElemLine(ElemLineKind.student, '100이 3개이면요?'),
        ElemLine(ElemLineKind.teacher, '300이에요. 삼백이라고 읽어요.'),
      ],
      figure: ElemPlaceValueFigure(hundreds: 3),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '100이 몇 개인지 세면 몇백이에요.'),
        ElemLine(ElemLineKind.remember, '100 = 10이 10개 = 99보다 1 큰 수'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '100이 6개이면?')],
      figure: ElemPlaceValueFigure(hundreds: 6),
      check: ElemCheck(choices: ['60', '600', '106'], answerIndex: 1, reveal: '100이 6개이면 600, 육백이에요.'),
    ),
  ],
  stages: [
    stage('초2-세자리-01', 'compute', _c, '백과 몇백', 6, 'E2-N3-01-C', (r, i) {
      final n = rnd(r, 2, 9);
      return switch (i % 5) {
        0 => numQ('100이 $n개이면?', n * 100, '100이 $n개이면 ${yeyo('${n * 100}')}.', figure: ElemPlaceValueFigure(hundreds: n)),
        1 => numQ('${n * 100}은 100이 몇 개?', n, '${n * 100}은 100이 ${yeyo('$n개')}.'),
        2 => numQ('10이 몇 개이면 100일까요?', 10, '10이 10개이면 100이에요.'),
        3 => numQ('${n * 100 - 1}보다 1 큰 수는?', n * 100, '${n * 100 - 1} 다음 수는 ${yeyo('${n * 100}')}.'),
        _ => numQ('${n * 100 - 10}보다 10 큰 수는?', n * 100, '10이 늘어 ${yeyo('${n * 100}')}.'),
      };
    }),
  ],
);

final ElemTree _num3Place = ElemTree(
  id: '초2-세자리-02',
  title: '세 자리 수와 자릿값',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-02'],
  summary: '백, 십, 일의 자리 숫자가 나타내는 값을 알아요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '버스 번호 352번, 이 수를 자리로 나누어 봐요.')],
      figure: ElemPlaceValueFigure(hundreds: 3, tens: 5, ones: 2),
    ),
    ElemScreen(
      title: '세 자리 수',
      lines: [
        ElemLine(ElemLineKind.student, '100이 3개, 10이 5개, 1이 2개이면요?'),
        ElemLine(ElemLineKind.teacher, '352예요. 삼백오십이예요.'),
      ],
      figure: ElemPlaceValueFigure(hundreds: 3, tens: 5, ones: 2),
    ),
    ElemScreen(
      title: '자리의 값',
      lines: [
        ElemLine(ElemLineKind.student, '352에서 5는 얼마를 나타내요?'),
        ElemLine(ElemLineKind.teacher, '십의 자리 숫자라서 50을 나타내요.'),
        ElemLine(ElemLineKind.why, '같은 숫자라도 자리에 따라 나타내는 값이 달라요.'),
      ],
      figure: ElemTableFigure(['백의 자리', '십의 자리', '일의 자리'], [
        ['3', '5', '2'],
        ['300', '50', '2'],
      ]),
    ),
    ElemScreen(
      title: '0이 있는 수',
      lines: [
        ElemLine(ElemLineKind.student, '10이 하나도 없으면요?'),
        ElemLine(ElemLineKind.teacher, '십의 자리에 0을 써요. 100이 4개, 1이 6개이면 406이에요.'),
      ],
      figure: ElemPlaceValueFigure(hundreds: 4, ones: 6),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '352 = 300 + 50 + 2'),
        ElemLine(ElemLineKind.remember, '빈 자리에는 0을 써요. 406은 사백육이에요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '백의 자리 7, 십의 자리 0, 일의 자리 3인 수는?')],
      check: ElemCheck(choices: ['73', '703', '730'], answerIndex: 1, reveal: '빈 십의 자리에 0을 써서 703이에요.'),
    ),
  ],
  stages: [
    stage('초2-세자리-02', 'compute', _c, '세 자리 수 자릿값', 7, 'E2-N3-02-C', (r, i) => placeValueQ(r, i, 3)),
  ],
);

final ElemTree _num3Order = ElemTree(
  id: '초2-세자리-03',
  title: '뛰어 세기와 크기 비교',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-03'],
  summary: '100씩, 10씩, 1씩 뛰어 세고 세 자리 수의 크기를 비교해요.',
  legacyLevelIds: const ['E-INEQ-03'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '아파트 호수, 번호표처럼 수에는 차례가 있어요.')],
      figure: ElemNumberLineFigure(min: 300, max: 400, start: 300, jumps: [10, 10, 10]),
    ),
    ElemScreen(
      title: '100씩 뛰어 세기',
      lines: [
        ElemLine(ElemLineKind.student, '100씩 뛰어 세면 어떻게 돼요?'),
        ElemLine(ElemLineKind.teacher, '백의 자리 숫자가 1씩 커져요. 200, 300, 400이에요.'),
      ],
      figure: ElemPatternFigure(['200', '300', '400', '500']),
    ),
    ElemScreen(
      title: '크기 비교',
      lines: [
        ElemLine(ElemLineKind.student, '425와 452 중 어느 것이 커요?'),
        ElemLine(ElemLineKind.teacher, '백의 자리가 같으니 십의 자리를 봐요. 452가 더 커요.'),
      ],
      figure: ElemRowFigure([
        ElemPlaceValueFigure(hundreds: 4, tens: 2, ones: 5),
        ElemPlaceValueFigure(hundreds: 4, tens: 5, ones: 2),
      ]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '백의 자리 → 십의 자리 → 일의 자리 순서로 비교해요.'),
        ElemLine(ElemLineKind.remember, '425 < 452 (452가 더 커요)'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '637과 673 가운데 더 작은 수는?')],
      check: ElemCheck(choices: ['637', '673'], answerIndex: 0, reveal: '십의 자리 3이 7보다 작아서 637이 더 작아요.'),
    ),
  ],
  stages: [
    stage('초2-세자리-03', 'compute', _c, '뛰어 세기 · 크기 비교', 7, 'E2-N3-03-C', (r, i) {
      return switch (i % 3) {
        0 => skipQ(r, 3),
        1 => compareQ(r, 3),
        _ => compareThreeQ(r, 3),
      };
    }),
  ],
);

final ElemTree _num3Applied = ElemTree(
  id: '초2-세자리-응용',
  title: '세 자리 수 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수01-02', '2수01-03'],
  summary: '자릿값 □, 거꾸로 찾기, 수 카드, 묶음 문제를 풀어요.',
  legacyLevelIds: const ['E-INEQ-03'],
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '352 = 300 + 50 + 2'),
        ElemLine(ElemLineKind.core, '비교는 높은 자리부터!'),
      ],
      figure: ElemPlaceValueFigure(hundreds: 3, tens: 5, ones: 2),
    ),
  ],
  stages: appliedStages(
    treeId: '초2-세자리-응용',
    typePrefix: 'E2-N3X',
    titles: const ['자릿값의 □', '거꾸로 생각하기', '수 카드로 수 만들기', '두 단계 묶음 문제', '시간 단축 도전'],
    blank: (r, i) => placeValueQ(r, 3, 3),
    reverse: (r, i) {
      final lo = rnd(r, 200, 899);
      final step = pick(r, const [10, 100]);
      return i.isEven
          ? numQ('어떤 수보다 $step 큰 수가 ${iGa(lo + step)} 돼요. 어떤 수는?', lo, '${lo + step}에서 ${eulReul(step)} 거꾸로 빼면 ${yeyo('$lo')}.')
          : numQ('어떤 수보다 $step 작은 수가 ${iGa(lo)} 돼요. 어떤 수는?', lo + step, '$lo에 ${eulReul(step)} 다시 더하면 ${yeyo('${lo + step}')}.');
    },
    mixThree: (r, i) => cardsQ(r, 3),
    twoStep: (r, i) {
      final a = rnd(r, 2, 8);
      final b = rnd(r, 3, 9);
      final c = rnd(r, 1, b - 1);
      final ans = a * 100 + (b - c) * 10;
      return numQ('색종이가 100장씩 $a묶음, 10장씩 $b묶음 있어요. 10장씩 $c묶음을 썼어요. 남은 색종이는 몇 장일까요?',
          ans, '${a * 100 + b * 10}장에서 ${c * 10}장을 쓰면 ${yeyo('$ans장')}.',
          figure: ElemPlaceValueFigure(hundreds: a, tens: b));
    },
    speed: (r, i) => i.isEven ? compareQ(r, 3) : skipQ(r, 3),
    speedSeconds: 5,
  ),
);

final ElemUnit unitNumbers1000 = ElemUnit(
  id: 'g2-num3',
  grade: 2,
  term: 1,
  title: '세 자리 수',
  achievementCodes: const ['2수01-02', '2수01-03'],
  trees: [_num3Hundred, _num3Place, _num3Order],
  applied: _num3Applied,
);

// ─────────────────────────────────────────────────────────────
// 네 자리 수 (2학기)
// ─────────────────────────────────────────────────────────────

final ElemTree _num4Thousand = ElemTree(
  id: '초2-네자리-01',
  title: '천과 몇천',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-02'],
  summary: '100이 10개인 1000, 1000이 몇 개인 몇천을 알아요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '천 원짜리 지폐처럼 1000은 생활에서 자주 만나요.')],
      figure: ElemPlaceValueFigure(thousands: 1),
    ),
    ElemScreen(
      title: '1000',
      lines: [
        ElemLine(ElemLineKind.student, '100이 10개이면요?'),
        ElemLine(ElemLineKind.teacher, '1000이에요. 천이라고 읽어요.'),
        ElemLine(ElemLineKind.why, '백 모형 10개를 쌓으면 천 모형 1개가 되기 때문이에요.'),
      ],
      figure: ElemRowFigure([ElemPlaceValueFigure(hundreds: 10), ElemPlaceValueFigure(thousands: 1)], joiner: '→'),
    ),
    ElemScreen(
      title: '999 다음',
      lines: [
        ElemLine(ElemLineKind.student, '999보다 1 큰 수는요?'),
        ElemLine(ElemLineKind.teacher, '1000이에요. 900보다 100 큰 수도 1000이에요.'),
      ],
      figure: ElemNumberLineFigure(min: 900, max: 1000, start: 900, jumps: [100]),
    ),
    ElemScreen(
      title: '몇천',
      lines: [
        ElemLine(ElemLineKind.student, '1000이 4개이면요?'),
        ElemLine(ElemLineKind.teacher, '4000이에요. 사천이라고 읽어요.'),
      ],
      figure: ElemPlaceValueFigure(thousands: 4),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '1000이 몇 개인지 세면 몇천이에요.'),
        ElemLine(ElemLineKind.remember, '1000 = 100이 10개 = 999보다 1 큰 수'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '1000이 7개이면?')],
      figure: ElemPlaceValueFigure(thousands: 7),
      check: ElemCheck(choices: ['700', '7000', '1007'], answerIndex: 1, reveal: '1000이 7개이면 7000, 칠천이에요.'),
    ),
  ],
  stages: [
    stage('초2-네자리-01', 'compute', _c, '천과 몇천', 6, 'E2-N4-01-C', (r, i) {
      final n = rnd(r, 2, 9);
      return switch (i % 5) {
        0 => numQ('1000이 $n개이면?', n * 1000, '1000이 $n개이면 ${yeyo('${n * 1000}')}.', figure: ElemPlaceValueFigure(thousands: n)),
        1 => numQ('${n * 1000}은 1000이 몇 개?', n, '${n * 1000}은 1000이 ${yeyo('$n개')}.'),
        2 => numQ('100이 몇 개이면 1000일까요?', 10, '100이 10개이면 1000이에요.'),
        3 => numQ('${n * 100}보다 ${(10 - n) * 100} 큰 수는?', 1000, '${plus(n * 100, (10 - n) * 100)} = 1000'),
        _ => numQ('${n * 1000 - 1}보다 1 큰 수는?', n * 1000, '${n * 1000 - 1} 다음 수는 ${yeyo('${n * 1000}')}.'),
      };
    }),
  ],
);

final ElemTree _num4Place = ElemTree(
  id: '초2-네자리-02',
  title: '네 자리 수와 자릿값',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-02'],
  summary: '천, 백, 십, 일의 자리 숫자가 나타내는 값을 알아요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '수 카드 네 장으로 네 자리 수를 만들어 읽어 봐요.')],
      figure: ElemPatternFigure(['2', '5', '3', '8']),
    ),
    ElemScreen(
      title: '네 자리 수',
      lines: [
        ElemLine(ElemLineKind.student, '1000이 2개, 100이 5개, 10이 3개, 1이 8개이면요?'),
        ElemLine(ElemLineKind.teacher, '2538이에요. 이천오백삼십팔이라고 읽어요.'),
      ],
      figure: ElemPlaceValueFigure(thousands: 2, hundreds: 5, tens: 3, ones: 8),
    ),
    ElemScreen(
      title: '자리의 값',
      lines: [
        ElemLine(ElemLineKind.student, '2538에서 5는 얼마예요?'),
        ElemLine(ElemLineKind.teacher, '백의 자리 숫자라서 500을 나타내요.'),
      ],
      figure: ElemTableFigure(['천', '백', '십', '일'], [
        ['2', '5', '3', '8'],
        ['2000', '500', '30', '8'],
      ]),
    ),
    ElemScreen(
      title: '0이 있는 수',
      lines: [
        ElemLine(ElemLineKind.student, '3070은 어떻게 읽어요?'),
        ElemLine(ElemLineKind.teacher, '0인 자리는 읽지 않아요. 삼천칠십이에요.'),
      ],
      figure: ElemPlaceValueFigure(thousands: 3, tens: 7),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '2538 = 2000 + 500 + 30 + 8'),
        ElemLine(ElemLineKind.remember, '자리 숫자가 0이면 그 자리는 읽지 않아요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '4605에서 6은 얼마를 나타낼까요?')],
      check: ElemCheck(choices: ['6', '60', '600'], answerIndex: 2, reveal: '6은 백의 자리 숫자라서 600이에요.'),
    ),
  ],
  stages: [
    stage('초2-네자리-02', 'compute', _c, '네 자리 수 자릿값', 8, 'E2-N4-02-C', (r, i) => placeValueQ(r, i, 4)),
  ],
);

final ElemTree _num4Order = ElemTree(
  id: '초2-네자리-03',
  title: '뛰어 세기와 크기 비교',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-03'],
  summary: '1000씩, 100씩, 10씩, 1씩 뛰어 세고 네 자리 수를 비교해요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '저금통에 1000원씩 모으면 얼마가 될까요?')],
      figure: ElemPatternFigure(['1000', '2000', '3000', '4000']),
    ),
    ElemScreen(
      title: '뛰어 세기',
      lines: [
        ElemLine(ElemLineKind.student, '100씩 뛰어 세면 어느 자리가 변해요?'),
        ElemLine(ElemLineKind.teacher, '백의 자리 숫자가 1씩 커져요. 3200, 3300, 3400이에요.'),
      ],
      figure: ElemPatternFigure(['3200', '3300', '3400', '3500']),
    ),
    ElemScreen(
      title: '크기 비교',
      lines: [
        ElemLine(ElemLineKind.student, '5280과 5208 중 어느 것이 커요?'),
        ElemLine(ElemLineKind.teacher, '천, 백의 자리가 같아요. 십의 자리 8이 0보다 커서 5280이 커요.'),
      ],
      figure: ElemTableFigure(['', '천', '백', '십', '일'], [
        ['5280', '5', '2', '8', '0'],
        ['5208', '5', '2', '0', '8'],
      ]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '천의 자리부터 차례로 비교해요.'),
        ElemLine(ElemLineKind.remember, '5280 > 5208'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '3999 다음에 1씩 뛰어 세면?')],
      check: ElemCheck(choices: ['3000', '4000', '3910'], answerIndex: 1, reveal: '3999보다 1 큰 수는 4000이에요.'),
    ),
  ],
  stages: [
    stage('초2-네자리-03', 'compute', _c, '뛰어 세기 · 크기 비교', 8, 'E2-N4-03-C', (r, i) {
      return switch (i % 3) {
        0 => skipQ(r, 4),
        1 => compareQ(r, 4),
        _ => compareThreeQ(r, 4),
      };
    }),
  ],
);

final ElemTree _num4Applied = ElemTree(
  id: '초2-네자리-응용',
  title: '네 자리 수 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수01-02', '2수01-03'],
  summary: '자릿값 □, 거꾸로 찾기, 수 카드, 돈 세기 문제를 풀어요.',
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '2538 = 2000 + 500 + 30 + 8'),
        ElemLine(ElemLineKind.core, '1000씩 뛰면 천의 자리 숫자가 1씩 커져요.'),
      ],
      figure: ElemPlaceValueFigure(thousands: 2, hundreds: 5, tens: 3, ones: 8),
    ),
  ],
  stages: appliedStages(
    treeId: '초2-네자리-응용',
    typePrefix: 'E2-N4X',
    titles: const ['자릿값의 □', '거꾸로 생각하기', '수 카드로 수 만들기', '두 단계 돈 문제', '시간 단축 도전'],
    blank: (r, i) => placeValueQ(r, 3, 4),
    reverse: (r, i) {
      final step = pick(r, const [100, 1000]);
      final n = rnd(r, 1100, 8800) ~/ 10 * 10;
      return i.isEven
          ? numQ('어떤 수보다 $step 큰 수가 ${iGa(n + step)} 돼요. 어떤 수는?', n, '${n + step}에서 ${eulReul(step)} 빼면 ${yeyo('$n')}.')
          : numQ('어떤 수에서 $step씩 2번 뛰어 세었더니 ${iGa(n + 2 * step)} 되었어요. 어떤 수는?', n,
              '${n + 2 * step}에서 $step씩 2번 거꾸로 세면 ${yeyo('$n')}.');
    },
    mixThree: (r, i) => cardsQ(r, 4),
    twoStep: (r, i) {
      final a = rnd(r, 1, 5);
      final b = rnd(r, 1, 9);
      final c = rnd(r, 1, 9);
      final ans = a * 1000 + b * 100 + c * 10;
      return i.isEven
          ? numQ('1000원짜리 지폐 $a장, 100원짜리 동전 $b개, 10원짜리 동전 $c개가 있어요. 모두 얼마일까요?', ans,
              '${a * 1000} + ${b * 100} + ${c * 10} = ${yeyo('$ans원')}.',
              figure: ElemPlaceValueFigure(thousands: a, hundreds: b, tens: c))
          : numQ('저금통에 $ans원이 있어요. 매일 1000원씩 2일 동안 더 넣으면 모두 얼마일까요?', ans + 2000,
              '$ans에서 1000씩 2번 뛰어 세면 ${yeyo('${ans + 2000}원')}.');
    },
    speed: (r, i) => i.isEven ? compareQ(r, 4) : skipQ(r, 4),
    speedSeconds: 5,
  ),
);

final ElemUnit unitNumbers10000 = ElemUnit(
  id: 'g2-num4',
  grade: 2,
  term: 2,
  title: '네 자리 수',
  achievementCodes: const ['2수01-02', '2수01-03'],
  trees: [_num4Thousand, _num4Place, _num4Order],
  applied: _num4Applied,
);
