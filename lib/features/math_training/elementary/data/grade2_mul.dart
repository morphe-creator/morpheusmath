/// 초2 곱셈 단원: 「곱셈」(1학기) · 「곱셈구구」(2학기) (+ 단원별 2순환).
///
/// 근거: 경기도교육청 2024 1학기 평가계획 예시 「6. 곱셈」[2수01-10],
/// 2학기 수업·평가계획 예시 「2. 곱셈구구」[2수01-11]. 별책 8 고려 사항: 곱셈의 의미는 배의 개념과
/// 동수누가로, 1의 곱과 0의 곱은 실생활과 관련지어, 곱셈표로 교환법칙을 직관적으로 다룬다.
/// 곱셈구구 안의 단 묶음(2·5단 → 3·6단 → 4·8단 → 7·9단 → 1단·0의 곱)은 근거 자료에 순서가 없어
/// 기존 연산 레벨(mul_02~mul_09)과 맞춘 앱 설계다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade1_addsub.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = ElemStageKind.compute;

const List<ElemThing> _mulThings = [
  ElemThing.cookie,
  ElemThing.apple,
  ElemThing.candy,
  ElemThing.flower,
  ElemThing.ball,
  ElemThing.coin,
];

ElemGroupsFigure groupsOf(ElemThing t, int each, int groups) =>
    ElemGroupsFigure([for (var i = 0; i < groups; i++) ElemGroup(t, each)]);

String _repeatAdd(int a, int b) => List.filled(b, '$a').join(' + ');

// ─────────────────────────────────────────────────────────────
// 곱셈 (1학기)
// ─────────────────────────────────────────────────────────────

final ElemTree _mulCount = ElemTree(
  id: '초2-곱셈-01',
  title: '묶어 세기와 뛰어 세기',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-10'],
  summary: '2씩, 3씩, 5씩 묶어 세고 뛰어 세어 모두 몇인지 알아요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '접시마다 과자가 똑같이 있어요. 하나씩 세지 않고 빨리 셀 수 있을까요?')],
      figure: ElemGroupsFigure([
        ElemGroup(ElemThing.cookie, 3),
        ElemGroup(ElemThing.cookie, 3),
        ElemGroup(ElemThing.cookie, 3),
        ElemGroup(ElemThing.cookie, 3),
      ]),
    ),
    ElemScreen(
      title: '묶어 세기',
      lines: [
        ElemLine(ElemLineKind.student, '3개씩 4묶음이에요.'),
        ElemLine(ElemLineKind.teacher, '3, 6, 9, 12. 모두 12개예요.'),
        ElemLine(ElemLineKind.why, '묶음마다 개수가 같으면 묶음 단위로 세는 게 빨라요.'),
      ],
      figure: ElemNumberLineFigure(min: 0, max: 12, start: 0, jumps: [3, 3, 3, 3]),
    ),
    ElemScreen(
      title: '뛰어 세기',
      lines: [
        ElemLine(ElemLineKind.student, '5씩 뛰어 세면요?'),
        ElemLine(ElemLineKind.teacher, '5, 10, 15, 20처럼 5씩 커져요.'),
      ],
      figure: ElemNumberLineFigure(min: 0, max: 20, start: 0, jumps: [5, 5, 5, 5]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '■씩 ▲묶음 → ■씩 ▲번 뛰어 세요.'),
        ElemLine(ElemLineKind.remember, '묶음마다 들어 있는 수가 같을 때 묶어 세어요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '2씩 5묶음은 모두 몇 개?')],
      figure: ElemGroupsFigure([
        ElemGroup(ElemThing.apple, 2),
        ElemGroup(ElemThing.apple, 2),
        ElemGroup(ElemThing.apple, 2),
        ElemGroup(ElemThing.apple, 2),
        ElemGroup(ElemThing.apple, 2),
      ]),
      check: ElemCheck(choices: ['7', '10', '12'], answerIndex: 1, reveal: '2, 4, 6, 8, 10. 10개예요.'),
    ),
  ],
  stages: [
    stage('초2-곱셈-01', 'compute', _c, '묶어 세기 · 뛰어 세기', 7, 'E2-MUL-01-C', (r, i) {
      final a = pick(r, const [2, 3, 4, 5]);
      final b = rnd(r, 2, 5);
      final t = pick(r, _mulThings);
      return switch (i % 3) {
        0 => numQ('${t.nameKo} $a${t.counter}씩 $b묶음은 모두 몇 ${t.counter}?', a * b,
            '$a씩 $b번 뛰어 세면 ${yeyo('${a * b}')}.', figure: groupsOf(t, a, b)),
        1 => numQ('$a씩 뛰어 세었어요.\n${[for (var k = 1; k <= 4; k++) k == 4 ? '□' : '${a * k}'].join(', ')}', a * 4,
            '$a씩 커지니까 ${yeyo('${a * 4}')}.'),
        _ => numQ('${eulReul('${a * b}${t.counter}')} $a${t.counter}씩 묶으면 몇 묶음?', b, '$a씩 $b번 세면 ${raseo(a * b)} ${yeyo('$b묶음')}.',
            figure: groupsOf(t, a, b)),
      };
    }),
  ],
);

