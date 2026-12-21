/// 초4 2학기: 분수의 덧셈과 뺄셈 · 삼각형 · 소수의 덧셈과 뺄셈 · 사각형 · 꺾은선그래프 · 다각형.
///
/// 단원 순서는 연결표(4-2 열)의 번호를 따랐다. 같은 자료의 평가 계획 부분은
/// 1 삼각형 · 2 분수 · 3 사각형 · 4 소수 · 5 다각형 · 6 꺾은선으로 적혀 있어 서로 다르다(보고에 적음).
///
/// 근거: 경기도교육청 2025 초3~4 2학기 수업·평가계획 예시의 성취기준-단원 연결표(4-2 열),
/// 별책 8 3~4학년군 성취기준. 단원 안 트리 순서는 근거 자료에 없어 성취기준 문장 순서와
/// 기존 레벨(E-GEO-13~15, E-ANG-05, add_13~17·20, sub_13~17·20, E-NUM-02, E-DATA-04)에 맞춘 앱 설계다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade3_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = kCompute;

// ─────────────────────────────────────────────────────────────
// 1. 삼각형
// ─────────────────────────────────────────────────────────────

const List<(double, double)> kIsoPts = [(0.5, 0), (0.12, 1), (0.88, 1)];
const List<(double, double)> kEquiPts = [(0.5, 0), (0.08, 0.9), (0.92, 0.9)];

final ElemTree _g4TriSides = conceptTree(
  id: '초4-삼각형-01',
  title: '이등변삼각형과 정삼각형',
  codes: const ['4수03-08'],
  summary: '변의 길이에 따라 이등변삼각형·정삼각형으로 분류하고 각의 성질을 알아요.',
  legacy: const ['E-GEO-13'],
  intro: introScreen('두 변의 길이가 같은 삼각형을 접으면 꼭 겹쳐요.', figure: const ElemPolyFigure(kIsoPts, sideLabels: ['5cm', '', '5cm'])),
  teach: [
    talk('이등변삼각형', '두 변의 길이가 같은 삼각형은요?', '이등변삼각형이에요. 길이가 같은 두 변에 붙은 두 각의 크기도 같아요.',
        figure: const ElemPolyFigure(kIsoPts, sideLabels: ['5cm', '', '5cm'], vertexLabels: ['', '70°', '70°'])),
    talk('정삼각형', '세 변의 길이가 모두 같으면요?', '정삼각형이에요. 세 각이 모두 60°예요.',
        figure: const ElemPolyFigure(kEquiPts, sideLabels: ['4cm', '4cm', '4cm'], vertexLabels: ['60°', '60°', '60°'])),
  ],
  core: coreScreen('이등변삼각형: 두 변·두 각이 같아요. 정삼각형: 세 변이 같고 세 각이 60°', '정삼각형은 이등변삼각형이라고도 할 수 있어요.'),
  check: checkScreen('이등변삼각형의 꼭지각이 40°일 때 나머지 한 각은?', const ['40°', '70°', '140°'], 1, '(180 − 40) ÷ 2 = 70°예요.'),
  stages: [
    stage('초4-삼각형-01', 'compute', _c, '변과 각 구하기', 10, 'E4-TRI-01-C', (r, i) {
      final top = rnd(r, 2, 32) * 5;
      final base = (180 - top) ~/ 2;
      final s = rnd(r, 3, 20), b = rnd(r, 2, 15);
      return switch (i % 4) {
        0 => numQ('이등변삼각형의 꼭지각이 $top°예요. 밑각 하나는 몇 도일까요?', base, '(180 − $top) ÷ 2 = $base',
            figure: ElemPolyFigure(kIsoPts, vertexLabels: ['$top°', '?', ''])),
        1 => numQ('이등변삼각형의 밑각 하나가 $base°예요. 꼭지각은 몇 도일까요?', 180 - base * 2, '180 − $base × 2 = ${180 - base * 2}',
            figure: ElemPolyFigure(kIsoPts, vertexLabels: ['?', '$base°', ''])),
        2 => numQ('세 변의 길이의 합이 ${3 * s}cm인 정삼각형의 한 변은 몇 cm일까요?', s, '${divide(3 * s, 3)} = $s cm'),
        _ => numQ('길이가 같은 두 변이 각각 ${s}cm, 나머지 한 변이 ${b}cm인 이등변삼각형의 세 변의 길이의 합은?', 2 * s + b,
            '$s + $s + $b = ${2 * s + b}', figure: ElemPolyFigure(kIsoPts, sideLabels: ['${s}cm', '${b}cm', '${s}cm'])),
      };
    }),
  ],
);

final ElemTree _g4TriAngles = conceptTree(
  id: '초4-삼각형-02',
  title: '예각삼각형과 둔각삼각형',
  codes: const ['4수03-09'],
  summary: '가장 큰 각의 크기에 따라 예각·직각·둔각삼각형으로 분류해요.',
  legacy: const ['E-GEO-13'],
  intro: introScreen('삼각형의 가장 큰 각을 보면 이름을 알 수 있어요.', figure: const ElemPolyFigure(kObtuseTriPts)),
  teach: [
    talk('예각삼각형', '세 각이 모두 예각이면요?', '예각삼각형이에요.', figure: const ElemPolyFigure(kAcuteTriPts)),
    talk('둔각삼각형', '한 각이 둔각이면요?', '둔각삼각형이에요. 둔각은 하나만 있을 수 있어요.', figure: const ElemPolyFigure(kObtuseTriPts)),
  ],
  core: coreScreen('가장 큰 각 < 90° → 예각, = 90° → 직각, > 90° → 둔각삼각형', '세 각의 합이 180°라 둔각이나 직각은 하나뿐이에요.'),
  check: checkScreen('두 각이 30°, 40°인 삼각형은?', const ['예각삼각형', '직각삼각형', '둔각삼각형'], 2, '나머지 각 110°, 둔각삼각형이에요.'),
  stages: [
    stage('초4-삼각형-02', 'compute', _c, '삼각형 분류', 9, 'E4-TRI-02-C', (r, i) {
      const names = ['예각삼각형', '직각삼각형', '둔각삼각형'];
      final kind = i % 3;
      final big = switch (kind) { 0 => rnd(r, 13, 17) * 5, 1 => 90, _ => rnd(r, 19, 30) * 5 };
      final rest = 180 - big;
      final a = rnd(r, 1, rest ~/ 5 - 1) * 5;
      var b = rest - a;
      var x = a;
      if (kind == 0 && (x >= 90 || b >= 90 || x > big || b > big)) {
        x = rest ~/ 2;
        b = rest - x;
      }
      return pickWord(r, '두 각이 $x°, $b°인 삼각형은 어떤 삼각형일까요?', names[kind], names,
          '나머지 각은 180 − $x − $b = $big°라서 ${yeyo(names[kind])}.');
    }),
  ],
);

final ElemTree _g4TriApplied = appliedTree(
  id: '초4-삼각형-응용',
  title: '삼각형 응용·심화',
  codes: const ['4수03-08', '4수03-09'],
  summary: '이등변삼각형·정삼각형의 성질로 각과 변을 구해요.',
  legacy: const ['E-GEO-13'],
  remember: '이등변삼각형: 두 밑각이 같아요. 정삼각형: 60°, 60°, 60°',
  core: '삼각형의 세 각의 합은 180°',
  typePrefix: 'E4-TRIX',
  titles: const ['□ 안의 각', '거꾸로 생각하기', '정삼각형 이어 붙이기', '두 단계 문제', '시간 단축 도전'],
  blank: (r, i) {
    if (i.isOdd) {
      final a = rnd(r, 20, 100), b = rnd(r, 20, 150 - a);
      return numQ('삼각형에서 $a° + $b° + □° = 180°', 180 - a - b, '180 − $a − $b = ${180 - a - b}');
    }
    final base = rnd(r, 20, 85);
    return numQ('이등변삼각형에서 □° + $base° + $base° = 180°', 180 - 2 * base, '180 − ${2 * base} = ${180 - 2 * base}');
  },
  reverse: (r, i) {
    final s = rnd(r, 2, 15), b = rnd(r, 2, 20);
    return numQ('세 변의 길이의 합이 ${2 * s + b}cm인 이등변삼각형의 나머지 한 변이 ${b}cm예요. 길이가 같은 변 하나는 몇 cm일까요?', s,
        '(${2 * s + b} − $b) ÷ 2 = $s');
  },
  mix: (r, i) {
    final s = rnd(r, 2, 12), n = rnd(r, 2, 6);
    return numQ('한 변이 ${s}cm인 정삼각형 $n개를 한 줄로 이어 붙여 만든 도형의 둘레(바깥 테두리)는 몇 cm일까요?', s * (n + 2),
        '바깥 변은 ${n + 2}개, ${times(s, n + 2)} = ${s * (n + 2)}');
  },
  twoStep: (r, i) {
    final top = rnd(r, 10, 85) * 2;
    final base = (180 - top) ~/ 2;
    return numQ('이등변삼각형의 꼭지각이 $top°예요. 밑각 하나의 바깥쪽 각(일직선 위)은 몇 도일까요?', 180 - base, '밑각 $base°, 180 − $base = ${180 - base}');
  },
  speed: (r, i) {
    final top = rnd(r, 2, 32) * 5;
    return numQ('이등변삼각형 꼭지각 $top° → 밑각 □°', (180 - top) ~/ 2, '${(180 - top) ~/ 2}°');
  },
  speedSeconds: 6,
);

