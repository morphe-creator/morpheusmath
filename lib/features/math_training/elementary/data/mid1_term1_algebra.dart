/// 중1 1학기 — 문자와 식, 일차방정식, 좌표평면과 그래프 (중1 과정 grade 7, 이어서).
///
/// 개념 화면은 docs/elementary_concepts/m1-letter·m1-equation·m1-coord.md 에서 읽고
/// 연습 단계만 여기서 만든다. 소인수분해·정수와 유리수는 [mid1_term1.dart].
/// 성취기준 코드는 교육부 고시 제2022-33호 [별책 8] 수학과 교육과정에 맞춰 적었다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid1_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = ElemStageKind.compute;

// ───────────────────────── 도구 ─────────────────────────

/// ax + b 꼴 식(x). 계수 1 은 생략, 상수항 0 은 생략.
String midLin(int a, int b) {
  final x = a == 1 ? 'x' : (a == -1 ? '−x' : '${midMn(a)}x');
  if (b == 0) return x;
  return b > 0 ? '$x + $b' : '$x − ${-b}';
}

/// 0 이 아닌 −[hi]~[hi] 정수.
int _nz(Random r, int hi, {int lo = 1}) => rnd(r, lo, hi) * midSign(r);

/// 괄호 붙인 수: 음수만 (−2).
String _p(int v) => v < 0 ? '(−${-v})' : '$v';

int _quad(int x, int y) => x > 0 ? (y > 0 ? 1 : 4) : (y > 0 ? 2 : 3);

// ───────────────────────── 3. 문자와 식 ─────────────────────────

final ElemTree _m1Letter1 = manuscriptTree(
  id: '중1-문식-01',
  title: '문자의 사용과 식의 값',
  codes: const ['9수02-01'],
  summary: '바뀌는 수를 문자로 써요. 곱셈에서 ×는 생략하고, 나눗셈은 나누는 수를 분모에 둔 분수로 나타내요. x ÷ 3 = {x/3}이에요. 문자에 수를 넣어 식의 값을 구해요.',
  legacy: const ['M-MONO-01', 'M-MONO-07'],
  stages: [
    stage('중1-문식-01', 'compute', _c, '문자식 · 식의 값', 10, 'M1-LET-01-C', (r, i) {
      switch (i % 4) {
        case 0:
          final k = _nz(r, 6), a = rnd(r, 2, 9), b = _nz(r, 9);
          return intQ('x = ${midMn(k)}일 때 ${midLin(a, b)}의 값은?', a * k + b,
              'x 자리에 ${_p(k)}를 넣어요: $a × ${_p(k)} ${b < 0 ? '−' : '+'} ${b.abs()} = ${midMn(a * k + b)}');
        case 1:
          final l = const ['x', 'y', 'a', 'b'][r.nextInt(4)];
          final a = rnd(r, 2, 9);
          return midChoiceQ(r, '곱 $a × $l에서 곱셈 기호를 빼고, 수를 문자 앞에 쓰는 약속에 맞게 나타낸 것은?', '$a$l', ['$l$a', '$a + $l'],
              '수를 문자 앞에 써요: $a × $l = $a$l');
        case 2:
          final m = rnd(r, 2, 9), q = _nz(r, 9);
          return intQ('x = ${midMn(m * q)}일 때 {x/$m}의 값은?', q, '${midMn(m * q)} ÷ $m = ${midMn(q)}');
        default:
          final a = rnd(r, 2, 9), b = rnd(r, 1, 9);
          final right = midLin(a, b);
          final wrong = [midLin(a, -b), midLin(-a, b), '${a}x × $b'].where((s) => s != right).toList();
          return midChoiceQ(r, '어떤 수를 x라 할 때, 어떤 수의 $a배에 ${eulReul(b)} 더한 식은?', right, wrong,
              '어떤 수의 $a배는 ${a}x, 거기에 ${eulReul(b)} 더하면 ${yeyo(right)}.');
      }
    }),
  ],
);