final ElemTree _mulTimes = ElemTree(
  id: '초2-곱셈-02',
  title: '몇의 몇 배',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-10'],
  summary: '■의 ▲배는 ■를 ▲번 더한 것과 같아요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '내 연필은 2자루, 형 연필은 내 것의 3배래요.')],
      figure: ElemArrayFigure(3, 2),
    ),
    ElemScreen(
      title: '배',
      lines: [
        ElemLine(ElemLineKind.student, '2의 3배가 뭐예요?'),
        ElemLine(ElemLineKind.teacher, '2씩 3묶음이에요. 2 + 2 + 2 = 6, 형 연필은 6자루예요.'),
      ],
      figure: ElemArrayFigure(3, 2),
    ),
    ElemScreen(
      title: '몇 배인지 찾기',
      lines: [
        ElemLine(ElemLineKind.student, '12는 4의 몇 배예요?'),
        ElemLine(ElemLineKind.teacher, '4씩 묶으면 3묶음이니까 3배예요.'),
        ElemLine(ElemLineKind.why, '4를 몇 번 더해야 12가 되는지 세면 돼요.'),
      ],
      figure: ElemArrayFigure(3, 4),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '■의 ▲배 = ■씩 ▲묶음'),
        ElemLine(ElemLineKind.remember, '5의 4배 = 5 + 5 + 5 + 5 = 20'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '3의 5배는?')],
      check: ElemCheck(choices: ['8', '15', '35'], answerIndex: 1, reveal: '3 + 3 + 3 + 3 + 3 = 15예요.'),
    ),
  ],
  stages: [
    stage('초2-곱셈-02', 'compute', _c, '몇의 몇 배', 7, 'E2-MUL-02-C', (r, i) {
      final a = rnd(r, 2, 6);
      final b = rnd(r, 2, 5);
      return i.isEven
          ? numQ('$a의 $b배는?', a * b, '${_repeatAdd(a, b)} = ${yeyo('${a * b}')}.', figure: ElemArrayFigure(b, a))
          : numQ('${eunNeun(a * b)} $a의 몇 배?', b, '$a씩 묶으면 $b묶음이라서 ${yeyo('$b배')}.', figure: ElemArrayFigure(b, a));
    }),
  ],
);