final ElemUnit unitG4Tri = ElemUnit(
  id: 'g4-tri',
  grade: 4,
  term: 2,
  title: '삼각형',
  achievementCodes: const ['4수03-08', '4수03-09'],
  trees: [_g4TriSides, _g4TriAngles],
  applied: _g4TriApplied,
);

// ─────────────────────────────────────────────────────────────
// 2. 분수의 덧셈과 뺄셈 (분모가 같은 분수)
// ─────────────────────────────────────────────────────────────

/// 분모가 [d] 인 분수 값 [n]/[d] 를 답 꼴로: 1보다 작으면 진분수, 아니면 대분수(자연수면 자연수).
String fracAns(int n, int d) => n < d ? fr(n, d) : toMixed(n, d);

/// 같은 분모의 보기들은 분자 값으로 먼저 구분한 뒤 표시한다.
/// 가분수와 대분수는 표기가 달라도 같은 값이므로 오답으로 섞지 않는다.
List<String> mixedWrongs(int n, int d) {
  final numerators = <int>{n + 1, if (n > 1) n - 1, n + 2, n + d}
    ..remove(n);
  return [for (final candidate in numerators) fracAns(candidate, d)];
}

ElemProblem fracAnsQ(
  Random r,
  String prompt,
  int n,
  int d,
  String expl, {
  ElemFigure? figure,
}) =>
    n < d
        ? strQ(prompt, fr(n, d), expl, figure: figure)
        : choiceQ(
            r,
            prompt,
            toMixed(n, d),
            mixedWrongs(n, d)..shuffle(r),
            expl,
            figure: figure,
          );

final ElemTree _g4FracAdd = conceptTree(
  id: '초4-분수덧뺄-01',
  title: '분모가 같은 진분수의 덧셈과 뺄셈',
  codes: const ['4수01-15'],
  summary: '분모는 그대로 두고 분자끼리 더하거나 빼요.',
  legacy: const ['add_16', 'sub_16'],
  intro: introScreen('피자 2/8과 3/8을 먹으면 모두 얼마를 먹은 걸까요?', figure: const ElemFractionFigure(5, 8, shape: ElemFracShape.circle)),
  teach: [
    talk('덧셈', '2/8 + 3/8은요?', '1/8이 2개와 3개, 모두 5개라서 5/8이에요.', figure: const ElemFractionFigure(5, 8)),
    talk('뺄셈', '7/9 − 4/9는요?', '1/9이 7개에서 4개를 빼면 3개, 3/9예요.'),
    talk('합이 1보다 크면', '5/6 + 4/6은요?', '9/6 = 1과 3/6이에요. 가분수는 대분수로 바꾸어 나타내요.'),
  ],
  core: coreScreen('▲/■ + ●/■ = (▲ + ●)/■', '분모끼리는 더하지 않아요.'),
  check: checkScreen('3/7 + 2/7 = ?', const ['5/7', '5/14', '6/7'], 0, '분자끼리 3 + 2 = 5, 5/7이에요.'),
  stages: [
    stage('초4-분수덧뺄-01', 'compute', _c, '진분수 덧셈 · 뺄셈', 10, 'E4-FRA-01-C', (r, i) {
      final d = rnd(r, 3, 15), a = rnd(r, 1, d - 1), b = rnd(r, 1, d - 1);
      return switch (i % 4) {
        0 || 1 => fracAnsQ(r, '${fr(a, d)} + ${fr(b, d)} = ?', a + b, d, '분자끼리 $a + $b = ${a + b}, ${a + b >= d ? '가분수는 대분수로: ' : ''}${fracAns(a + b, d)}'),
        2 => () {
            final lo = rnd(r, 1, d - 2), hi = rnd(r, lo + 1, d - 1);
            return strQ('${fr(hi, d)} − ${fr(lo, d)} = ?', fr(hi - lo, d), '분자끼리 $hi − $lo = ${hi - lo}');
          }(),
        _ => strQ('1 − ${fr(a, d)} = ?', fr(d - a, d), '1 = ${fr(d, d)}, ${fr(d, d)} − ${fr(a, d)} = ${fr(d - a, d)}'),
      };
    }),
    ...upperWordStages('초4-분수덧뺄-01', 'E4-FRA-01', (r, i) {
      final d = rnd(r, 4, 12), a = rnd(r, 1, d - 2), b = rnd(r, 1, d - 1 - a);
      final add = i % 4 != 3;
      final t = pick(r, const [('우유', 'L'), ('주스', 'L'), ('색 테이프', 'm'), ('밀가루', 'kg')]);
      return add
          ? WordSpec(
              prompt: '${iGa(t.$1)} 한 그릇에 ${fr(a, d)} ${t.$2}, 다른 그릇에 ${fr(b, d)} ${t.$2} 있어요. 모두 몇 ${t.$2}일까요?',
              answer: fr(a + b, d),
              explanation: '${fr(a, d)} + ${fr(b, d)} = ${fr(a + b, d)}',
              expr: '${fr(a, d)} + ${fr(b, d)}',
              wrongExprs: ['${fr(a, d)} + ${fr(b, d + d)}', '${fr(a + b, d)} − ${fr(a, d)}', '${fr(d, d)} − ${fr(a + b, d)}'],
              figure: ElemFractionFigure(a + b, d),
              hint: '분모는 그대로, 분자끼리 더해요.',
            )
          : WordSpec(
              prompt: '${t.$1} ${fr(a + b, d)} ${t.$2} 중에서 ${eulReul('${fr(b, d)} ${t.$2}')} 썼어요. 남은 것은 몇 ${t.$2}일까요?',
              answer: fr(a, d),
              explanation: '${fr(a + b, d)} − ${fr(b, d)} = ${fr(a, d)}',
              expr: '${fr(a + b, d)} − ${fr(b, d)}',
              wrongExprs: ['${fr(a + b, d)} + ${fr(b, d)}', '${fr(b, d)} + ${fr(a, d)}'],
              figure: ElemFractionFigure(a + b, d),
              hint: '남은 양은 빼요.',
            );
    }),
  ],
);