final ElemTree _m1Letter2 = manuscriptTree(
  id: '중1-문식-02',
  title: '일차식과 동류항',
  codes: const ['9수02-01'],
  summary: '항·계수·차수를 알고, 문자와 차수가 같은 동류항끼리 계수를 더해 정리해요.',
  legacy: const ['M-POLY-01', 'M-POLY-02'],
  stages: [
    stage('중1-문식-02', 'compute', _c, '계수 · 동류항 정리', 10, 'M1-LET-02-C', (r, i) {
      switch (i % 3) {
        case 0:
          final a = _nz(r, 9), b = _nz(r, 9);
          return intQ('${midLin(a, b)}에서 x의 계수는?', a, '${midLin(a, 0)}의 계수는 ${midMn(a)}이에요.');
        case 1:
          final a = _nz(r, 9), c = _nz(r, 9), b = _nz(r, 9), d = _nz(r, 9);
          if (r.nextBool() && a + c != 0) {
            return intQ('(${midLin(a, b)}) + (${midLin(c, d)})을 정리했을 때 x의 계수는?', a + c,
                '동류항의 계수를 더해요: ${midMn(a)} + ${_p(c)} = ${midMn(a + c)}');
          }
          return intQ('(${midLin(a, b)}) + (${midLin(c, d)})을 정리했을 때 상수항은?', b + d,
              '상수항끼리 더해요: ${midMn(b)} + ${_p(d)} = ${midMn(b + d)}');
        default:
          final m = rnd(r, 2, 9), k = _nz(r, 9, lo: 2);
          final wrong = ['${midMn(k)}y', '${midMn(k)}x^{2}', midMn(k), '${midMn(k)}xy'];
          return midChoiceQ(r, '${m}x와 동류항인 것은?', '${midMn(k)}x', wrong, '문자와 차수가 같으면 동류항이에요. 계수는 달라도 돼요.');
      }
    }),
  ],
);

final ElemTree _m1Letter3 = manuscriptTree(
  id: '중1-문식-03',
  title: '일차식의 덧셈과 뺄셈',
  codes: const ['9수02-01', '9수02-02'],
  summary: '괄호 앞이 −이면 모든 부호가 바뀌고, 수를 곱할 때는 괄호 안 모든 항에 곱해요.',
  legacy: const ['M-POLY-03', 'M-POLY-04', 'M-POLY-05', 'M-POLY-07', 'M-POLY-08', 'M-POLY-09'],
  stages: [
    stage('중1-문식-03', 'compute', _c, '일차식의 덧셈 · 뺄셈', 14, 'M1-LET-03-C', (r, i) {
      final a = _nz(r, 9), b = _nz(r, 9), d = _nz(r, 9);
      var c = _nz(r, 9);
      while (c == a) {
        c = _nz(r, 9);
      }
      switch (i % 4) {
        case 0:
          return intQ('(${midLin(a, b)}) − (${midLin(c, d)})에서 상수항은?', b - d,
              '괄호 앞 −로 부호가 바뀌어요: ${midMn(b)} + ${_p(-d)} = ${midMn(b - d)}');
        case 1:
          final m = _nz(r, 9, lo: 2);
          return intQ('${midMn(m)}(${midLin(a, b)})을 전개했을 때 상수항은?', m * b,
              '괄호 안 모든 항에 곱해요: ${_p(m)} × ${_p(b)} = ${midMn(m * b)}');
        case 2:
          return intQ('(${midLin(a, b)}) − (${midLin(c, d)})을 정리했을 때 x의 계수는?', a - c,
              '${midMn(a)} − ${_p(c)} = ${midMn(a - c)}');
        default:
          final right = midLin(a - c, b - d);
          final wrong = [midLin(a + c, b - d), midLin(a - c, b + d), midLin(a + c, b + d)].where((s) => s != right).toList();
          return midChoiceQ(r, '(${midLin(a, b)}) − (${midLin(c, d)})을 정리한 식은?', right, wrong,
              '동류항끼리 정리하면 $right이에요.');
      }
    }),
  ],
);