final ElemTree _mulSentence = ElemTree(
  id: '초2-곱셈-03',
  title: '곱셈식으로 나타내기',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-10'],
  summary: '같은 수를 여러 번 더하는 것을 곱셈식으로 나타내요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '자동차 한 대에 바퀴가 4개씩, 자동차 3대의 바퀴는 몇 개일까요?')],
      figure: ElemArrayFigure(3, 4),
    ),
    ElemScreen(
      title: '곱셈식',
      lines: [
        ElemLine(ElemLineKind.student, '4 + 4 + 4를 짧게 쓸 수 있어요?'),
        ElemLine(ElemLineKind.teacher, '4 × 3 = 12라고 써요. 4 곱하기 3은 12와 같아요.'),
        ElemLine(ElemLineKind.why, '4를 3번 더한 것이 4의 3배이기 때문이에요.'),
      ],
      figure: ElemArrayFigure(3, 4),
    ),
    ElemScreen(
      title: '읽기',
      lines: [
        ElemLine(ElemLineKind.student, '× 기호는 뭐라고 읽어요?'),
        ElemLine(ElemLineKind.teacher, '곱하기라고 읽어요. 6 × 2 = 12는 6 곱하기 2는 12와 같아요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '■씩 ▲묶음 = ■ × ▲'),
        ElemLine(ElemLineKind.remember, '4 + 4 + 4 = 4 × 3 = 12'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '5 + 5 + 5 + 5를 곱셈식으로 나타내면?')],
      check: ElemCheck(choices: ['5 × 4', '5 + 4', '4 × 4'], answerIndex: 0, reveal: '5를 4번 더했으니 5 × 4예요.'),
    ),
  ],
  examples: const [
    ElemScreen(
      title: '예제 1 · 덧셈식을 곱셈식으로',
      lines: [ElemLine(ElemLineKind.teacher, '3 + 3 + 3 + 3 + 3 = 15를 곱셈식으로?')],
      figure: ElemArrayFigure(5, 3),
      check: ElemCheck(choices: ['3 × 5 = 15', '3 + 5 = 8', '5 × 5 = 25'], answerIndex: 0, reveal: '3을 5번 더했으니 3 × 5 = 15예요.'),
    ),
    ElemScreen(
      title: '예제 2 · 생활 장면',
      lines: [ElemLine(ElemLineKind.teacher, '한 봉지에 사탕이 6개씩 2봉지. 알맞은 식은?')],
      figure: ElemGroupsFigure([ElemGroup(ElemThing.candy, 6), ElemGroup(ElemThing.candy, 6)]),
      check: ElemCheck(choices: ['6 + 2', '6 × 2', '6 − 2'], answerIndex: 1, reveal: '6씩 2묶음이니까 6 × 2 = 12예요.'),
    ),
  ],
  stages: [
    stage('초2-곱셈-03', 'compute', _c, '곱셈식 만들기', 8, 'E2-MUL-03-C', (r, i) {
      final a = rnd(r, 2, 9);
      final b = rnd(r, 2, 5);
      return switch (i % 3) {
        0 => choiceQ(r, '${eulReul(_repeatAdd(a, b))} 곱셈식으로 나타내면?', times(a, b),
            mulExprChoices(r, a, b).where((e) => e != times(a, b)), '${eulReul(a)} $b번 더했으니 ${yeyo(times(a, b))}.'),
        1 => numQ('${_repeatAdd(a, b)} = $a × □', b, '${eulReul(a)} $b번 더했으니 □는 ${yeyo('$b')}.'),
        _ => numQ('${times(a, b)} = □', a * b, '${_repeatAdd(a, b)} = ${yeyo('${a * b}')}.', figure: ElemArrayFigure(b, a)),
      };
    }),
    ...wordStages(
      treeId: '초2-곱셈-03',
      typePrefix: 'E2-MUL-03',
      make: (r, i, k) => mulWordProblem(r, i, k, rnd(r, 2, 5), rnd(r, 2, k == ElemStageKind.wordPicture ? 4 : 5)),
    ),
  ],
);