final ElemTree _g4MixedAdd = conceptTree(
  id: '초4-분수덧뺄-02',
  title: '대분수의 덧셈과 뺄셈',
  codes: const ['4수01-15'],
  summary: '자연수끼리, 분수끼리 계산하고, 모자라면 자연수에서 1을 받아내려요.',
  legacy: const ['add_20', 'sub_20', 'add_17', 'sub_17'],
  intro: introScreen('끈 2와 3/5 m와 1과 4/5 m를 이으면 몇 m일까요?'),
  teach: [
    talk('대분수의 덧셈', '2와 3/5 + 1과 4/5은요?', '자연수 2 + 1 = 3, 분수 3/5 + 4/5 = 7/5 = 1과 2/5. 모두 4와 2/5예요.'),
    talk('받아내림이 있는 뺄셈', '3과 1/4 − 1과 3/4은요?', '1/4에서 3/4을 뺄 수 없으니 3과 1/4을 2와 5/4로 바꿔요. 2와 5/4 − 1과 3/4 = 1과 2/4예요.',
        why: '자연수 1은 4/4와 같아요.'),
    talk('가분수로 바꾸어 계산', '다른 방법은요?', '3과 1/4 = 13/4, 1과 3/4 = 7/4. 13/4 − 7/4 = 6/4 = 1과 2/4예요.'),
  ],
  core: coreScreen('자연수끼리, 분수끼리', '분수 부분이 모자라면 자연수 1을 ■/■로 바꾸어요.'),
  check: checkScreen('1과 2/6 + 2와 3/6 = ?', const ['3과 5/6', '3과 5/12', '4와 5/6'], 0, '자연수 3, 분수 5/6이에요.'),
  stages: [
    stage('초4-분수덧뺄-02', 'compute', _c, '대분수 덧셈 · 뺄셈', 14, 'E4-FRA-02-C', (r, i) {
      final d = rnd(r, 3, 12), w1 = rnd(r, 1, 6), w2 = rnd(r, 1, 5), n1 = rnd(r, 1, d - 1), n2 = rnd(r, 1, d - 1);
      final x = w1 * d + n1, y = w2 * d + n2;
      if (i.isEven) {
        return fracAnsQ(r, '${mixed(w1, n1, d)} + ${mixed(w2, n2, d)} = ?', x + y, d, '자연수 ${w1 + w2}, 분수 ${fr(n1 + n2, d)} → ${fracAns(x + y, d)}');
      }
      final big = max(x, y) + d, small = min(x, y);
      return fracAnsQ(r, '${toMixed(big, d)} − ${toMixed(small, d)} = ?', big - small, d,
          '${fr(big, d)} − ${fr(small, d)} = ${fr(big - small, d)} = ${fracAns(big - small, d)}');
    }),
    stage('초4-분수덧뺄-02', 'whole', _c, '(자연수) − (분수)', 10, 'E4-FRA-02-W', (r, i) {
      final d = rnd(r, 3, 12), w = rnd(r, 2, 9), n = rnd(r, 1, d - 1);
      return i.isEven
          ? fracAnsQ(r, '$w − ${fr(n, d)} = ?', w * d - n, d, '$w = ${fr(w * d, d)}, ${fr(w * d, d)} − ${fr(n, d)} = ${fracAns(w * d - n, d)}')
          : fracAnsQ(r, '$w − ${mixed(1, n, d)} = ?', w * d - d - n, d, '${fr(w * d, d)} − ${fr(d + n, d)} = ${fr(w * d - d - n, d)}');
    }),
  ],
);

final ElemTree _g4FracApplied = appliedTree(
  id: '초4-분수덧뺄-응용',
  title: '분수의 덧셈과 뺄셈 응용·심화',
  codes: const ['4수01-15'],
  summary: '□가 있는 분수 식, 어떤 수 구하기, 이어 붙인 길이 문제를 풀어요.',
  legacy: const ['add_20', 'sub_20'],
  remember: '분모가 같으면 분자끼리 계산해요.',
  core: '자연수 1 = ■/■',
  typePrefix: 'E4-FRAX',
  titles: const ['□ 안의 분수', '어떤 수 구하기', '세 분수의 계산', '두 단계 문장제', '시간 단축 도전'],
  blank: (r, i) {
    final d = rnd(r, 4, 15), a = rnd(r, 1, d - 2), b = rnd(r, 1, d - 1 - a);
    return i.isEven
        ? numQ('${fr(a, d)} + □/$d = ${fr(a + b, d)}', b, '${a + b} − $a = $b')
        : numQ('${fr(a + b, d)} − □/$d = ${fr(a, d)}', b, '${a + b} − $a = $b');
  },
  reverse: (r, i) {
    final d = rnd(r, 4, 12), a = rnd(r, 1, d - 2), b = rnd(r, 1, d - 1 - a);
    return strQ('어떤 수에 ${eulReul(fr(b, d))} 더했더니 ${iGa(fr(a + b, d))} 되었어요. 어떤 수는?', fr(a, d), '${fr(a + b, d)} − ${fr(b, d)} = ${fr(a, d)}');
  },
  mix: (r, i) {
    final d = rnd(r, 5, 15), a = rnd(r, 2, d - 1), b = rnd(r, 1, d - 1), c = rnd(r, 1, min(a + b - 1, d - 1));
    return fracAnsQ(r, '${fr(a, d)} + ${fr(b, d)} − ${fr(c, d)} = ?', a + b - c, d, '분자끼리 $a + $b − $c = ${a + b - c}');
  },
  twoStep: (r, i) {
    final d = rnd(r, 3, 9), a = rnd(r, 1, d - 1), b = rnd(r, 1, d - 1), over = rnd(r, 1, min(a, b));
    return fracAnsQ(r, '길이가 ${fr(a + d, d)} m와 ${fr(b + d, d)} m인 두 끈을 ${fr(over, d)} m 겹쳐 이었어요. 이은 끈은 몇 m일까요?',
        a + b + 2 * d - over, d, '${fr(a + d, d)} + ${fr(b + d, d)} − ${fr(over, d)} = ${fr(a + b + 2 * d - over, d)}');
  },
  speed: (r, i) {
    final d = rnd(r, 3, 15), a = rnd(r, 1, d - 2), b = rnd(r, 1, d - 1 - a);
    return strQ('${fr(a, d)} + ${fr(b, d)} = ?', fr(a + b, d), fr(a + b, d));
  },
  speedSeconds: 5,
);

final ElemUnit unitG4FracAdd = ElemUnit(
  id: 'g4-fracadd',
  grade: 4,
  term: 2,
  title: '분수의 덧셈과 뺄셈',
  achievementCodes: const ['4수01-15'],
  trees: [_g4FracAdd, _g4MixedAdd],
  applied: _g4FracApplied,
);

// ─────────────────────────────────────────────────────────────
// 3. 사각형
// ─────────────────────────────────────────────────────────────

const List<(double, double)> kRhombusPts = [(0.5, 0), (1, 0.5), (0.5, 1), (0, 0.5)];

const List<String> kQuadNames = ['사다리꼴', '평행사변형', '마름모', '직사각형', '정사각형'];

final ElemTree _g4PerpPar = conceptTree(
  id: '초4-사각형-01',
  title: '수직과 평행',
  codes: const ['4수03-03'],
  summary: '두 직선이 직각으로 만나면 수직, 만나지 않으면 평행이에요.',
  legacy: const ['E-ANG-05'],
  intro: introScreen('공책의 줄과 세로선은 어떻게 만날까요?', figure: const ElemLinesFigure('perpendicular')),
  teach: [
    talk('수직과 수선', '두 직선이 만나서 직각을 이루면요?', '서로 수직이라고 하고, 한 직선을 다른 직선의 수선이라고 해요.',
        figure: const ElemLinesFigure('perpendicular')),
    talk('평행과 평행선', '아무리 늘여도 만나지 않으면요?', '평행하다고 하고, 그 두 직선을 평행선이라고 해요.', figure: const ElemLinesFigure('parallel')),
    talk('평행선 사이의 거리', '평행선 사이의 거리는요?', '한 직선에서 다른 직선에 그은 수선의 길이예요. 어디서 재어도 같아요.'),
  ],
  core: coreScreen('수직: 만나서 직각 · 평행: 만나지 않음', '평행선 사이의 거리는 수선의 길이'),
  check: checkScreen('직사각형에서 서로 평행한 변은 몇 쌍?', const ['1쌍', '2쌍', '4쌍'], 1, '마주 보는 변이 2쌍 평행해요.'),
  stages: [
    stage('초4-사각형-01', 'compute', _c, '수직 · 평행 찾기', 8, 'E4-QUAD-01-C', (r, i) {
      final shapes = [
        ('직사각형', kRectPts, 4, 2),
        ('정사각형', kSquarePts, 4, 2),
        ('사다리꼴', kTrapPts, 0, 1),
        ('평행사변형', kParaPts, 0, 2),
        ('마름모', kRhombusPts, 0, 2),
        ('직각삼각형', kRightTriPts, 1, 0),
      ];
      final (name, pts, perp, par) = shapes[r.nextInt(shapes.length)];
      final n = rnd(r, 2, 40);
      final k = rnd(r, 1, 9);
      return switch (i % 3) {
        0 => numQ('$name $k개가 있어요. 서로 평행한 변은 모두 몇 쌍일까요?', par * k, '한 개에 $par쌍, ${times(par, k)} = ${par * k}', figure: ElemPolyFigure(pts)),
        1 => numQ('$name $k개가 있어요. 서로 수직인 변은 모두 몇 쌍일까요?', perp * k, '한 개에 $perp쌍, ${times(perp, k)} = ${perp * k}', figure: ElemPolyFigure(pts)),
        _ => numQ('평행선 사이의 거리가 ${n}cm예요. 두 평행선에 수직인 선분을 그으면 그 길이는 몇 cm일까요?', n, '평행선 사이의 거리는 수선의 길이예요.',
            figure: const ElemLinesFigure('parallel')),
      };
    }),
  ],
);