final ElemTree _m1LetterApplied = appliedTree(
  id: '중1-문식-응용',
  title: '문자와 식 응용·심화',
  codes: const ['9수02-01', '9수02-02'],
  summary: '식의 값에서 거꾸로 문자의 값을 찾고, 괄호가 겹친 일차식을 정리해요.',
  legacy: const ['M-POLY-06'],
  remember: '동류항끼리 계수를 더한다',
  core: '괄호 앞이 −이면 괄호 안의 모든 부호가 바뀐다',
  typePrefix: 'M1-LETX',
  titles: const ['□ 안의 수', '거꾸로 생각하기', '괄호가 둘인 식', '분배법칙과 정리', '시간 단축 도전'],
  blank: (r, i) {
    final a = rnd(r, 2, 9), k = _nz(r, 8), b = _nz(r, 9);
    return intQ('x에 □를 넣었더니 ${midLin(a, b)}의 값이 ${iGa(midMn(a * k + b))} 되었어요. □에 알맞은 수는?', k,
        '$a × □ ${b < 0 ? '−' : '+'} ${b.abs()} = ${midMn(a * k + b)}');
  },
  reverse: (r, i) {
    final a = _nz(r, 9), b = _nz(r, 9), c = _nz(r, 9), d = _nz(r, 9);
    return intQ('${midLin(a, b)}에 일차식 A를 더했더니 ${iGa(midLin(c, d))} 되었어요. A의 상수항은?', d - b,
        'A = (${midLin(c, d)}) − (${midLin(a, b)})의 상수항: ${midMn(d)} − ${_p(b)} = ${midMn(d - b)}');
  },
  mix: (r, i) {
    final a = _nz(r, 6), b = _nz(r, 9), c = _nz(r, 6), d = _nz(r, 9);
    final m = rnd(r, 2, 5), n = rnd(r, 2, 5);
    return intQ('$m(${midLin(a, b)}) − $n(${midLin(c, d)})${hasBatchim(midLin(c, d)) ? '을' : '를'} 정리했을 때 상수항은?', m * b - n * d,
        '$m × ${_p(b)} − $n × ${_p(d)} = ${midMn(m * b - n * d)}');
  },
  twoStep: (r, i) {
    final a = _nz(r, 6), b = _nz(r, 9), c = _nz(r, 6), d = _nz(r, 9);
    final m = rnd(r, 2, 5), n = _nz(r, 5, lo: 2);
    return intQ('$m(${midLin(a, b)}) ${n < 0 ? '−' : '+'} ${n.abs()}(${midLin(c, d)})을 정리했을 때 x의 계수는?', m * a + n * c,
        '$m × ${_p(a)} ${n < 0 ? '−' : '+'} ${n.abs()} × ${_p(c)} = ${midMn(m * a + n * c)}');
  },
  speed: (r, i) {
    final a = _nz(r, 9), b = _nz(r, 9), k = _nz(r, 5);
    return intQ('x = ${midMn(k)}일 때 ${midLin(a, b)}의 값은?', a * k + b,
        '${_p(a)} × ${_p(k)} + ${_p(b)} = ${midMn(a * k + b)}');
  },
  speedSeconds: 7,
);

final ElemUnit unitM1Letter = ElemUnit(
  id: 'm1-letter',
  grade: 7,
  term: 1,
  title: '문자와 식',
  achievementCodes: const ['9수02-01', '9수02-02'],
  trees: [_m1Letter1, _m1Letter2, _m1Letter3],
  applied: _m1LetterApplied,
);

// ───────────────────────── 4. 일차방정식 ─────────────────────────

/// 해가 [x] 인 ax + b = c 를 만든다.
(int, int, int) _lin1(Random r, int x) {
  final a = _nz(r, 9, lo: 2), b = _nz(r, 12);
  return (a, b, a * x + b);
}

final ElemTree _m1Eq1 = manuscriptTree(
  id: '중1-일방-01',
  title: '등식과 등식의 성질',
  codes: const ['9수02-03'],
  summary: '해는 방정식을 참으로 만드는 값이에요. 양변에 같은 수를 더하거나 빼면 해가 그대로예요. 양변을 같은 수로 곱하거나 나눌 때 해가 유지되려면 그 수가 0이 아니어야 해요.',
  legacy: const ['M-EQ-01', 'M-EQ-12'],
  stages: [
    stage('중1-일방-01', 'compute', _c, '등식의 성질 · 해 확인', 10, 'M1-EQ-01-C', (r, i) {
      switch (i % 4) {
        case 0:
          final x = _nz(r, 12), a = _nz(r, 12);
          final result = midMn(x);
          final rhs = midMn(x + a);
          final explanation = a < 0
              ? '양변에 ${eulReul(-a)} 더하면 x = $rhs + ${-a} = ${yeyo(result)}.'
              : '양변에서 ${eulReul(a)} 빼면 x = $rhs − $a = ${yeyo(result)}.';
          return intQ('${midLin(1, a)} = ${rhs}의 해는?', x, explanation);
        case 1:
          final x = _nz(r, 9), a = _nz(r, 9, lo: 2);
          return intQ('${midLin(a, 0)} = ${midMn(a * x)}의 해는?', x, '양변을 ${euro(midMn(a))} 나눠요: x = ${_p(a * x)} ÷ ${_p(a)} = ${midMn(x)}');
        case 2:
          final k = _nz(r, 6);
          final (a, b, c) = _lin1(r, _nz(r, 6));
          final lhs = a * k + b;
          final tried = eunNeun(midMn(k));
          final verdict = lhs == c ? '대입한 $tried 이 방정식의 해예요.' : '대입한 $tried 이 방정식의 해가 아니에요.';
          return intQ('${midLin(a, b)} = ${midMn(c)}에서 x = ${midMn(k)}일 때, 왼쪽 식의 값은?', lhs,
              '좌변: ${_p(a)} × ${_p(k)} ${b < 0 ? '−' : '+'} ${b.abs()} = ${midMn(lhs)}. 우변은 ${yeyo(midMn(c))}. $verdict');
        default:
          final x = _nz(r, 6);
          final yes = r.nextBool();
          final k = yes ? x : x + (r.nextBool() ? 1 : -1) * rnd(r, 1, 3);
          final (a, b, c) = _lin1(r, x);
          return choiceQ(r, 'x = ${midMn(k)}는 ${midLin(a, b)} = ${midMn(c)}의 해일까요?', yes ? '예' : '아니요', [yes ? '아니요' : '예'],
              '왼쪽 값 ${midMn(a * k + b)}, 오른쪽 값 ${midMn(c)}. ${yes ? '같으니 해예요.' : '다르니 해가 아니에요.'}', count: 2);
      }
    }),
  ],
);