final ElemTree _mulApplied = ElemTree(
  id: '초2-곱셈-응용',
  title: '곱셈 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수01-10'],
  summary: '몇 배, 묶어 세기, 곱셈식을 엮은 문제를 풀어요.',
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '■씩 ▲묶음 = ■의 ▲배 = ■ × ▲'),
        ElemLine(ElemLineKind.core, '4 + 4 + 4 = 4 × 3 = 12'),
      ],
      figure: ElemArrayFigure(3, 4),
    ),
  ],
  stages: appliedStages(
    treeId: '초2-곱셈-응용',
    typePrefix: 'E2-MULX',
    titles: const ['곱셈식의 □', '거꾸로 생각하기', '두 가지 방법으로 세기', '두 단계 문장제', '시간 단축 도전'],
    blank: (r, i) {
      final a = rnd(r, 2, 5);
      final b = rnd(r, 2, 5);
      return i.isEven
          ? numQ('$a × □ = ${a * b}', b, '${eulReul(a)} $b번 더하면 ${yeyo('${a * b}')}.')
          : numQ('${eunNeun(a * b)} $a의 □배', b, '$a씩 $b묶음이 ${raseo(a * b)} ${yeyo('$b배')}.');
    },
    reverse: (r, i) {
      final a = rnd(r, 2, 6);
      final b = rnd(r, 2, 6);
      final thing = pick(r, const ['사탕', '연필', '스티커']);
      return numQ('${eulReul(thing)} 한 사람에게 $a개씩 나누어 주었더니 ${a * b}개가 모두 없어졌어요. 몇 명에게 주었을까요?', b,
          '$a씩 $b번이면 ${raseo(a * b)} ${yeyo('$b명')}.');
    },
    mixThree: (r, i) {
      final a = rnd(r, 2, 5);
      final rows = rnd(r, 2, 4);
      final extra = rnd(r, 1, a - 1);
      return numQ('달걀이 한 줄에 $a개씩 $rows줄 있고, 낱개로 $extra개가 더 있어요. 달걀은 모두 몇 개일까요?', a * rows + extra,
          '${times(a, rows)} = ${a * rows}, ${plus(a * rows, extra)} = ${a * rows + extra}',
          figure: ElemArrayFigure(rows, a));
    },
    twoStep: (r, i) {
      final a = rnd(r, 2, 6);
      final b = rnd(r, 2, 5);
      final lost = rnd(r, 1, 3);
      return i.isEven
          ? numQ('동생은 구슬 $a개, 나는 동생의 $b배를 가졌어요. 내가 $lost개를 잃어버리면 남은 구슬은 몇 개일까요?', a * b - lost,
              '${times(a, b)} = ${a * b}, ${minus(a * b, lost)} = ${a * b - lost}')
          : numQ('한 모둠에 $a명씩 $b모둠이 있어요. 선생님 1명과 함께 가면 모두 몇 명일까요?', a * b + 1,
              '${times(a, b)} = ${a * b}, ${plus(a * b, 1)} = ${a * b + 1}');
    },
    speed: (r, i) {
      final a = rnd(r, 2, 9);
      final b = rnd(r, 2, 5);
      return i.isEven
          ? numQ('$a의 $b배는?', a * b, '${times(a, b)} = ${a * b}')
          : numQ('$a씩 $b묶음은 모두 몇일까요?', a * b, '$a씩 $b번 더하면 ${times(a, b)} = ${a * b}');
    },
    speedSeconds: 5,
  ),
);

final ElemUnit unitMulMeaning = ElemUnit(
  id: 'g2-mul',
  grade: 2,
  term: 1,
  title: '곱셈',
  achievementCodes: const ['2수01-10'],
  trees: [_mulCount, _mulTimes, _mulSentence],
  applied: _mulApplied,
);

// ─────────────────────────────────────────────────────────────
// 곱셈구구 (2학기)
// ─────────────────────────────────────────────────────────────