final ElemTree _g4Quads = conceptTree(
  id: '초4-사각형-02',
  title: '여러 가지 사각형',
  codes: const ['4수03-10'],
  summary: '사다리꼴·평행사변형·마름모의 뜻과 성질을 알고 사각형 사이의 관계를 알아요.',
  legacy: const ['E-GEO-14'],
  intro: introScreen('평행한 변의 수와 변의 길이로 사각형을 나누어 봐요.', figure: const ElemPolyFigure(kParaPts)),
  teach: [
    talk('사다리꼴', '평행한 변이 한 쌍이라도 있으면요?', '사다리꼴이에요.', figure: const ElemPolyFigure(kTrapPts)),
    talk('평행사변형', '마주 보는 두 쌍의 변이 평행하면요?', '평행사변형이에요. 마주 보는 변의 길이와 마주 보는 각의 크기가 같아요.',
        figure: const ElemPolyFigure(kParaPts, vertexLabels: ['120°', '60°', '120°', '60°'])),
    talk('마름모', '네 변의 길이가 모두 같으면요?', '마름모예요. 마주 보는 각이 같고, 두 대각선이 수직으로 만나요.', figure: const ElemPolyFigure(kRhombusPts)),
  ],
  core: coreScreen('정사각형은 모두 직사각형·마름모이고, 직사각형과 마름모는 모두 평행사변형이에요. 평행사변형은 모두 사다리꼴이에요.', '평행사변형의 이웃한 두 각의 합은 180°'),
  check: checkScreen('네 변의 길이가 모두 같은 사각형은?', const ['사다리꼴', '마름모', '직사각형'], 1, '마름모예요.'),
  stages: [
    stage('초4-사각형-02', 'compute', _c, '사각형의 성질', 10, 'E4-QUAD-02-C', (r, i) {
      final a = rnd(r, 7, 17) * 5 + 5;
      final s = rnd(r, 3, 20), t = rnd(r, 3, 20);
      return switch (i % 4) {
        0 => numQ('평행사변형의 한 각이 $a°예요. 이웃한 각은 몇 도일까요?', 180 - a, '이웃한 두 각의 합은 180°, 180 − $a = ${180 - a}',
            figure: ElemPolyFigure(kParaPts, vertexLabels: ['', '$a°', '?', ''])),
        1 => numQ('마름모의 한 변이 ${s}cm예요. 네 변의 길이의 합은 몇 cm일까요?', 4 * s, '${times(s, 4)} = ${4 * s}', figure: const ElemPolyFigure(kRhombusPts)),
        2 => numQ('평행사변형의 두 변이 ${s}cm, ${t}cm예요. 네 변의 길이의 합은 몇 cm일까요?', 2 * (s + t), '($s + $t) × 2 = ${2 * (s + t)}',
            figure: ElemPolyFigure(kParaPts, sideLabels: ['${s}cm', '${t}cm', '', ''])),
        _ => () {
            final facts = [
              ('평행한 변이 한 쌍이라도 있는 사각형', '사다리꼴'),
              ('마주 보는 두 쌍의 변이 서로 평행한 사각형', '평행사변형'),
              ('네 변의 길이가 모두 같은 사각형', '마름모'),
              ('네 각이 모두 직각인 사각형', '직사각형'),
              ('네 변의 길이가 같고 네 각이 모두 직각인 사각형', '정사각형'),
            ];
            final (q, ans) = facts[r.nextInt(facts.length)];
            return pickWord(r, '$q의 이름은?', ans, kQuadNames, '${yeyo(ans)}.', count: 4);
          }(),
      };
    }),
  ],
);

final ElemTree _g4QuadApplied = appliedTree(
  id: '초4-사각형-응용',
  title: '사각형 응용·심화',
  codes: const ['4수03-03', '4수03-10'],
  summary: '사각형의 성질로 각과 변의 길이, 평행선 사이의 거리를 구해요.',
  legacy: const ['E-GEO-14', 'E-ANG-05'],
  remember: '평행사변형: 마주 보는 변·각이 같고 이웃한 각의 합은 180°',
  core: '마름모: 네 변이 같아요.',
  typePrefix: 'E4-QUADX',
  titles: const ['□ 안의 각', '거꾸로 생각하기', '사각형 사이의 관계', '두 단계 문제', '시간 단축 도전'],
  blank: (r, i) {
    final a = rnd(r, 20, 160);
    return numQ('평행사변형에서 □° + $a° = 180°', 180 - a, '180 − $a = ${180 - a}');
  },
  reverse: (r, i) {
    final s = rnd(r, 3, 25), t = rnd(r, 3, 25);
    return i.isEven
        ? numQ('네 변의 길이의 합이 ${4 * s}cm인 마름모의 한 변은 몇 cm일까요?', s, '${divide(4 * s, 4)} = $s')
        : numQ('네 변의 길이의 합이 ${2 * (s + t)}cm인 평행사변형의 한 변이 ${s}cm예요. 다른 한 변은 몇 cm일까요?', t, '${2 * (s + t)} ÷ 2 − $s = $t');
  },
  mix: (r, i) {
    if (i % 3 == 1) {
      final a = rnd(r, 20, 160);
      return numQ('마름모의 한 각이 $a°예요. 이 각과 이웃한 각은 몇 도일까요?', 180 - a, '이웃한 두 각의 합은 180°, 180 − $a = ${180 - a}',
          figure: const ElemPolyFigure(kRhombusPts));
    }
    if (i % 3 == 2) {
      final s = rnd(r, 2, 30);
      return numQ('네 변의 길이의 합이 ${4 * s}cm인 정사각형과 둘레가 같은 마름모의 한 변은 몇 cm일까요?', s, '${divide(4 * s, 4)} = $s');
    }
    final s = rnd(r, 2, 30), t = rnd(r, 2, 30), a = rnd(r, 30, 80);
    final (q, ans) = switch (r.nextInt(4)) {
      0 => ('네 변이 모두 ${s}cm이고 한 각이 $a°인 사각형', '마름모'),
      1 => ('네 변이 모두 ${s}cm이고 네 각이 모두 직각인 사각형', '정사각형'),
      2 => ('두 변이 ${s}cm, ${s + t}cm이고 네 각이 모두 직각인 사각형', '직사각형'),
      _ => ('마주 보는 변이 ${s}cm, ${s + t}cm로 같고 한 각이 $a°인 사각형', '평행사변형'),
    };
    return pickWord(r, '$q의 가장 알맞은 이름은?', ans, kQuadNames, '조건을 모두 갖춘 가장 좁은 이름은 ${yeyo(ans)}.', count: 4);
  },
  twoStep: (r, i) {
    final a = rnd(r, 7, 17) * 5 + 5, b = rnd(r, 7, 17) * 5 + 5;
    final c = rnd(r, 7, 17) * 5 + 5;
    final d = 360 - a - b - c;
    if (d <= 0 || d >= 180) {
      return numQ('평행사변형의 한 각이 $a°예요. 나머지 세 각의 합은 몇 도일까요?', 360 - a, '네 각의 합 360°, 360 − $a = ${360 - a}');
    }
    return numQ('사각형의 세 각이 $a°, $b°, $c°예요. 나머지 한 각은 몇 도일까요?', d, '360 − $a − $b − $c = $d');
  },
  speed: (r, i) {
    final a = rnd(r, 20, 160);
    return numQ('평행사변형 한 각 $a° → 이웃한 각 □°', 180 - a, '${180 - a}°');
  },
  speedSeconds: 5,
);