final ElemTree _m1Eq2 = manuscriptTree(
  id: '중1-일방-02',
  title: '일차방정식의 풀이',
  codes: const ['9수02-03'],
  summary: '이항으로 x항과 상수항을 모아 ax = b 꼴로 만들고 양변을 계수로 나눠요. 괄호는 분배법칙으로 풀어요.',
  legacy: const ['M-EQ-02', 'M-EQ-03', 'M-EQ-04', 'M-EQ-11'],
  stages: [
    stage('중1-일방-02', 'compute', _c, '일차방정식 풀기', 14, 'M1-EQ-02-C', (r, i) {
      switch (i % 4) {
        case 0:
          final x = _nz(r, 9);
          final (a, b, c) = _lin1(r, x);
          return intQ('${midLin(a, b)} = ${midMn(c)}의 해는?', x, '${midMn(c)}에서 ${midMn(b)}을 이항하고 ${midMn(a)}으로 나눠요.');
        case 1:
          final x = _nz(r, 9), a = _nz(r, 9), b = _nz(r, 12);
          var c = _nz(r, 9);
          while (c == a) {
            c = _nz(r, 9);
          }
          final d = (a - c) * x + b;
          return intQ('${midLin(a, b)} = ${midLin(c, d)}의 해는?', x,
              'x항을 왼쪽, 상수항을 오른쪽으로: ${midMn(a - c)}x = ${midMn(d - b)}, x = ${midMn(x)}');
        case 2:
          final x = _nz(r, 9), m = _nz(r, 6, lo: 2), b = _nz(r, 9);
          return intQ('${midMn(m)}(${midLin(1, b)}) = ${midMn(m * (x + b))}의 해는?', x,
              '괄호를 풀면 ${midLin(m, m * b)} = ${midMn(m * (x + b))}, x = ${midMn(x)}');
        default:
          final den = rnd(r, 2, 6), k = _nz(r, 6, lo: 1), b = _nz(r, 9);
          final x = den * k;
          final c = k + b;
          final left = b == 0 ? '{1/$den}x' : '{1/$den}x ${b > 0 ? '+' : '−'} ${b.abs()}';
          return intQ('$left = ${midMn(c)}의 해는?', x,
              '양변에 $den을 곱하면 x ${b > 0 ? '+' : '−'} ${b.abs() * den} = ${midMn(c * den)}, x = ${midMn(x)}');
      }
    }),
  ],
);