/// 한 단의 곱셈구구 문항.
ElemProblem gugu(Random r, int i, List<int> dans) {
  final a = pick(r, dans);
  final b = rnd(r, 1, 9);
  return switch (i % 3) {
    0 => numQ('${times(a, b)} = □', a * b, '$a단: ${times(a, b)} = ${a * b}'),
    1 => numQ('$a × □ = ${a * b}', b, '$a단에서 곱이 ${iGa(a * b)} 되는 수는 ${yeyo('$b')}.'),
    _ => b == 1
        ? numQ('${times(a, 1)} = □', a, '$a에 1을 곱하면 그대로 ${yeyo('$a')}.')
        : numQ('${times(a, b - 1)} = ${yeyo('${a * (b - 1)}')}. ${times(a, b)}는 얼마일까요?', a * b,
            '곱하는 수가 1 커지면 곱은 $a만큼 커져요. ${plus(a * (b - 1), a)} = ${a * b}'),
  };
}

ElemTree _guguTree({
  required String id,
  required String title,
  required List<int> dans,
  required List<String> legacy,
  required ElemThing thing,
  required String scene,
}) {
  final a = dans.first;
  final b = dans.last;
  return ElemTree(
    id: id,
    title: title,
    cycle: ElemCycle.foundation,
    achievementCodes: const ['2수01-11'],
    summary: '${dans.join('단, ')}단을 묶음 그림과 뛰어 세기로 만들고 외워요.',
    legacyLevelIds: legacy,
    screens: [
      ElemScreen(
        title: '단원 소개',
        lines: [ElemLine(ElemLineKind.intro, scene)],
        figure: groupsOf(thing, a, 3),
      ),
      ElemScreen(
        title: '$a단 만들기',
        lines: [
          ElemLine(ElemLineKind.student, '$a단은 어떻게 만들어요?'),
          ElemLine(ElemLineKind.teacher, '$a씩 뛰어 세요. ${[for (var k = 1; k <= 5; k++) a * k].join(', ')} …'),
          ElemLine(ElemLineKind.why, '곱하는 수가 1 커질 때마다 곱이 $a씩 커지기 때문이에요.'),
        ],
        figure: ElemNumberLineFigure(min: 0, max: a * 5, start: 0, jumps: List.filled(5, a)),
      ),
      ElemScreen(
        title: '$b단 만들기',
        lines: [
          ElemLine(ElemLineKind.student, '$b단은요?'),
          ElemLine(ElemLineKind.teacher, '${times(b, 1)} = $b, ${times(b, 2)} = ${b * 2}, ${times(b, 3)} = ${b * 3} …'),
        ],
        figure: ElemArrayFigure(3, b),
      ),
      ElemScreen(
        title: '핵심 문답 · 기억할 것',
        lines: [
          ElemLine(ElemLineKind.core, '${times(a, 4)} = ${a * 4}이면 ${times(a, 5)} = ${a * 4} + $a = ${a * 5}'),
          ElemLine(ElemLineKind.remember, '$b단: ${[for (var k = 1; k <= 9; k++) b * k].join(', ')}'),
        ],
        figureOpen: false,
      ),
      ElemScreen(
        title: '짧은 점검',
        lines: [ElemLine(ElemLineKind.teacher, '${times(b, 7)} = ?')],
        check: ElemCheck(
          choices: ['${b * 7 - b}', '${b * 7}', '${b * 7 + b}'],
          answerIndex: 1,
          reveal: '${times(b, 7)} = ${yeyo('${b * 7}')}.',
        ),
      ),
    ],
    stages: [
      stage(id, 'compute', _c, '${dans.join('단·')}단 외우기', 5, 'E2-GUGU-${dans.join()}-C', (r, i) => gugu(r, i, dans)),
      ...wordStages(
        treeId: id,
        typePrefix: 'E2-GUGU-${dans.join()}',
        make: (r, i, k) => mulWordProblem(r, i, k, pick(r, dans), rnd(r, 2, k == ElemStageKind.wordPicture ? 4 : 9)),
      ),
    ],
  );
}

final ElemTree _gugu25 = _guguTree(
  id: '초2-구구-01',
  title: '2단과 5단',
  dans: const [2, 5],
  legacy: const ['mul_02', 'mul_05'],
  thing: ElemThing.shoe,
  scene: '신발은 2짝이 한 켤레, 손가락은 한 손에 5개예요.',
);