final ElemUnit unitG4Quad = ElemUnit(
  id: 'g4-quad',
  grade: 4,
  term: 2,
  title: '사각형',
  achievementCodes: const ['4수03-03', '4수03-10'],
  trees: [_g4PerpPar, _g4Quads],
  applied: _g4QuadApplied,
);

// ─────────────────────────────────────────────────────────────
// 4. 소수의 덧셈과 뺄셈
// ─────────────────────────────────────────────────────────────

final ElemTree _g4DecRead = conceptTree(
  id: '초4-소수덧뺄-01',
  title: '소수 두 자리 수와 세 자리 수',
  codes: const ['4수01-13', '4수01-14'],
  summary: '0.01, 0.001을 알고 소수의 자릿값과 크기 비교, 10배·1/10을 알아요.',
  legacy: const ['E-NUM-02'],
  intro: introScreen('1을 100으로 똑같이 나눈 하나는 얼마일까요?', figure: const ElemFractionFigure(1, 100, shape: ElemFracShape.grid)),
  teach: [
    talk('0.01', '1/100은 소수로요?', '0.01이라 쓰고 영 점 영일이라고 읽어요.', figure: const ElemFractionFigure(37, 100, shape: ElemFracShape.grid)),
    talk('0.001', '1/1000은요?', '0.001, 영 점 영영일이에요.'),
    talk('자릿값', '2.475에서 7은?', '소수 둘째 자리 숫자이고 0.07을 나타내요.'),
    talk('10배와 1/10', '0.35를 10배 하면요?', '소수점이 오른쪽으로 한 칸 옮겨져 3.5예요. 1/10이면 왼쪽으로 한 칸, 0.035예요.'),
  ],
  core: coreScreen('0.01 = 1/100, 0.001 = 1/1000', '소수 끝자리 0은 생략할 수 있어요. 0.50 = 0.5'),
  check: checkScreen('0.4와 0.38 중 더 큰 수는?', const ['0.4', '0.38', '같아요'], 0, '소수 첫째 자리 4 > 3이라서 0.4가 커요.'),
  stages: [
    stage('초4-소수덧뺄-01', 'compute', _c, '소수의 자릿값 · 크기', 10, 'E4-DEC-01-C', (r, i) {
      final v = rnd(r, 1001, 9999);
      final p = v % 10 == 0 ? v + 1 : v;
      return switch (i % 5) {
        0 => () {
            final n = rnd(r, 1, 99);
            return strQ('0.01이 $n개인 수는?', dec(n, 2), '0.01 × $n = ${dec(n, 2)}');
          }(),
        1 => numQ('${dec(p, 3)}에서 소수 둘째 자리 숫자는?', p ~/ 10 % 10, '${dec(p, 3)} → 소수 둘째 자리는 ${p ~/ 10 % 10}'),
        2 => () {
            final a = rnd(r, 1, 99), b = rnd(r, 1, 999);
            final x = dec(a, 2), y = dec(b, 3);
            if (a * 10 == b) return strQ('${dec(a, 2)}의 10배는?', dec(a * 10, 2), '소수점을 오른쪽으로 한 칸 옮겨요.');
            final xBig = a * 10 > b;
            return choiceQ(r, '${waGwa(x)} $y 중 더 큰 수는?', xBig ? x : y, [xBig ? y : x],
                '높은 자리부터 차례로 비교하면 ${iGa(xBig ? x : y)} 커요.', count: 2);
          }(),
        3 => () {
            final n = rnd(r, 11, 999);
            final s = n % 10 == 0 ? n + 1 : n;
            return strQ('${dec(s, 2)}의 10배는?', dec(s * 10, 2), '소수점을 오른쪽으로 한 칸 옮겨요.');
          }(),
        _ => () {
            final n = rnd(r, 11, 999);
            final s = n % 10 == 0 ? n + 1 : n;
            return strQ('${dec(s, 1)}의 1/10은?', dec(s, 2), '소수점을 왼쪽으로 한 칸 옮겨요.');
          }(),
      };
    }),
  ],
);

final ElemTree _g4DecAdd = conceptTree(
  id: '초4-소수덧뺄-02',
  title: '소수의 덧셈과 뺄셈',
  codes: const ['4수01-16'],
  summary: '소수점끼리 맞추어 세로로 쓰고 자연수처럼 계산한 뒤 소수점을 내려 찍어요.',
  legacy: const ['add_13', 'add_14', 'add_15', 'sub_13', 'sub_14', 'sub_15'],
  intro: introScreen('1.25 kg과 0.6 kg을 합하면 몇 kg일까요?'),
  teach: [
    talk('소수점 맞추기', '1.25 + 0.6은 어떻게 써요?', '소수점끼리 맞추어 세로로 써요. 0.6은 0.60으로 생각해서 1.25 + 0.60 = 1.85예요.'),
    talk('받아올림', '0.8 + 0.5는요?', '8 + 5 = 13, 0.1이 13개라서 1.3이에요.'),
    talk('뺄셈', '3 − 1.47은요?', '3을 3.00으로 생각하고 받아내림하면 1.53이에요.'),
  ],
  core: coreScreen('소수점끼리 맞추어 계산', '빈자리는 0이 있다고 생각해요.'),
  check: checkScreen('2.4 + 1.35 = ?', const ['3.75', '3.59', '2.59'], 0, '2.40 + 1.35 = 3.75예요.'),
  stages: [
    stage('초4-소수덧뺄-02', 'compute', _c, '소수 덧셈 · 뺄셈', 14, 'E4-DEC-02-C', (r, i) {
      final pa = 1 + r.nextInt(2), pb = 1 + r.nextInt(2);
      final a = rnd(r, 11, pa == 1 ? 99 : 999), b = rnd(r, 11, pb == 1 ? 99 : 999);
      final av = a * (pa == 1 ? 10 : 1), bv = b * (pb == 1 ? 10 : 1);
      final x = dec(a, pa), y = dec(b, pb);
      if (i.isEven) return strQ('$x + $y = ?', dec(av + bv, 2), '소수점을 맞추어 더하면 ${dec(av + bv, 2)}');
      if (av == bv) return strQ('$x − $y = ?', '0', '같은 수를 빼면 0');
      final (hx, lx, hv, lv) = av > bv ? (x, y, av, bv) : (y, x, bv, av);
      return strQ('$hx − $lx = ?', dec(hv - lv, 2), '소수점을 맞추어 빼면 ${dec(hv - lv, 2)}');
    }),
    stage('초4-소수덧뺄-02', 'whole', _c, '(자연수) − (소수)', 10, 'E4-DEC-02-W', (r, i) {
      final w = rnd(r, 2, 20), b = rnd(r, 11, w * 100 - 1);
      final bb = b % 10 == 0 ? b + 1 : b;
      return strQ('$w − ${dec(bb, 2)} = ?', dec(w * 100 - bb, 2), '${eulReul(w)} $w.00으로 생각하고 빼면 ${dec(w * 100 - bb, 2)}');
    }),
    ...upperWordStages('초4-소수덧뺄-02', 'E4-DEC-02', (r, i) {
      final a = rnd(r, 101, 999), b = rnd(r, 11, 99) * 10 + (r.nextBool() ? 0 : rnd(r, 1, 9));
      final t = pick(r, const [('주스', 'L'), ('끈', 'm'), ('감자', 'kg'), ('물', 'L')]);
      final add = i % 3 != 2;
      if (add) {
        return WordSpec(
          prompt: '${t.$1} ${dec(a, 2)} ${t.$2}에 ${eulReul('${dec(b, 2)} ${t.$2}')} 더 보탰어요. 모두 몇 ${t.$2}일까요?',
          answer: dec(a + b, 2),
          explanation: '${dec(a, 2)} + ${dec(b, 2)} = ${dec(a + b, 2)}',
          expr: '${dec(a, 2)} + ${dec(b, 2)}',
          wrongExprs: ['${dec(a + b, 2)} − ${dec(b, 2)}', '${dec(a, 2)} − ${dec(b, 2)}'],
          figure: ElemTableFigure(const ['처음', '더한 양', '모두'], [[dec(a, 2), dec(b, 2), '?']]),
          hint: '소수점끼리 맞추어 더해요.',
        );
      }
      final big = a + b;
      return WordSpec(
        prompt: '${t.$1} ${dec(big, 2)} ${t.$2} 중에서 ${eulReul('${dec(b, 2)} ${t.$2}')} 썼어요. 남은 것은 몇 ${t.$2}일까요?',
        answer: dec(a, 2),
        explanation: '${dec(big, 2)} − ${dec(b, 2)} = ${dec(a, 2)}',
        expr: '${dec(big, 2)} − ${dec(b, 2)}',
        wrongExprs: ['${dec(big, 2)} + ${dec(b, 2)}', '${dec(b, 2)} + ${dec(a, 2)}'],
        figure: ElemTableFigure(const ['처음', '쓴 양', '남은 양'], [[dec(big, 2), dec(b, 2), '?']]),
        hint: '남은 양은 빼요.',
      );
    }),
  ],
);