final ElemTree _m1Eq3 = manuscriptTree(
  id: '중1-일방-03',
  title: '일차방정식의 활용',
  codes: const ['9수02-04'],
  summary: '구하려는 값을 x로 놓고 문제의 말을 식으로 옮겨 풀어요. 구한 값이 문제 조건에 맞는지 확인해요.',
  legacy: const ['M-EQ-13', 'M-EQ-15'],
  stages: [
    stage('중1-일방-03', 'compute', _c, '식 세워 풀기', 12, 'M1-EQ-03-C', (r, i) {
      switch (i % 5) {
        case 0:
          final a = rnd(r, 2, 9), x = rnd(r, 2, 12), b = rnd(r, 1, a * x - 1 > 12 ? 12 : a * x - 1);
          return numQ('어떤 수의 $a배에서 ${eulReul(b)} 빼면 ${yeyo('${a * x - b}')}. 어떤 수는?', x, '${a}x − $b = ${a * x - b}, ${a}x = ${a * x}, x = $x');
        case 1:
          final m = rnd(r, 3, 30);
          return numQ('연속하는 세 자연수의 합이 ${3 * m}이에요. 가장 큰 수는?', m + 1, '가운데 수를 x로 놓으면 3x = ${3 * m}, x = $m. 가장 큰 수는 ${m + 1}');
        case 2:
          final n = rnd(r, 2, 30);
          return numQ('연속하는 두 짝수의 합이 ${4 * n + 2}예요. 작은 수는?', 2 * n, '작은 수를 x로 놓으면 x + (x + 2) = ${4 * n + 2}, x = ${2 * n}');
        case 3:
          final son = rnd(r, 8, 16), extra = rnd(r, 2, 10), dad = 2 * son + extra;
          return numQ('지금은 아들이 $son살, 아버지가 $dad살이에요. 몇 년 뒤에 아버지의 나이가 아들 나이의 2배가 될까요?', extra,
              'x년 뒤: $dad + x = 2($son + x), $dad + x = ${2 * son} + 2x, x = $extra');
        default:
          var a = 0, b = 0, x = 0, tMin = 0;
          for (var k = 0; k < 40; k++) {
            a = rnd(r, 2, 8);
            b = a + rnd(r, 2, 6);
            x = rnd(r, 2, 24);
            final num = 60 * x * (b - a);
            if (num % (a * b) == 0) {
              tMin = num ~/ (a * b);
              if (tMin >= 5 && tMin <= 90) break;
            }
          }
          if (tMin < 5) { a = 4; b = 6; x = 6; tMin = 30; }
          return numQ('집에서 학교까지 시속 ${a}km로 가면 시속 ${b}km로 갈 때보다 $tMin분 더 걸려요. 집과 학교 사이 거리는 몇 km일까요?', x,
              'x/$a − x/$b = $tMin/60, x = $x');
      }
    }),
    ...upperWordStages('중1-일방-03', 'M1-EQ-03', (r, i) {
      final x = rnd(r, 2, 12);
      switch (i % 4) {
        case 0:
          final a = rnd(r, 2, 9), b = rnd(r, 1, a * x - 1 > 15 ? 15 : a * x - 1);
          return WordSpec(
            prompt: '어떤 수의 $a배에서 ${eulReul(b)} 빼면 ${iGa(a * x - b)} 돼요. 어떤 수는 얼마일까요?',
            answer: '$x',
            explanation: '${a}x − $b = ${a * x - b}',
            expr: '${a}x − $b = ${a * x - b}',
            wrongExprs: ['${a}x + $b = ${a * x - b}', '$a(x − $b) = ${a * x - b}', '$a + x − $b = ${a * x - b}'],
            hint: '어떤 수를 x로 놓고, $a배는 ${a}x로 써요.',
          );
        case 1:
          final p = rnd(r, 2, 9) * 100, q = rnd(r, 2, 9) * 100;
          return WordSpec(
            prompt: '연필 한 자루는 $p원, 지우개 1개는 $q원이에요. 연필 x자루와 지우개 1개를 사고 ${p * x + q}원을 냈어요. 연필은 몇 자루일까요?',
            answer: '$x',
            explanation: '${p}x + $q = ${p * x + q}',
            expr: '${p}x + $q = ${p * x + q}',
            wrongExprs: ['${q}x + $p = ${p * x + q}', '${p}x − $q = ${p * x + q}', '$p(x + $q) = ${p * x + q}'],
            hint: '연필 값은 ${p}x원이고, 거기에 지우개 값을 더해요.',
          );
        case 2:
          final son = rnd(r, 8, 16), extra = rnd(r, 2, 10), dad = 2 * son + extra;
          return WordSpec(
            prompt: '지금은 아들이 $son살, 아버지가 $dad살이에요. 몇 년 뒤에 아버지의 나이가 아들 나이의 2배가 될까요?',
            answer: '$extra',
            explanation: '$dad + x = 2($son + x), x = $extra',
            expr: '$dad + x = 2($son + x)',
            wrongExprs: ['$dad + x = 2$son + x', '$son + x = 2($dad + x)', '$dad − x = 2($son + x)'],
            hint: 'x년 뒤 나이를 각각 쓰고, 아버지가 아들의 2배라고 식으로 옮겨요.',
          );
        default:
          var a = 4, b = 6, dist = 6, tMin = 30;
          for (var k = 0; k < 40; k++) {
            a = rnd(r, 2, 8);
            b = a + rnd(r, 2, 6);
            dist = rnd(r, 2, 24);
            final num = 60 * dist * (b - a);
            if (num % (a * b) == 0) {
              tMin = num ~/ (a * b);
              if (tMin >= 5 && tMin <= 90) break;
            }
          }
          if (tMin < 5) { a = 4; b = 6; dist = 6; tMin = 30; }
          return WordSpec(
            prompt: '집에서 학교까지 시속 ${a}km로 가면 시속 ${b}km로 갈 때보다 $tMin분 더 걸려요. 거리는 몇 km일까요?',
            answer: '$dist',
            explanation: 'x/$a − x/$b = $tMin/60, x = $dist',
            expr: 'x/$a − x/$b = $tMin/60',
            wrongExprs: ['x/$b − x/$a = $tMin/60', 'x × $a − x × $b = $tMin', 'x/$a + x/$b = $tMin/60'],
            hint: '시간 = 거리 ÷ 속력이에요. 두 시간의 차가 $tMin분이에요.',
          );
      }
    }, picture: false),
  ],
);