final ElemTree _gugu36 = _guguTree(
  id: '초2-구구-02',
  title: '3단과 6단',
  dans: const [3, 6],
  legacy: const ['mul_03', 'mul_06'],
  thing: ElemThing.apple,
  scene: '세발자전거 바퀴는 3개, 곤충 다리는 6개예요.',
);

final ElemTree _gugu48 = _guguTree(
  id: '초2-구구-03',
  title: '4단과 8단',
  dans: const [4, 8],
  legacy: const ['mul_04', 'mul_08'],
  thing: ElemThing.car,
  scene: '자동차 바퀴는 4개, 문어 다리는 8개예요.',
);

final ElemTree _gugu79 = _guguTree(
  id: '초2-구구-04',
  title: '7단과 9단',
  dans: const [7, 9],
  legacy: const ['mul_07', 'mul_09'],
  thing: ElemThing.candy,
  scene: '일주일은 7일이에요. 9칸짜리 빙고판도 있어요.',
);

ElemProblem _oneZeroTable(Random r, int i) {
  final n = rnd(r, 2, 9);
  final m = rnd(r, 2, 9);
  return switch (i % 4) {
    0 => numQ('${times(1, n)} = □', n, '1씩 $n묶음은 ${yeyo('$n')}.'),
    1 => numQ('${times(0, n)} = □', 0, '0을 몇 번 더해도 0이에요.'),
    2 => numQ('${times(n, 0)} = □', 0, '어떤 수에 0을 곱하면 0이에요.'),
    _ => numQ('${times(n, m)} = $m × □', n, '곱하는 두 수를 바꾸어도 곱은 같아요. □는 ${yeyo('$n')}.',
        figure: ElemArrayFigure(m, n)),
  };
}

final ElemTree _gugu10 = ElemTree(
  id: '초2-구구-05',
  title: '1단, 0의 곱, 곱셈표',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-11'],
  summary: '1의 곱과 0의 곱을 알고, 곱셈표에서 규칙을 찾아요.',
  legacyLevelIds: const ['E-INEQ-06'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '고리 던지기에서 0점 칸에 3번 넣으면 몇 점일까요?')],
      figure: ElemTableFigure(['점수', '0점', '1점', '2점'], [
        ['넣은 횟수', '3', '2', '1'],
      ]),
    ),
    ElemScreen(
      title: '1의 곱',
      lines: [
        ElemLine(ElemLineKind.student, '1 × 4는요?'),
        ElemLine(ElemLineKind.teacher, '1씩 4묶음, 4예요. 1단은 곱하는 수가 그대로 답이에요.'),
      ],
      figure: ElemArrayFigure(4, 1),
    ),
    ElemScreen(
      title: '0의 곱',
      lines: [
        ElemLine(ElemLineKind.student, '0점 칸에 3번 넣으면요?'),
        ElemLine(ElemLineKind.teacher, '0 × 3 = 0, 0점이에요. 어떤 수와 0의 곱도 0이에요.'),
        ElemLine(ElemLineKind.why, '0을 여러 번 더해도 0이기 때문이에요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '곱셈표',
      lines: [
        ElemLine(ElemLineKind.student, '3 × 4와 4 × 3은 같아요?'),
        ElemLine(ElemLineKind.teacher, '네, 둘 다 12예요. 곱하는 두 수를 바꾸어도 곱은 같아요.'),
      ],
      figure: ElemTableFigure(['×', '1', '2', '3', '4'], [
        ['1', '1', '2', '3', '4'],
        ['2', '2', '4', '6', '8'],
        ['3', '3', '6', '9', '12'],
        ['4', '4', '8', '12', '16'],
      ]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '1 × ■ = ■, 0 × ■ = 0, ■ × 0 = 0'),
        ElemLine(ElemLineKind.remember, '■ × ▲ = ▲ × ■'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '7 × 0 = ?')],
      check: ElemCheck(choices: ['0', '7', '70'], answerIndex: 0, reveal: '어떤 수에 0을 곱하면 0이에요.'),
    ),
  ],
  stages: [
    stage('초2-구구-05', 'compute', _c, '1단 · 0의 곱 · 곱셈표', 6, 'E2-GUGU-10-C', _oneZeroTable),
  ],
);