final ElemTree _g4DecApplied = appliedTree(
  id: '초4-소수덧뺄-응용',
  title: '소수의 덧셈과 뺄셈 응용·심화',
  codes: const ['4수01-13', '4수01-14', '4수01-16'],
  summary: '□가 있는 소수 식, 어떤 수, 세 수의 계산, 바르게 계산하기를 풀어요.',
  legacy: const ['add_15', 'sub_15'],
  remember: '소수점끼리 맞추어 계산해요.',
  core: '빈자리에는 0이 있다고 생각해요.',
  typePrefix: 'E4-DECX',
  titles: const ['□ 안의 소수', '어떤 수 구하기', '세 소수의 계산', '바르게 계산하기', '시간 단축 도전'],
  blank: (r, i) {
    final a = rnd(r, 101, 999), b = rnd(r, 11, 999);
    final bb = b % 10 == 0 ? b + 1 : b;
    return strQ('${dec(a, 2)} + □ = ${dec(a + bb, 2)}', dec(bb, 2), '${dec(a + bb, 2)} − ${dec(a, 2)} = ${dec(bb, 2)}');
  },
  reverse: (r, i) {
    final a = rnd(r, 101, 999), b = rnd(r, 11, 99);
    return strQ('어떤 수에서 ${eulReul(dec(b, 1))} 뺐더니 ${iGa(dec(a, 2))} 되었어요. 어떤 수는?',
        dec(a + b * 10, 2), '${dec(a, 2)} + ${dec(b, 1)} = ${dec(a + b * 10, 2)}');
  },
  mix: (r, i) {
    final a = rnd(r, 101, 999), b = rnd(r, 11, 99), c = rnd(r, 11, min(99, (a + b * 10) ~/ 10 - 1));
    return strQ('${dec(a, 2)} + ${dec(b, 1)} − ${dec(c, 1)} = ?', dec(a + b * 10 - c * 10, 2),
        '${dec(a + b * 10, 2)} − ${dec(c, 1)} = ${dec(a + b * 10 - c * 10, 2)}');
  },
  twoStep: (r, i) {
    final x = rnd(r, 101, 999), b = rnd(r, 11, 99) * 10 + rnd(r, 1, 9);
    return strQ('어떤 수에 ${eulReul(dec(b, 2))} 더해야 할 것을 잘못하여 뺐더니 ${iGa(dec(x, 2))} 되었어요. 바르게 계산하면?', dec(x + 2 * b, 2),
        '어떤 수 ${dec(x + b, 2)}, ${dec(x + b, 2)} + ${dec(b, 2)} = ${dec(x + 2 * b, 2)}');
  },
  speed: (r, i) {
    final a = rnd(r, 1, 9), b = rnd(r, 1, 9);
    return strQ('0.$a + 0.$b = ?', dec(a + b, 1), dec(a + b, 1));
  },
  speedSeconds: 5,
);

final ElemUnit unitG4DecAdd = ElemUnit(
  id: 'g4-decadd',
  grade: 4,
  term: 2,
  title: '소수의 덧셈과 뺄셈',
  achievementCodes: const ['4수01-13', '4수01-14', '4수01-16'],
  trees: [_g4DecRead, _g4DecAdd],
  applied: _g4DecApplied,
);

// ─────────────────────────────────────────────────────────────
// 5. 다각형
// ─────────────────────────────────────────────────────────────

const List<String> kPolyNames = ['삼각형', '사각형', '오각형', '육각형', '칠각형', '팔각형', '구각형', '십각형'];

final ElemTree _g4Polygons = conceptTree(
  id: '초4-다각형-01',
  title: '다각형과 정다각형',
  codes: const ['4수03-11'],
  summary: '선분으로만 둘러싸인 도형인 다각형과 정다각형, 대각선을 알아요.',
  legacy: const ['E-GEO-15'],
  intro: introScreen('벌집 한 칸은 변이 몇 개일까요?', figure: const ElemPolyFigure(kHexPts)),
  teach: [
    talk('다각형', '선분으로만 둘러싸인 도형은요?', '다각형이에요. 변의 수에 따라 오각형, 육각형…이라고 해요.', figure: const ElemPolyFigure(kPentPts)),
    talk('정다각형', '변의 길이와 각의 크기가 모두 같으면요?', '정다각형이에요. 정육각형은 여섯 변이 모두 같아요.', figure: const ElemPolyFigure(kHexPts)),
    talk('대각선', '이웃하지 않는 두 꼭짓점을 이은 선분은요?', '대각선이에요. 사각형에는 대각선이 2개 있어요.',
        figure: const ElemPolyFigure(kSquarePts, extra: [((0.2, 0), (0.8, 1)), ((0.8, 0), (0.2, 1))])),
  ],
  core: coreScreen('■각형: 변 ■개, 꼭짓점 ■개', '삼각형에는 대각선이 없어요.'),
  check: checkScreen('변이 8개인 다각형은?', const ['육각형', '칠각형', '팔각형'], 2, '팔각형이에요.'),
  stages: [
    stage('초4-다각형-01', 'compute', _c, '다각형 · 대각선', 9, 'E4-POLY-01-C', (r, i) {
      final n = rnd(r, 3, 10);
      final name = kPolyNames[n - 3];
      final s = rnd(r, 2, 15);
      return switch (i % 4) {
        0 => pickWord(r, '변이 $n개인 다각형의 이름은?', name, kPolyNames, '변이 $n개라서 ${yeyo(name)}.', count: 3),
        1 => numQ('한 변이 ${s}cm인 정$name의 모든 변의 길이의 합은 몇 cm일까요?', s * n, '${times(s, n)} = ${s * n}'),
        2 => numQ('$name의 대각선은 모두 몇 개일까요?', n * (n - 3) ~/ 2, '한 꼭짓점에서 ${n - 3}개씩, ${times(n, n - 3)} ÷ 2 = ${n * (n - 3) ~/ 2}',
            figure: n == 4 ? const ElemPolyFigure(kSquarePts, extra: [((0.2, 0), (0.8, 1)), ((0.8, 0), (0.2, 1))]) : null),
        _ => numQ('모든 변의 길이의 합이 ${s * n}cm인 정$name의 한 변은 몇 cm일까요?', s, '${divide(s * n, n)} = $s'),
      };
    }),
    stage('초4-다각형-01', 'story', _c, '다각형으로 만들고 꾸미기', 29, 'E4-POLY-01-W', (r, i) {
      final n = rnd(r, 4, 10);
      final name = kPolyNames[n - 3];
      final s = rnd(r, 3, 14), t = rnd(r, 2, 7);
      if (i % 3 == 0) {
        final spare = rnd(r, 2, 24);
        return numQ('한 변이 ${s}cm인 정$name 액자 $t개의 테두리를 리본으로 둘러요. 리본이 ${n * s * t + spare}cm 있을 때, 겹치는 부분 없이 두르고 남는 리본은 몇 cm일까요?',
            spare, '한 액자에는 $n × $s = ${n * s}cm가 필요해요. 액자가 $t개이므로 총 ${n * s * t}cm를 전체 리본에서 빼요.');
      }
      if (i % 3 == 1) {
        final used = rnd(r, 0, n - 4);
        return numQ('$name 모양 판의 한 꼭짓점에서 그을 수 있는 대각선을 모두 그리려고 해요. 이미 그 꼭짓점에서 $used개를 그었어요. 더 그을 대각선은 몇 개일까요?',
            n - 3 - used, '한 꼭짓점에선 자기 자신과 양옆의 이웃 두 꼭짓점을 제외해요. 남은 ${n - 3}개 중 이미 그린 $used개를 빼요. 모든 꼭짓점에서 시작하는 문제가 아니에요.');
      }
      return pickWord(r,
          '$name 모양의 표지판을 만들었어요. 변 $n개의 길이는 모두 ${s}cm예요. 이 표지판이 정다각형이라고 판단하려면 무엇을 더 확인해야 할까요?',
          '모든 각의 크기가 같은지',
          const ['모든 각의 크기가 같은지', '모든 꼭짓점이 같은 색인지', '둘레가 1cm 늘었는지', '변과 꼭짓점 수가 같은지'],
          '변의 길이가 모두 같다는 건 이미 확인했어요. 정다각형인지 알려면 각의 크기도 모두 같은지 확인해야 해요. 변과 꼭짓점의 수가 같은 건 보통 다각형에서도 성립해요.',
          count: 4);
    }),
  ],
);