final ElemTree _m1EqApplied = appliedTree(
  id: '중1-일방-응용',
  title: '일차방정식 응용·심화',
  codes: const ['9수02-03', '9수02-04'],
  summary: '식 속 빈칸을 거꾸로 찾고, 양변에 x가 있거나 괄호가 겹친 방정식을 풀어요.',
  legacy: const ['M-EQ-05', 'M-EQ-06'],
  remember: '이항하면 부호가 바뀐다',
  core: '양변에 같은 수를 곱하거나 같은 수(0 제외)로 나누어도 등식이 성립한다',
  typePrefix: 'M1-EQX',
  titles: const ['□ 안의 수', '거꾸로 풀기', '양변에 x가 있는 식', '괄호가 있는 방정식', '시간 단축 도전'],
  blank: (r, i) {
    final a = _nz(r, 9, lo: 2), k = _nz(r, 6), b = _nz(r, 12);
    return intQ('${midLin(a, 0)} + □ = ${midMn(a * k + b)}의 해가 x = ${midMn(k)}일 때 □에 알맞은 수는?', b,
        '$a × ${_p(k)} + □ = ${midMn(a * k + b)}');
  },
  reverse: (r, i) {
    final x = _nz(r, 9), a = rnd(r, 2, 9), b = rnd(r, 1, 12);
    return intQ('어떤 수의 $a배에 ${eulReul(b)} 더하면 ${iGa(midMn(a * x + b))} 돼요. 어떤 수는?', x, '${a}x + $b = ${midMn(a * x + b)}');
  },
  mix: (r, i) {
    final x = _nz(r, 9), a = _nz(r, 9), b = _nz(r, 12);
    var c = _nz(r, 9);
    while (c == a) {
      c = _nz(r, 9);
    }
    return intQ('${midLin(a, b)} = ${midLin(c, (a - c) * x + b)}의 해는?', x, '${midMn(a - c)}x = ${midMn((a - c) * x)}');
  },
  twoStep: (r, i) {
    final x = _nz(r, 9), m = rnd(r, 3, 6), n = rnd(r, 2, m - 1), b = _nz(r, 6);
    final e = (m - n) * x + m * b;
    return intQ('$m(${midLin(1, b)}) = ${midLin(n, e)}의 해는?', x, '${midLin(m, m * b)} = ${midLin(n, e)}');
  },
  speed: (r, i) {
    final x = _nz(r, 12);
    if (i.isOdd) {
      final a = _nz(r, 9, lo: 2);
      return intQ('${midLin(a, 0)} = ${midMn(a * x)}의 해는?', x, '${midMn(a * x)} ÷ ${_p(a)} = ${midMn(x)}');
    }
    final a = _nz(r, 12);
    return intQ('${midLin(1, a)} = ${midMn(x + a)}의 해는?', x, '${midMn(x + a)} − ${_p(a)} = ${midMn(x)}');
  },
  speedSeconds: 7,
);

final ElemUnit unitM1Equation = ElemUnit(
  id: 'm1-equation',
  grade: 7,
  term: 1,
  title: '일차방정식',
  achievementCodes: const ['9수02-03', '9수02-04'],
  trees: [_m1Eq1, _m1Eq2, _m1Eq3],
  applied: _m1EqApplied,
);

// ───────────────────────── 5. 좌표평면과 그래프 ─────────────────────────

final ElemTree _m1Coord1 = manuscriptTree(
  id: '중1-좌표-01',
  title: '순서쌍과 좌표평면',
  codes: const ['9수02-05'],
  summary: '순서쌍 (x좌표, y좌표)로 점의 위치를 나타내고, 부호로 사분면을 알아요.',
  legacy: const ['M-FN-01', 'M-FN-02', 'M-FN-29'],
  stages: [
    stage('중1-좌표-01', 'compute', _c, '좌표 읽기 · 사분면', 10, 'M1-COO-01-C', (r, i) {
      final x = _nz(r, 5), y = _nz(r, 5);
      switch (i % 3) {
        case 0:
          return intQ('점 A의 x좌표는?', x, '원점에서 ${x > 0 ? '오른쪽' : '왼쪽'}으로 ${x.abs()}칸이라서 ${midMn(x)}이에요.',
              figure: ElemPlaneFigure(points: [('A', x, y)]));
        case 1:
          return intQ('점 A의 y좌표는?', y, '원점에서 ${y > 0 ? '위' : '아래'}로 ${y.abs()}칸이라서 ${midMn(y)}이에요.',
              figure: ElemPlaneFigure(points: [('A', x, y)]));
        default:
          final px = _nz(r, 9), py = _nz(r, 9);
          return numQ('점 (${midMn(px)}, ${midMn(py)})${hasBatchim(midMn(py)) ? '은' : '는'} 제몇 사분면에 있을까요?', _quad(px, py),
              'x좌표 ${px > 0 ? '+' : '−'}, y좌표 ${py > 0 ? '+' : '−'}이므로 제${_quad(px, py)}사분면이에요.');
      }
    }),
  ],
);