final ElemTree _guguApplied = ElemTree(
  id: '초2-구구-응용',
  title: '곱셈구구 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수01-11'],
  summary: '곱셈구구로 □, 거꾸로, 곱과 덧셈 섞기, 두 단계 문제를 풀어요.',
  legacyLevelIds: const ['E-INEQ-06'],
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '곱하는 수가 1 커지면 곱은 단의 수만큼 커져요.'),
        ElemLine(ElemLineKind.core, '■ × ▲ = ▲ × ■, ■ × 0 = 0'),
      ],
      figure: ElemArrayFigure(3, 6),
    ),
  ],
  stages: appliedStages(
    treeId: '초2-구구-응용',
    typePrefix: 'E2-GUGUX',
    titles: const ['곱셈구구의 □', '거꾸로 생각하기', '곱셈과 덧셈·뺄셈 섞기', '두 단계 문장제', '시간 단축 도전'],
    blank: (r, i) {
      final a = rnd(r, 2, 9);
      final b = rnd(r, 2, 9);
      return i.isEven
          ? numQ('□ × $b = ${a * b}', a, '$b단을 거꾸로 보면 □는 ${yeyo('$a')}.')
          : numQ('$a × □ = ${a * b}', b, '$a단에서 ${iGa(a * b)} 되는 곳을 찾아요. □는 ${yeyo('$b')}.');
    },
    reverse: (r, i) {
      final a = rnd(r, 2, 9);
      final b = rnd(r, 2, 9);
      return numQ('어떤 수에 ${eulReul(a)} 곱했더니 ${iGa(a * b)} 되었어요. 어떤 수는?', b, '$a × □ = ${a * b}에서 □는 ${yeyo('$b')}.');
    },
    mixThree: (r, i) {
      final a = rnd(r, 2, 9);
      final b = rnd(r, 2, 9);
      final p = a * b;
      if (i.isEven) {
        final c = rnd(r, 1, 9);
        return numQ('${times(a, b)}의 곱에 ${eulReul(c)} 더하면 얼마일까요?', p + c,
            '${times(a, b)} = $p, ${plus(p, c)} = ${p + c}');
      }
      final c = rnd(r, 1, min(9, p - 1));
      return numQ('${times(a, b)}의 곱에서 ${eulReul(c)} 빼면 얼마일까요?', p - c,
          '${times(a, b)} = $p, ${minus(p, c)} = ${p - c}');
    },
    twoStep: (r, i) {
      final a = rnd(r, 3, 9);
      final b = rnd(r, 2, 6);
      final eat = rnd(r, 1, a);
      return i.isEven
          ? numQ('귤이 한 봉지에 $a개씩 $b봉지 있어요. 그중 $eat개를 먹었어요. 남은 귤은 몇 개일까요?', a * b - eat,
              '${times(a, b)} = ${a * b}, ${minus(a * b, eat)} = ${a * b - eat}')
          : numQ('의자가 한 줄에 $a개씩 $b줄 있어요. 의자를 한 줄 더 놓으면 의자는 모두 몇 개일까요?', a * (b + 1),
              '${times(a, b + 1)} = ${a * (b + 1)}');
    },
    speed: (r, i) => gugu(r, 0, [rnd(r, 2, 9)]),
    speedSeconds: 3,
  ),
);

final ElemUnit unitGugu = ElemUnit(
  id: 'g2-gugu',
  grade: 2,
  term: 2,
  title: '곱셈구구',
  achievementCodes: const ['2수01-11'],
  trees: [_gugu25, _gugu36, _gugu48, _gugu79, _gugu10],
  applied: _guguApplied,
);