final ElemTree _g4PolyApplied = appliedTree(
  id: '초4-다각형-응용',
  title: '다각형 응용·심화',
  codes: const ['4수03-11', '4수03-12'],
  summary: '정다각형의 변과 각, 대각선의 수, 모양 조각 채우기를 풀어요.',
  legacy: const ['E-GEO-15'],
  remember: '정다각형은 변의 길이와 각의 크기가 모두 같아요.',
  core: '■각형의 대각선 수 = ■ × (■ − 3) ÷ 2',
  typePrefix: 'E4-POLYX',
  titles: const ['□ 안의 수', '거꾸로 생각하기', '정다각형의 각', '모양 조각 채우기', '시간 단축 도전'],
  blank: (r, i) {
    final n = rnd(r, 3, 10), k = rnd(r, 2, 9);
    return numQ('${kPolyNames[n - 3]} $k개의 꼭짓점은 모두 □개', n * k, '한 개에 $n개, ${times(n, k)} = ${n * k}');
  },
  reverse: (r, i) {
    final n = rnd(r, 4, 10);
    // 「대각선이 모두 □개인 다각형」만으로는 가짓수가 7개뿐이라 20·30문항에서 되풀이된다. 대각선 수를 묻는 꼴을 섞는다.
    switch (i % 5) {
      case 1:
        return numQ('${kPolyNames[n - 3]}의 한 꼭짓점에서 그을 수 있는 대각선은 모두 몇 개일까요?', n - 3,
            '자기 자신과 이웃한 두 꼭짓점을 빼면 $n − 3 = ${n - 3}개');
      case 2:
        return numQ('${kPolyNames[n - 3]}의 대각선은 모두 몇 개일까요?', n * (n - 3) ~/ 2,
            '${times(n, n - 3)} ÷ 2 = ${n * (n - 3) ~/ 2}');
      case 3:
        final m = rnd(r, 3, 10);
        return numQ('${kPolyNames[m - 3]}의 모든 각의 크기의 합은 몇 도일까요? (삼각형 ${m - 2}개로 나누어 생각해요)', (m - 2) * 180,
            '삼각형 ${m - 2}개, ${times(m - 2, 180)} = ${(m - 2) * 180}°');
      case 4:
        return numQ('꼭짓점이 $n개인 다각형의 대각선은 모두 몇 개일까요?', n * (n - 3) ~/ 2,
            '${times(n, n - 3)} ÷ 2 = ${n * (n - 3) ~/ 2}');
    }
    return pickWord(r, '대각선이 모두 ${n * (n - 3) ~/ 2}개인 다각형은?', kPolyNames[n - 3], kPolyNames.sublist(1),
        '${times(n, n - 3)} ÷ 2 = ${n * (n - 3) ~/ 2}이라서 ${yeyo(kPolyNames[n - 3])}.');
  },
  mix: (r, i) {
    if (i % 3 == 2) {
      final n1 = rnd(r, 3, 6), n2 = rnd(r, 3, 10), k = rnd(r, 1, 5);
      final n2b = n2 == n1 ? n2 + 1 : n2;
      return numQ('한 변이 ${n1 * k}cm인 정${kPolyNames[n2b - 3]}과 둘레가 같은 정${kPolyNames[n1 - 3]}의 한 변은 몇 cm일까요?', n2b * k,
          '둘레 ${times(n1 * k, n2b)} = ${n1 * n2b * k}, ${divide(n1 * n2b * k, n1)} = ${n2b * k}');
    }
    final (n, deg) = pick(r, const [(3, 60), (4, 90), (5, 108), (6, 120), (8, 135), (10, 144)]);
    final name = kPolyNames[n - 3];
    return i.isEven
        ? numQ('정$name의 모든 각의 크기의 합은 ${n * deg}°예요. 한 각은 몇 도일까요?', deg, '${divide(n * deg, n)} = $deg')
        : numQ('정$name의 한 각이 $deg°예요. 모든 각의 크기의 합은 몇 도일까요?', n * deg, '${times(deg, n)} = ${n * deg}');
  },
  twoStep: (r, i) {
    final (piece, need) = pick(r, const [('정삼각형', 6), ('마름모(정삼각형 2개)', 3), ('사다리꼴(정삼각형 3개)', 2)]);
    final k = rnd(r, 2, 30);
    return numQ('정육각형 하나를 $piece 모양 조각 $need개로 채울 수 있어요. 정육각형 $k개를 채우려면 조각이 몇 개 필요할까요?', need * k,
        '${times(need, k)} = ${need * k}', figure: const ElemPolyFigure(kHexPts));
  },
  speed: (r, i) {
    final n = rnd(r, 3, 10), s = rnd(r, 2, 12);
    return numQ('한 변 ${s}cm 정${kPolyNames[n - 3]}의 둘레 □cm', s * n, '${times(s, n)} = ${s * n}');
  },
  speedSeconds: 4,
);

final ElemUnit unitG4Poly = ElemUnit(
  id: 'g4-poly',
  grade: 4,
  term: 2,
  title: '다각형',
  achievementCodes: const ['4수03-11', '4수03-12'],
  trees: [_g4Polygons],
  applied: _g4PolyApplied,
);

// ─────────────────────────────────────────────────────────────
// 6. 꺾은선그래프
// ─────────────────────────────────────────────────────────────

const List<String> kHours = ['9시', '10시', '11시', '12시', '1시', '2시'];
const List<String> kMonths = ['3월', '4월', '5월', '6월', '7월', '8월'];

(List<String>, List<int>, int, String) _lineData(Random r) {
  final step = pick(r, const [1, 2, 5, 10]);
  final count = rnd(r, 4, 6);
  final monthly = r.nextBool();
  final labels = (monthly ? kMonths : kHours).sublist(0, count);
  final values = <int>[];
  var v = rnd(r, 2, 8) * step;
  for (var k = 0; k < count; k++) {
    values.add(v);
    var nv = v + rnd(r, -3, 4) * step;
    while (nv < step || values.contains(nv) && k < count - 1) {
      nv += step;
    }
    v = nv;
  }
  return (labels, values, step, monthly ? 'cm' : '°C');
}