final ElemTree _m1Coord2 = manuscriptTree(
  id: '중1-좌표-02',
  title: '정비례와 그 그래프',
  codes: const ['9수02-07'],
  summary: 'y = ax 는 x가 2배가 되면 y도 2배가 되는 관계예요. 그래프는 원점을 지나는 직선이에요.',
  legacy: const ['M-FN-03', 'M-FN-31'],
  stages: [
    stage('중1-좌표-02', 'compute', _c, '정비례 식과 그래프', 12, 'M1-COO-02-C', (r, i) {
      switch (i % 3) {
        case 0:
          if (i % 6 == 3) {
            // 비례상수가 분수인 정비례: 답은 기약분수(분모 2~6).
            while (true) {
              final a = rnd(r, 2, 6), y0 = _nz(r, 9), c = rnd(r, 1, 9);
              if (c == a || gcdInt(y0, a) != 1 || (y0 * c) % a == 0 || (y0 * c).abs() ~/ gcdInt(y0 * c, a) > 40) continue;
              return frQ('y가 x에 정비례하고 x = $a일 때 y = ${yeyo(midMn(y0))}. x = $c일 때 y의 값은?', y0 * c, a,
                  '비례상수 a = ${midMn(y0)} ÷ $a = ${midFr(y0, a)}, y = ${midFr(y0, a)}x에 x = $c${hasBatchim('$c') ? '을' : '를'} 넣으면 y = ${midFr(y0 * c, a)}');
            }
          }
          final k = _nz(r, 9), a = rnd(r, 1, 6);
          var c = rnd(r, 1, 9);
          while (c == a) {
            c = rnd(r, 1, 9);
          }
          return intQ('y가 x에 정비례하고 x = $a일 때 y = ${yeyo(midMn(k * a))}. x = $c일 때 y의 값은?', k * c,
              '비례상수 a = ${midMn(k * a)} ÷ $a = ${midMn(k)}, y = ${midLin(k, 0)}에 x = $c를 넣어요.');
        case 1:
          final k = _nz(r, 9, lo: 2), n = _nz(r, 6);
          return intQ('y = ${midLin(k, 0)}에서 x = ${midMn(n)}일 때 y의 값은?', k * n, '${midMn(k)} × ${_p(n)} = ${midMn(k * n)}');
        default:
          final k = rnd(r, 2, 9);
          return midChoiceQ(r, '다음 중 y가 x에 정비례하는 것은?', 'y = ${k}x', ['y = x + $k', 'y = {$k/x}'], 'y = ax 꼴이 정비례예요.');
      }
    }),
  ],
);

final ElemTree _m1Coord3 = manuscriptTree(
  id: '중1-좌표-03',
  title: '반비례와 그 그래프',
  codes: const ['9수02-07'],
  summary: 'y = a/x 는 x가 2배가 되면 y가 절반이 되고 xy 가 일정해요. 그래프는 축에 닿지 않는 곡선이에요.',
  legacy: const ['M-FN-32', 'M-FN-47'],
  stages: [
    stage('중1-좌표-03', 'compute', _c, '반비례 식과 그래프', 12, 'M1-COO-03-C', (r, i) {
      switch (i % 3) {
        case 0:
          if (i % 6 == 3) {
            // xy가 x로 나누어떨어지지 않는 반비례: 답은 기약분수(분모 2~12).
            while (true) {
              final a = rnd(r, 2, 6), b = rnd(r, 1, 12), c = rnd(r, 2, 12), k = a * b;
              if (c == a || k % c == 0 || k ~/ gcdInt(k, c) > 60) continue;
              return frQ('y가 x에 반비례하고 x = $a일 때 y = ${yeyo('$b')}. x = $c일 때 y의 값은?', k, c,
                  'xy = $a × $b = $k, y = $k ÷ $c = ${midFr(k, c)}');
            }
          }
          final a = rnd(r, 2, 6), b = rnd(r, 1, 12), k = a * b;
          final ds = [for (var d = 1; d <= k; d++) if (k % d == 0 && d != a) d];
          final c = ds[r.nextInt(ds.length)];
          return numQ('y가 x에 반비례하고 x = $a일 때 y = ${yeyo('$b')}. x = $c일 때 y의 값은?', k ~/ c, 'xy = $a × $b = $k, y = $k ÷ $c = ${k ~/ c}');
        case 1:
          final k = const [6, 8, 10, 12, 18, 20, 24, 30, 36][r.nextInt(9)];
          final ds = [for (var d = 1; d <= k; d++) if (k % d == 0) d];
          final n = ds[r.nextInt(ds.length)];
          return numQ('y = {$k/x}에서 x = $n일 때 y의 값은?', k ~/ n, '$k ÷ $n = ${k ~/ n}');
        default:
          final k = const [3, 4, 6][r.nextInt(3)];
          final ds = [for (var d = 1; d <= k; d++) if (k % d == 0) d];
          final n = ds[r.nextInt(ds.length)];
          final neg = r.nextBool();
          return intQ('y = {$k/x}의 그래프입니다. 점 P의 y좌표는?', neg ? -(k ~/ n) : k ~/ n,
              '점 P의 x좌표는 ${neg ? -n : n}이고, 그래프에서 읽으면 y좌표는 ${midMn(neg ? -(k ~/ n) : k ~/ n)}이에요.',
              figure: ElemPlaneFigure(range: 6, points: [('P', neg ? -n : n, neg ? -(k ~/ n) : k ~/ n)], hyperbolas: [k.toDouble()]));
      }
    }),
  ],
);

final ElemTree _m1CoordApplied = appliedTree(
  id: '중1-좌표-응용',
  title: '좌표평면과 그래프 응용·심화',
  codes: const ['9수02-05', '9수02-07'],
  summary: '정비례·반비례의 비례상수를 구하고, 값을 이용해 다른 값을 찾아요.',
  legacy: const ['M-FN-47', 'M-FN-30'],
  remember: '정비례는 y = ax, 반비례는 y = a/x (xy = a)',
  core: '정비례 그래프는 원점을 지나는 직선, 반비례 그래프는 축에 닿지 않는 곡선',
  typePrefix: 'M1-COOX',
  titles: const ['□ 안의 수', '거꾸로 생각하기', '반비례의 값', '그래프 위의 점', '시간 단축 도전'],
  blank: (r, i) {
    final a = _nz(r, 9, lo: 2), x = _nz(r, 6);
    return intQ('y = ax의 그래프가 점 (${midMn(x)}, ${midMn(a * x)})${hasBatchim(midMn(a * x)) ? '을' : '를'} 지나요. a의 값은?', a, 'a = ${midMn(a * x)} ÷ ${_p(x)} = ${midMn(a)}');
  },
  reverse: (r, i) {
    final a = _nz(r, 9, lo: 2), x = _nz(r, 6), y = a * x;
    final c = _nz(r, 6);
    return intQ('y가 x에 정비례하고 x = ${midMn(x)}일 때 y = ${yeyo(midMn(y))}. x = ${midMn(c)}일 때 y는?', a * c, '비례상수 ${midMn(a)}, y = ${midMn(a)} × ${_p(c)}');
  },
  mix: (r, i) {
    final a = rnd(r, 2, 6), b = rnd(r, 2, 12), k = a * b;
    final ds = [for (var d = 1; d <= k; d++) if (k % d == 0) d];
    final c = ds[r.nextInt(ds.length)];
    return numQ('y가 x에 반비례하고 x = $a일 때 y = ${yeyo('$b')}. x = $c일 때 y의 값은?', k ~/ c, 'xy = $k, y = $k ÷ $c = ${k ~/ c}');
  },
  twoStep: (r, i) {
    final a = _nz(r, 9, lo: 2), p = rnd(r, 1, 6), q = a * p, s = _nz(r, 6);
    return intQ('y = ax의 그래프가 점 (${midMn(p)}, ${midMn(q)})${hasBatchim(midMn(q)) ? '을' : '를'} 지나요. 이 그래프 위의 점 (${midMn(s)}, □)에서 □는?', a * s,
        'a = ${midMn(q)} ÷ $p = ${midMn(a)}, y = ${midMn(a)} × ${_p(s)} = ${midMn(a * s)}');
  },
  speed: (r, i) {
    final x = _nz(r, 9), y = _nz(r, 9);
    return numQ('점 (${midMn(x)}, ${midMn(y)})${hasBatchim(midMn(y)) ? '은' : '는'} 제몇 사분면에 있을까요?', _quad(x, y), '부호가 (${x > 0 ? '+' : '−'}, ${y > 0 ? '+' : '−'})이므로 제${_quad(x, y)}사분면이에요.');
  },
  speedSeconds: 6,
);

final ElemUnit unitM1Coord = ElemUnit(
  id: 'm1-coord',
  grade: 7,
  term: 1,
  title: '좌표평면과 그래프',
  achievementCodes: const ['9수02-05', '9수02-07'],
  trees: [_m1Coord1, _m1Coord2, _m1Coord3],
  applied: _m1CoordApplied,
);