final ElemTree _g4LineGraph = conceptTree(
  id: '초4-꺾은선-01',
  title: '꺾은선그래프',
  codes: const ['4수04-02', '4수04-03'],
  summary: '시간에 따른 변화를 점과 선으로 나타낸 꺾은선그래프를 읽고 그려요.',
  legacy: const ['E-DATA-04'],
  intro: introScreen('하루 동안 기온이 어떻게 변했는지 한눈에 보려면?',
      figure: const ElemLineGraphFigure(['9시', '10시', '11시', '12시', '1시'], [12, 14, 17, 19, 18], unit: '°C')),
  teach: [
    talk('꺾은선그래프', '점을 선분으로 이은 그래프는요?', '꺾은선그래프예요. 시간에 따른 변화를 알아보기 좋아요.',
        figure: const ElemLineGraphFigure(['3월', '4월', '5월', '6월'], [4, 8, 14, 22], step: 2, unit: 'cm')),
    talk('기울기', '선이 가장 많이 기울어진 곳은요?', '시간 간격이 같으면 더 가파른 구간에서 더 많이 변했어요. 간격이 다르면 구간 양끝의 값 차를 비교해요.'),
    talk('물결선', '필요 없는 아랫부분은요?', '물결선으로 줄여서 변화가 잘 보이게 해요.'),
  ],
  core: coreScreen('눈금 한 칸의 크기를 먼저 읽어요.', '막대그래프는 양 비교, 꺾은선그래프는 변화'),
  check: checkScreen('하루 기온 변화를 나타내기 좋은 그래프는?', const ['막대그래프', '꺾은선그래프', '그림그래프'], 1, '변화는 꺾은선그래프로 나타내요.'),
  stages: [
    stage('초4-꺾은선-01', 'compute', _c, '꺾은선그래프 읽기', 12, 'E4-LINE-01-C', (r, i) {
      final (labels, values, step, unit) = _lineData(r);
      final fig = ElemLineGraphFigure(labels, values, step: step, unit: unit);
      final k = r.nextInt(labels.length);
      final k2 = (k + 1 + r.nextInt(labels.length - 1)) % labels.length;
      final hi = values.reduce(max), lo = values.reduce(min);
      return switch (i % 4) {
        0 => numQ('${labels[k]}의 값은 몇 $unit일까요?', values[k], '${labels[k]}의 점을 읽으면 ${values[k]}$unit', figure: fig),
        1 => numQ('가장 높을 때와 가장 낮을 때의 차는 몇 $unit일까요?', hi - lo, '$hi − $lo = ${hi - lo}', figure: fig),
        2 => () {
            final a = min(k, k2), b = max(k, k2);
            final d = (values[b] - values[a]).abs();
            return numQ('${waGwa(labels[a])} ${labels[b]}의 값의 차는 몇 $unit일까요?', d,
                '${max(values[a], values[b])} − ${min(values[a], values[b])} = $d', figure: fig);
          }(),
        _ => numQ('세로 눈금 한 칸은 몇 $unit일까요?', step, '세로 눈금 다섯 칸마다 굵은 선이 ${5 * step}$unit라서 한 칸은 $step$unit', figure: fig),
      };
    }),
    stage('초4-꺾은선-01', 'story', _c, '그래프로 상황 판단하기', 35, 'E4-LINE-01-W', (r, i) {
      final start = rnd(r, 12, 26);
      final rise = rnd(r, 2, 9);
      final drop = rnd(r, 1, 8);
      final lastRise = rnd(r, 1, 6);
      final middle = start + rise - drop;
      final end = middle + lastRise;
      final fig = ElemLineGraphFigure(
        const ['9시', '10시', '11시', '12시'],
        [start, start + rise, middle, end],
        unit: '°C',
      );
      return switch (i % 3) {
        0 => numQ(
          '과학실은 기온이 내려간 시간에만 창문을 열었어요. 창문을 연 구간에서 기온은 몇 °C 내려갔나요?',
          drop,
          '내려가는 선은 10시부터 11시까지 하나예요. 10시의 ${start + rise}°C에서 11시의 $middle°C를 빼면 $drop°C예요. 가장 높은 점과 가장 낮은 점의 차를 구하는 문제가 아니에요.',
          figure: fig,
        ),
        1 => numQ(
          '호롱이는 9시부터 12시까지 기온이 올라간 양만 더해서 기록했어요. 올라간 양의 합은 몇 °C인가요?',
          rise + lastRise,
          '9시→10시에 $rise°C, 11시→12시에 $lastRise°C 올라갔어요. 둘을 더하면 ${rise + lastRise}°C예요. 처음과 마지막만 비교하면 중간에 내려간 양까지 섞여요.',
          figure: fig,
        ),
        _ => () {
          final target = end + rnd(r, 1, 7);
          return numQ(
            '호롱이는 12시 기온이 $target°C가 되면 화분을 그늘로 옮기기로 했어요. 실제 12시 기온보다 몇 °C 더 올라야 할까요?',
            target - end,
            '12시 점의 높이가 $end°C예요. 목표 $target°C에서 현재 $end°C를 빼야 부족한 양 ${target - end}°C를 알 수 있어요.',
            figure: fig,
          );
        }(),
      };
    }),
  ],
);

final ElemTree _g4LineApplied = appliedTree(
  id: '초4-꺾은선-응용',
  title: '꺾은선그래프 응용·심화',
  codes: const ['4수04-02', '4수04-03'],
  summary: '변화가 가장 큰 때, 중간값 예상, 두 그래프 비교를 풀어요.',
  legacy: const ['E-DATA-04'],
  remember: '선이 많이 기울수록 변화가 커요.',
  core: '사이 값은 두 점의 가운데쯤으로 예상해요.',
  typePrefix: 'E4-LINEX',
  titles: const ['□ 안의 값', '거꾸로 생각하기', '변화가 가장 큰 때', '중간값 예상', '시간 단축 도전'],
  blank: (r, i) {
    final (labels, values, step, unit) = _lineData(r);
    final k = r.nextInt(labels.length);
    return numQ('그래프에서 ${labels[k]}의 값은 □$unit', values[k], '${values[k]}$unit',
        figure: ElemLineGraphFigure(labels, values, step: step, unit: unit));
  },
  reverse: (r, i) {
    final (labels, values, _, unit) = _lineData(r);
    final first = values.first, last = values.last;
    final diff = (last - first).abs();
    if (diff == 0) {
      return numQ('${labels.first}에 $first$unit였고 ${labels.last}에도 같았어요. ${labels.last}의 값은?', last, '변화가 없으니 $last$unit');
    }
    final up = last > first;
    return numQ('${labels.first}에 $first$unit였고, ${labels.last}에는 그보다 $diff$unit ${up ? '높았어요' : '낮았어요'}. ${labels.last}의 값은 몇 $unit일까요?',
        last, up ? '$first + $diff = $last' : '$first − $diff = $last');
  },
  mix: (r, i) {
    final (labels, values, step, unit) = _lineData(r);
    var best = 0;
    for (var k = 1; k < values.length - 1; k++) {
      if ((values[k + 1] - values[k]).abs() > (values[best + 1] - values[best]).abs()) best = k;
    }
    final d = (values[best + 1] - values[best]).abs();
    return numQ('바로 이웃한 두 때 사이에서 변화가 가장 큰 곳의 변화량은 몇 $unit일까요?', d, '${labels[best]} → ${labels[best + 1]}: $d$unit',
        figure: ElemLineGraphFigure(labels, values, step: step, unit: unit));
  },
  twoStep: (r, i) {
    final a = rnd(r, 5, 20) * 2, gap = rnd(r, 1, 8) * 2;
    final b = r.nextBool() ? a + gap : a - gap + (a - gap > 0 ? 0 : 2 * gap);
    return numQ('10시에 $a°C, 11시에 $b°C였어요. 두 시각 사이에 기온이 일정한 빠르기로 변했다고 가정하면, 10시 30분의 기온은 몇 °C일까요?', (a + b) ~/ 2,
        '시간의 한가운데이고 일정한 빠르기로 변한다고 가정했으므로 ($a + $b) ÷ 2 = ${(a + b) ~/ 2}°C예요. 두 시각의 기온을 실제로 측정한 값만으로는 10시 30분의 정확한 기온을 알 수 없어요.', figure: ElemLineGraphFigure(const ['10시', '11시'], [a, b], step: 2, unit: '°C'));
  },
  speed: (r, i) {
    final a = rnd(r, 5, 40), b = rnd(r, 5, 40);
    return numQ('$a에서 ${euro(b)} 변했어요. 변화량은 □', (a - b).abs(), '${max(a, b)} − ${min(a, b)} = ${(a - b).abs()}');
  },
  speedSeconds: 5,
);

final ElemUnit unitG4LineGraph = ElemUnit(
  id: 'g4-linegraph',
  grade: 4,
  term: 2,
  title: '꺾은선그래프',
  achievementCodes: const ['4수04-02', '4수04-03'],
  trees: [_g4LineGraph],
  applied: _g4LineApplied,
);
