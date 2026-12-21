/// 초5 1학기: 자연수의 혼합 계산 · 약수와 배수 · 대응 관계 · 약분과 통분 · 분수의 덧셈과 뺄셈 · 다각형의 둘레와 넓이.
///
/// 근거: 경기도교육청 2026 초5~6 1·2학기 수업·평가계획 예시의 성취기준-단원 연결표(5-1 열),
/// 별책 8 5~6학년군 성취기준. 단원 안 트리 순서는 근거 자료에 없어 성취기준 문장 순서와
/// 기존 레벨(E-MIX, E-MUL-11·12, E-EX, E-NUM-03·07·08, add_18·19, sub_18·19, E-QUAD, E-TRM)에 맞춘 앱 설계다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade3_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = kCompute;

// ─────────────────────────────────────────────────────────────
// 1. 자연수의 혼합 계산
// ─────────────────────────────────────────────────────────────

/// 덧셈·뺄셈·곱셈·나눗셈이 섞인 식 하나: (식, 답, 풀이).
(String, int, String) mixExpr(Random r, int kind) {
  final a = rnd(r, 2, 9), b = rnd(r, 2, 9), q = rnd(r, 2, 9);
  final big = rnd(r, 30, 90);
  switch (kind % 6) {
    case 0:
      final c = rnd(r, 1, 30);
      return ('$big − ${a + c} + $c', big - a, '앞에서부터: ${big - a - c} + $c = ${big - a}');
    case 1:
      final s = rnd(r, 2, 20), t = rnd(r, 1, big - s - 1);
      return ('$big − ($s + $t)', big - s - t, '괄호 먼저: $s + $t = ${s + t}, $big − ${s + t} = ${big - s - t}');
    case 2:
      return ('${a * b} ÷ $a × $q', b * q, '앞에서부터: ${a * b} ÷ $a = $b, $b × $q = ${b * q}');
    case 3:
      return ('${a * b * q} ÷ ($a × $b)', q, '괄호 먼저: $a × $b = ${a * b}, ${a * b * q} ÷ ${a * b} = $q');
    case 4:
      return ('$big + $a × $b − ${b * q} ÷ $b', big + a * b - q, '곱셈·나눗셈 먼저: ${a * b}, $q → $big + ${a * b} − $q = ${big + a * b - q}');
    default:
      return ('($big − $a) × $b ÷ $b + $q', big - a + q, '괄호 먼저 ${big - a}, × $b ÷ $b → ${big - a}, + $q = ${big - a + q}');
  }
}

final ElemTree _g5MixOrder = manuscriptTree(
  id: '초5-혼합-01',
  title: '계산 순서 알기',
  codes: const ['6수01-01'],
  summary: '덧셈·뺄셈만, 곱셈·나눗셈만 있으면 앞에서부터, ( )가 있으면 ( ) 먼저 계산해요.',
  legacy: const ['E-ADD-23', 'E-ADD-21', 'E-MIX-01'],
  stages: [
    stage('초5-혼합-01', 'compute', _c, '두 가지 연산 · 괄호', 14, 'E5-MIX-01-C', (r, i) {
      final (e, ans, ex) = mixExpr(r, i % 4);
      return numQ('$e = ?', ans, ex);
    }),
  ],
);

final ElemTree _g5MixAll = manuscriptTree(
  id: '초5-혼합-02',
  title: '덧셈, 뺄셈, 곱셈, 나눗셈이 섞인 식',
  codes: const ['6수01-01'],
  summary: '( ) → 곱셈·나눗셈 → 덧셈·뺄셈 순서로 계산해요.',
  legacy: const ['E-MIX-02', 'E-MIX-03', 'E-EX-07', 'E-EQ-05', 'E-EQ-17'],
  stages: [
    stage('초5-혼합-02', 'compute', _c, '네 가지 연산 섞기', 18, 'E5-MIX-02-C', (r, i) {
      final (e, ans, ex) = mixExpr(r, 4 + i % 2);
      if (i % 3 == 2) {
        final a = rnd(r, 2, 9), b = rnd(r, 2, 9), c = rnd(r, 2, 9), d = rnd(r, 10, 60);
        return numQ('$d + $a × ($b + $c) = ?', d + a * (b + c), '괄호 ${b + c}, 곱셈 ${a * (b + c)}, 덧셈 ${d + a * (b + c)}');
      }
      return numQ('$e = ?', ans, ex);
    }),
    ...upperWordStages('초5-혼합-02', 'E5-MIX-02', (r, i) {
      final n = rnd(r, 2, 9), each = rnd(r, 3, 12), extra = rnd(r, 1, 9);
      final price = rnd(r, 3, 15) * 100, cnt = rnd(r, 2, 6), money = (price * cnt ~/ 1000 + 1 + rnd(r, 0, 3)) * 1000;
      if (i % 2 == 0) {
        return WordSpec(
          prompt: '구슬 ${n * each}개를 $n명에게 똑같이 나누어 주고, 한 명에게 $extra개씩 더 주었어요. 한 명이 가진 구슬은 몇 개일까요?',
          answer: '${each + extra}',
          explanation: '${n * each} ÷ $n + $extra = ${each + extra}',
          expr: '${n * each} ÷ $n + $extra',
          wrongExprs: ['${n * each} ÷ ($n + $extra)', '${n * each} + $extra ÷ $n', '${n * each} × $n + $extra'],
          figure: ElemTableFigure(const ['구슬', '사람', '더 준 수'], [['${n * each}개', '$n명', '$extra개']]),
          hint: '나누기를 먼저 하고 더해요.',
        );
      }
      return WordSpec(
        prompt: '$money원으로 $price원짜리 공책 $cnt권을 샀어요. 거스름돈은 얼마일까요?',
        answer: '${money - price * cnt}',
        explanation: '$money − $price × $cnt = ${money - price * cnt}',
        expr: '$money − $price × $cnt',
        wrongExprs: ['($money − $price) × $cnt', '$money − $price + $cnt', '$money ÷ $cnt − $price'],
        figure: ElemTableFigure(const ['낸 돈', '한 권', '권 수'], [['$money원', '$price원', '$cnt권']]),
        hint: '공책값을 곱셈으로 먼저 구해요.',
      );
    }),
  ],
);

final ElemTree _g5MixApplied = appliedTree(
  id: '초5-혼합-응용',
  title: '자연수의 혼합 계산 응용·심화',
  codes: const ['6수01-01'],
  summary: '□가 있는 혼합 식, 괄호 넣기, 거꾸로 계산하기를 풀어요.',
  legacy: const ['E-EQ-17', 'E-EX-16'],
  remember: '( ) → × ÷ → + −',
  core: '거꾸로 계산할 때는 순서도 거꾸로, 연산도 반대로',
  typePrefix: 'E5-MIXX',
  titles: const ['□ 안의 수', '거꾸로 계산하기', '괄호의 자리', '두 단계 문장제', '시간 단축 도전'],
  blank: (r, i) {
    final a = rnd(r, 2, 9), x = rnd(r, 2, 12), c = rnd(r, 5, 60);
    return numQ('$c + $a × □ = ${c + a * x}', x, '$a × □ = ${a * x}, □ = $x');
  },
  reverse: (r, i) {
    final x = rnd(r, 5, 60), a = rnd(r, 2, 9), b = rnd(r, 2, 30);
    return numQ('어떤 수에 ${eulReul(a)} 곱하고 ${eulReul(b)} 더했더니 ${iGa(x * a + b)} 되었어요. 어떤 수는?', x,
        '(${x * a + b} − $b) ÷ $a = $x');
  },
  mix: (r, i) {
    final a = rnd(r, 2, 9), b = rnd(r, 2, 9), c = rnd(r, 2, 9);
    final with1 = (a + b) * c, with2 = a + b * c;
    return choiceQ(r, '$a + $b × $c에 괄호를 넣어 계산 결과가 ${iGa(with1)} 되게 한 식은?', '($a + $b) × $c',
        ['$a + ($b × $c)', '$a + $b × $c'], '($a + $b) × $c = $with1, 괄호가 없으면 $with2', count: 2);
  },
  twoStep: (r, i) {
    final adult = rnd(r, 5, 15) * 100, kid = rnd(r, 2, 8) * 100, na = rnd(r, 1, 4), nk = rnd(r, 2, 6);
    return numQ('어른 입장료 $adult원, 어린이 입장료 $kid원이에요. 어른 $na명과 어린이 $nk명의 입장료는 모두 얼마일까요?', adult * na + kid * nk,
        '$adult × $na + $kid × $nk = ${adult * na + kid * nk}');
  },
  speed: (r, i) {
    final a = rnd(r, 2, 9), b = rnd(r, 2, 9), c = rnd(r, 1, 40);
    return numQ('$c + $a × $b = ?', c + a * b, '${a * b} + $c');
  },
  speedSeconds: 6,
);

final ElemUnit unitG5Mix = ElemUnit(
  id: 'g5-mix',
  grade: 5,
  term: 1,
  title: '자연수의 혼합 계산',
  achievementCodes: const ['6수01-01'],
  trees: [_g5MixOrder, _g5MixAll],
  applied: _g5MixApplied,
);

// ─────────────────────────────────────────────────────────────
// 2. 약수와 배수
// ─────────────────────────────────────────────────────────────

List<int> divisorsOf(int n) => [for (var k = 1; k <= n; k++) if (n % k == 0) k];

final ElemTree _g5Factors = conceptTree(
  id: '초5-약배-01',
  title: '약수와 배수',
  codes: const ['6수01-04', '6수01-05'],
  summary: '어떤 수를 나누어떨어지게 하는 수가 약수, 어떤 수를 1배, 2배, 3배… 한 수가 배수예요.',
  legacy: const ['E-MUL-11'],
  intro: introScreen('사탕 12개를 남김없이 똑같이 나누어 담을 수 있는 봉지 수는?', figure: const ElemArrayFigure(3, 4)),
  teach: [
    talk('약수', '12를 나누어떨어지게 하는 수는요?', '1, 2, 3, 4, 6, 12. 이 수들이 12의 약수예요.', figure: const ElemArrayFigure(3, 4)),
    talk('배수', '4를 1배, 2배, 3배 하면요?', '4, 8, 12, 16… 4의 배수예요.'),
    talk('약수와 배수의 관계', '12 = 3 × 4이면요?', '3과 4는 12의 약수, 12는 3과 4의 배수예요.'),
  ],
  core: coreScreen('■ = ▲ × ● → ▲, ●는 ■의 약수, ■는 ▲, ●의 배수', '1은 모든 수의 약수예요.'),
  check: checkScreen('18의 약수가 아닌 것은?', const ['3', '6', '8'], 2, '18 ÷ 8은 나누어떨어지지 않아요.'),
  stages: [
    stage('초5-약배-01', 'compute', _c, '약수 · 배수 구하기', 12, 'E5-FAC-01-C', (r, i) {
      if (i % 2 == 1) return elemDivisibilityPractice(r, i);
      final n = rnd(r, 6, 60);
      final ds = divisorsOf(n);
      final k = rnd(r, 2, 15), m = rnd(r, 3, 15);
      return switch ((i ~/ 2) % 4) {
        0 => numQ('$n의 약수는 모두 몇 개일까요?', ds.length, '$n의 약수: ${ds.join(', ')}'),
        1 => numQ('$m의 배수 중에서 $k번째로 작은 수는?', m * k, '${times(m, k)} = ${m * k}'),
        2 => numQ('$n의 약수 중에서 가장 큰 수와 가장 작은 수의 합은?', n + 1, '가장 큰 약수 $n, 가장 작은 약수 1'),
        _ => () {
            final lo = rnd(r, 1, 40), hi = lo + rnd(r, 20, 80);
            final cnt = hi ~/ m - (lo - 1) ~/ m;
            return numQ('$lo부터 $hi까지의 수 중 $m의 배수는 몇 개일까요?', cnt, '$hi까지 ${hi ~/ m}개, ${lo - 1}까지 ${(lo - 1) ~/ m}개, 차는 $cnt');
          }(),
      };
    }),
  ],
);

final ElemTree _g5GcdLcm = conceptTree(
  id: '초5-약배-02',
  title: '최대공약수와 최소공배수',
  codes: const ['6수01-04', '6수01-05'],
  summary: '두 수의 공통인 약수 중 가장 큰 수, 공통인 배수 중 가장 작은 수를 구해요.',
  legacy: const ['E-MUL-12'],
  intro: introScreen('12와 18을 모두 나누어떨어지게 하는 가장 큰 수는?'),
  teach: [
    talk('공약수와 최대공약수', '12와 18의 공약수는요?', '1, 2, 3, 6. 그중 가장 큰 6이 최대공약수예요.'),
    talk('공배수와 최소공배수', '4와 6의 공배수는요?', '12, 24, 36… 그중 가장 작은 12가 최소공배수예요.'),
    talk('나눗셈으로 구하기', '빠른 방법은요?', '두 수를 공약수로 계속 나누어요. 왼쪽 수들을 곱하면 최대공약수, 왼쪽과 아래 수를 모두 곱하면 최소공배수예요.',
        figure: const ElemTableFigure(['공약수', '12', '18'], [['2', '6', '9'], ['3', '2', '3']])),
  ],
  core: coreScreen('최대공약수의 약수 = 공약수, 최소공배수의 배수 = 공배수', '두 수의 곱 = 최대공약수 × 최소공배수'),
  check: checkScreen('8과 12의 최소공배수는?', const ['4', '24', '96'], 1, '8, 16, 24 중 12의 배수인 24예요.'),
  stages: [
    stage('초5-약배-02', 'compute', _c, '최대공약수 · 최소공배수', 14, 'E5-FAC-02-C', (r, i) {
      final g = rnd(r, 2, 9), p = rnd(r, 1, 7);
      var q = rnd(r, 2, 9);
      while (gcdInt(p, q) != 1 || p == q) {
        q++;
      }
      final a = g * p, b = g * q;
      return switch (i % 3) {
        0 => numQ('${waGwa(a)} $b의 최대공약수는?', g, '두 수를 ${euro(g)} 나누면 ${waGwa(p)} ${eunNeun(q)} 더 나눌 수 없어요.'),
        1 => numQ('${waGwa(a)} $b의 최소공배수는?', g * p * q, '${times(g, p)} × $q = ${g * p * q}'),
        _ => numQ('${waGwa(a)} $b의 공약수는 모두 몇 개일까요?', divisorsOf(g).length, '최대공약수 $g의 약수: ${divisorsOf(g).join(', ')}'),
      };
    }),
    ...upperWordStages('초5-약배-02', 'E5-FAC-02', (r, i) {
      final g = rnd(r, 2, 9), p = rnd(r, 2, 7);
      var q = p + rnd(r, 1, 5);
      while (gcdInt(p, q) != 1) {
        q++;
      }
      if (i % 2 == 0) {
        return WordSpec(
          prompt: '사탕 ${g * p}개와 초콜릿 ${g * q}개를 남김없이 최대한 많은 친구에게 똑같이 나누어 주려고 해요. 몇 명에게 줄 수 있을까요?',
          answer: '$g',
          explanation: '${waGwa(g * p)} ${g * q}의 최대공약수는 $g',
          expr: '${waGwa(g * p)} ${g * q}의 최대공약수',
          wrongExprs: ['${waGwa(g * p)} ${g * q}의 최소공배수', '${g * p} + ${g * q}', '${g * q} − ${g * p}'],
          hint: '두 수를 모두 나누어떨어지게 하는 가장 큰 수예요.',
        );
      }
      final a = p + 1, b = q + 1;
      final l = lcmInt(a, b);
      return WordSpec(
        prompt: '버스 두 대가 오전 9시에 함께 출발했어요. 한 대는 $a분마다, 다른 한 대는 $b분마다 출발해요. 다음에 처음으로 함께 출발하는 것은 몇 분 뒤일까요?',
        answer: '$l',
        explanation: '${waGwa(a)} $b의 최소공배수는 $l',
        expr: '${waGwa(a)} $b의 최소공배수',
        wrongExprs: ['${waGwa(a)} $b의 최대공약수', '$a + $b', '$b − $a'],
        hint: '두 수의 공배수 중 가장 작은 수예요.',
      );
    }),
  ],
);

final ElemTree _g5FacApplied = appliedTree(
  id: '초5-약배-응용',
  title: '약수와 배수 응용·심화',
  codes: const ['6수01-04', '6수01-05'],
  summary: '두 수의 곱과 최대공약수·최소공배수의 관계, 조건에 맞는 수 찾기를 풀어요.',
  legacy: const ['E-MUL-11', 'E-MUL-12'],
  remember: '공약수는 최대공약수의 약수, 공배수는 최소공배수의 배수',
  core: '두 수의 곱 = 최대공약수 × 최소공배수',
  typePrefix: 'E5-FACX',
  titles: const ['□ 안의 수', '거꾸로 생각하기', '공배수 세기', '두 단계 문장제', '시간 단축 도전'],
  blank: (r, i) {
    final g = rnd(r, 2, 12), p = rnd(r, 2, 9);
    return numQ('$g × □ = ${g * p} 이므로 ${eulReul(g)} ${g * p}의 약수라고 해요.', p, '${g * p} ÷ $g = $p');
  },
  reverse: (r, i) {
    final g = rnd(r, 2, 9), p = rnd(r, 1, 6);
    var q = p + rnd(r, 1, 6);
    while (gcdInt(p, q) != 1) {
      q++;
    }
    return numQ('두 수의 최대공약수는 $g, 최소공배수는 ${yeyo('${g * p * q}')}. 한 수가 ${g * p}일 때 다른 수는?', g * q,
        '$g × ${g * p * q} ÷ ${g * p} = ${g * q}');
  },
  mix: (r, i) {
    final a = rnd(r, 2, 9), b = rnd(r, 2, 12);
    final l = lcmInt(a, b);
    final lim = l * rnd(r, 1, 12) + rnd(r, 0, l - 1);
    return numQ('1부터 $lim까지의 수 중에서 ${waGwa(a)} $b의 공배수는 몇 개일까요?', lim ~/ l, '최소공배수 $l의 배수: $lim ÷ $l의 몫 ${lim ~/ l}');
  },
  twoStep: (r, i) {
    final w = rnd(r, 2, 6), h = rnd(r, 2, 6);
    final g = rnd(r, 2, 5);
    final gw = w, gh = h == w ? h + 1 : h;
    final gg = gcdInt(gw, gh);
    final side = g * gg;
    return numQ('가로 ${g * gw * 10}cm, 세로 ${g * gh * 10}cm인 직사각형 종이를 남김없이 가장 큰 정사각형으로 똑같이 자르면 정사각형은 몇 개일까요?',
        (gw ~/ gg) * (gh ~/ gg), '한 변은 최대공약수 ${side * 10}cm, 가로 ${gw ~/ gg}개 × 세로 ${gh ~/ gg}개');
  },
  speed: (r, i) {
    final g = rnd(r, 2, 9), p = rnd(r, 2, 6);
    return numQ('${waGwa(g)} ${g * p}의 최소공배수는?', g * p, '${eunNeun(g * p)} $g의 배수');
  },
  speedSeconds: 6,
);

final ElemUnit unitG5Factor = ElemUnit(
  id: 'g5-factor',
  grade: 5,
  term: 1,
  title: '약수와 배수',
  achievementCodes: const ['6수01-04', '6수01-05'],
  trees: [_g5Factors, _g5GcdLcm],
  applied: _g5FacApplied,
);

// ─────────────────────────────────────────────────────────────
// 3. 대응 관계
// ─────────────────────────────────────────────────────────────

final ElemTree _g5Corr = conceptTree(
  id: '초5-대응-01',
  title: '대응 관계를 식으로 나타내기',
  codes: const ['6수02-01'],
  summary: '한 양이 변할 때 다른 양이 따라 변하는 규칙을 표와 식으로 나타내요.',
  legacy: const ['E-EQ-06', 'E-EX-02', 'E-EX-03', 'E-EX-04', 'E-EX-05', 'E-EX-06', 'E-EX-09'],
  intro: introScreen('의자 1개에 다리가 4개. 의자가 늘어나면 다리는 어떻게 될까요?',
      figure: const ElemTableFigure(['의자 수', '1', '2', '3', '4'], [['다리 수', '4', '8', '12', '16']])),
  teach: [
    talk('대응 관계', '의자 수와 다리 수는요?', '다리 수는 늘 의자 수의 4배예요. 이렇게 짝을 이루며 함께 변하는 관계가 대응 관계예요.',
        figure: const ElemTableFigure(['의자 수', '1', '2', '3', '4'], [['다리 수', '4', '8', '12', '16']])),
    talk('기호로 나타내기', '식으로 쓰려면요?', '의자 수를 ○, 다리 수를 △라 하면 △ = ○ × 4예요. ○ = △ ÷ 4라고도 써요.'),
    talk('여러 가지 대응', '나이 차이는요?', '형이 동생보다 3살 많으면 (형 나이) = (동생 나이) + 3이에요.'),
  ],
  core: coreScreen('표에서 규칙 찾기 → 기호로 식 쓰기', '두 양 중 어느 것을 기준으로 해도 돼요.'),
  check: checkScreen('△ = ○ × 5일 때 ○가 7이면 △는?', const ['12', '35', '2'], 1, '7 × 5 = 35예요.'),
  stages: [
    stage('초5-대응-01', 'compute', _c, '표에서 규칙 찾기', 12, 'E5-COR-01-C', (r, i) {
      final k = rnd(r, 2, 9), c = rnd(r, 1, 20), s = rnd(r, 1, 5);
      final mul = i.isEven;
      int f(int x) => mul ? x * k : x + c;
      final xs = [s, s + 1, s + 2, s + 3];
      final ask = rnd(r, 10, 40);
      final fig = ElemTableFigure(['○', for (final x in xs) '$x'], [['△', for (final x in xs) '${f(x)}']]);
      return switch (i % 4) {
        0 || 1 => numQ('표를 보고 ○가 $ask일 때 △의 값을 구하세요.', f(ask), mul ? '△ = ○ × $k → $ask × $k = ${f(ask)}' : '△ = ○ + $c → $ask + $c = ${f(ask)}',
            figure: fig),
        _ => numQ('표를 보고 △가 ${f(ask)}일 때 ○의 값을 구하세요.', ask, mul ? '○ = △ ÷ $k → ${f(ask)} ÷ $k = $ask' : '○ = △ − $c → ${f(ask)} − $c = $ask',
            figure: fig),
      };
    }),
    stage('초5-대응-01', 'rule', _c, '알맞은 식 고르기', 12, 'E5-COR-01-R', (r, i) {
      final k = rnd(r, 2, 9), c = rnd(r, 1, 20), s = rnd(r, 1, 6);
      final mul = i.isEven;
      int f(int x) => mul ? x * k : x + c;
      final xs = [s, s + 1, s + 2];
      final fig = ElemTableFigure(['○', for (final x in xs) '$x'], [['△', for (final x in xs) '${f(x)}']]);
      final ans = mul ? '△ = ○ × $k' : '△ = ○ + $c';
      final wrongs = mul ? ['△ = ○ + ${k * s - s}', '○ = △ × $k', '△ = ○ ÷ $k'] : ['△ = ○ × ${(s + c) ~/ s}', '○ = △ + $c', '△ = ○ − $c'];
      return choiceQ(r, '표의 ○와 △ 사이의 대응 관계를 나타낸 식은?', ans, wrongs.where((w) => w != ans).toList()..shuffle(r),
          mul ? '△는 늘 ○의 $k배예요.' : '△는 늘 ○보다 $c 커요.', figure: fig);
    }),
  ],
);

final ElemTree _g5CorrApplied = appliedTree(
  id: '초5-대응-응용',
  title: '대응 관계 응용·심화',
  codes: const ['6수02-01'],
  summary: '도형 배열, 시간과 거리처럼 생활 속 대응 관계를 식으로 세워 풀어요.',
  legacy: const ['E-EX-12', 'E-EX-14', 'E-EX-17', 'E-EX-20'],
  remember: '표 → 규칙 → 식 → 값 넣기',
  core: '△ = ○ × ■, △ = ○ + ■ 꼴로 써요.',
  typePrefix: 'E5-CORX',
  titles: const ['□ 안의 수', '거꾸로 생각하기', '도형 배열', '두 양의 관계', '시간 단축 도전'],
  blank: (r, i) {
    final k = rnd(r, 2, 9), x = rnd(r, 2, 30);
    return numQ('△ = ○ × $k에서 ○ = $x이면 △ = □', x * k, '$x × $k = ${x * k}');
  },
  reverse: (r, i) {
    final c = rnd(r, 2, 30), x = rnd(r, 5, 60);
    return numQ('△ = ○ + $c에서 △ = ${x + c}이면 ○ = □', x, '${x + c} − $c = $x');
  },
  mix: (r, i) {
    final n = rnd(r, 5, 40);
    return i.isEven
        ? numQ('성냥개비로 정삼각형을 옆으로 이어 붙여요. 삼각형 1개에 3개, 하나 늘 때마다 2개씩 더 들어요. 삼각형이 $n개이면 성냥개비는 몇 개일까요?', 2 * n + 1,
            '(성냥개비 수) = (삼각형 수) × 2 + 1 = ${2 * n + 1}')
        : numQ('성냥개비로 정사각형을 옆으로 이어 붙여요. 사각형 1개에 4개, 하나 늘 때마다 3개씩 더 들어요. 사각형이 $n개이면 성냥개비는 몇 개일까요?', 3 * n + 1,
            '(성냥개비 수) = (사각형 수) × 3 + 1 = ${3 * n + 1}');
  },
  twoStep: (r, i) {
    final cut = rnd(r, 2, 40);
    final per = rnd(r, 2, 9);
    return i.isEven
        ? numQ('긴 리본을 한 번 자를 때마다 도막이 하나씩 늘어요. $cut번 자르면 몇 도막이 될까요?', cut + 1, '(도막 수) = (자른 횟수) + 1 = ${cut + 1}')
        : numQ('자전거가 1분에 ${per}00m씩 가요. $cut분 동안 가는 거리는 몇 m일까요?', per * 100 * cut, '(거리) = (시간) × ${per}00 = ${per * 100 * cut}');
  },
  speed: (r, i) {
    final k = rnd(r, 2, 9), x = rnd(r, 2, 12);
    return numQ('△ = ○ × $k, ○ = $x → △ = □', x * k, '${x * k}');
  },
  speedSeconds: 5,
);

final ElemUnit unitG5Corr = ElemUnit(
  id: 'g5-corr',
  grade: 5,
  term: 1,
  title: '대응 관계',
  achievementCodes: const ['6수02-01'],
  trees: [_g5Corr],
  applied: _g5CorrApplied,
);

// ─────────────────────────────────────────────────────────────
// 4. 약분과 통분
// ─────────────────────────────────────────────────────────────

/// 분수 값 [n]/[d] 를 기약분수로 답하게 한다. 1보다 크면 대분수 보기로 고른다.
ElemProblem fracAnyQ(Random r, String prompt, int n, int d, String expl, {ElemFigure? figure}) {
  final g = gcdInt(n, d);
  final a = n ~/ g, b = d ~/ g;
  if (b == 1 || a < b) return strQ(prompt, frS(a, b), expl, figure: figure);
  final ans = frMixedS(a, b);
  final wrongs = <String>{
    mixed(a ~/ b + 1, a % b, b),
    if (a ~/ b > 1) mixed(a ~/ b - 1, a % b, b),
    if (a % b + 1 < b) mixed(a ~/ b, a % b + 1, b),
    if (a % b > 1) mixed(a ~/ b, a % b - 1, b),
    mixed(a ~/ b + 2, a % b, b),
  }..remove(ans);
  return choiceQ(r, prompt, ans, wrongs.toList()..shuffle(r), expl, figure: figure);
}

final ElemTree _g5Reduce = conceptTree(
  id: '초5-약통-01',
  title: '크기가 같은 분수와 약분',
  codes: const ['6수01-06'],
  summary: '분모와 분자에 같은 수를 곱하거나 나누어 크기가 같은 분수를 만들고, 공약수로 나누어 약분해요.',
  legacy: const ['E-NUM-03'],
  intro: introScreen('1/2, 2/4, 3/6은 크기가 같을까요?', figure: const ElemFractionFigure(2, 4)),
  teach: [
    talk('크기가 같은 분수', '1/2의 분모와 분자에 3을 곱하면요?', '3/6, 크기가 같아요.', figure: const ElemFractionFigure(3, 6)),
    talk('약분', '12/18을 간단히 하려면요?', '분모와 분자를 공약수로 나눠요. 6으로 나누면 2/3이에요.'),
    talk('기약분수', '더 이상 약분되지 않는 분수는요?', '기약분수예요. 최대공약수로 나누면 한 번에 기약분수가 돼요.', why: '분모와 분자의 공약수가 1뿐이에요.'),
  ],
  core: coreScreen('▲/■ = (▲ × ●)/(■ × ●) = (▲ ÷ ●)/(■ ÷ ●)', '최대공약수로 나누면 기약분수'),
  check: checkScreen('18/24를 기약분수로 나타내면?', const ['9/12', '3/4', '6/8'], 1, '최대공약수 6으로 나누면 3/4예요.'),
  stages: [
    stage('초5-약통-01', 'compute', _c, '약분 · 기약분수', 12, 'E5-RED-01-C', (r, i) {
      final b = rnd(r, 3, 15), a = rnd(r, 1, b - 1), k = rnd(r, 2, 9);
      final g = gcdInt(a, b);
      final (a1, b1) = (a ~/ g, b ~/ g);
      return switch (i % 3) {
        0 => strQ('${eulReul(fr(a1 * k, b1 * k))} 기약분수로 나타내세요.', fr(a1, b1),
            '최대공약수 ${euro(k)} 나누면 ${fr(a1, b1)}'),
        1 => numQ('${fr(a1, b1)} = □/${b1 * k}', a1 * k, '분모에 ${eulReul(k)} 곱했으니 분자에도 곱해요: ${a1 * k}'),
        _ => numQ('${eulReul(fr(a1 * k, b1 * k))} 약분할 때 나눌 수 있는 수는 1 말고 모두 몇 개일까요?',
            divisorsOf(gcdInt(a1 * k, b1 * k)).length - 1, '분모와 분자의 최대공약수 ${gcdInt(a1 * k, b1 * k)}의 약수 중 1을 뺀 개수'),
      };
    }),
  ],
);

final ElemTree _g5Common = conceptTree(
  id: '초5-약통-02',
  title: '통분과 분수 · 소수의 크기 비교',
  codes: const ['6수01-06', '6수01-07', '6수01-12'],
  summary: '분모를 같게 통분해 크기를 비교하고, 분수와 소수의 크기도 비교해요.',
  legacy: const ['E-NUM-03', 'E-NUM-07', 'E-NUM-08'],
  intro: introScreen('2/3와 3/4 중 어느 것이 더 클까요?'),
  teach: [
    talk('통분', '2/3와 3/4의 분모를 같게 하려면요?', '두 분모의 공배수 12로 통분해요. 8/12, 9/12예요.', why: '최소공배수로 통분하면 수가 작아 편해요.'),
    talk('크기 비교', '8/12와 9/12는요?', '분모가 같으면 분자가 큰 9/12, 곧 3/4이 더 커요.'),
    talk('분수와 소수', '3/5와 0.7은요?', '3/5 = 6/10 = 0.6이라서 0.7이 더 커요.'),
  ],
  core: coreScreen('통분: 분모를 두 분모의 공배수로', '분수 → 소수: 분모를 10, 100으로'),
  check: checkScreen('1/4을 소수로 나타내면?', const ['0.4', '0.25', '1.4'], 1, '1/4 = 25/100 = 0.25예요.'),
  stages: [
    stage('초5-약통-02', 'compute', _c, '통분 · 비교', 14, 'E5-RED-02-C', (r, i) {
      final d1 = rnd(r, 2, 12);
      var d2 = rnd(r, 2, 12);
      if (d2 == d1) d2 = d1 + 1;
      final n1 = rnd(r, 1, d1 - 1), n2 = rnd(r, 1, d2 - 1);
      final l = lcmInt(d1, d2);
      switch (i % 4) {
        case 0:
          return numQ('${waGwa(fr(n1, d1))} ${eulReul(fr(n2, d2))} 가장 작은 공통분모로 통분하면 분모는?', l,
              '${waGwa(d1)} $d2의 최소공배수 $l');
        case 1:
          return numQ('${fr(n1, d1)} = □/$l', n1 * l ~/ d1, '분모와 분자에 ${eulReul(l ~/ d1)} 곱해요.');
        case 2:
          final v1 = n1 * l ~/ d1, v2 = n2 * l ~/ d2;
          if (v1 == v2) return strQ('${eulReul(fr(v1, l))} 기약분수로 나타내세요.', frS(v1, l), '최대공약수로 나누어요.');
          final big = v1 > v2 ? fr(n1, d1) : fr(n2, d2);
          return choiceQ(r, '${waGwa(fr(n1, d1))} ${fr(n2, d2)} 중 더 큰 분수는?', big, [v1 > v2 ? fr(n2, d2) : fr(n1, d1)],
              '통분하면 ${fr(v1, l)}, ${fr(v2, l)}', count: 2);
        default:
          final (n, d) = pick(r, const [(1, 2), (1, 4), (3, 4), (1, 5), (2, 5), (3, 5), (4, 5), (1, 8), (3, 8), (5, 8), (7, 8), (1, 20), (3, 20), (7, 20), (9, 25), (7, 50), (13, 25), (11, 20)]);
          final k = 1000 ~/ d;
          return strQ('${eulReul(fr(n, d))} 소수로 나타내세요.', dec(n * k, 3), '${fr(n, d)} = ${fr(n * k, 1000)} = ${dec(n * k, 3)}');
      }
    }),
  ],
);

final ElemTree _g5ReduceApplied = appliedTree(
  id: '초5-약통-응용',
  title: '약분과 통분 응용·심화',
  codes: const ['6수01-06', '6수01-07', '6수01-12'],
  summary: '조건에 맞는 분수 찾기, 세 분수 비교, 분수와 소수 섞어 비교를 풀어요.',
  legacy: const ['E-NUM-03', 'E-NUM-07', 'E-NUM-08'],
  remember: '통분하면 분자만 비교하면 돼요.',
  core: '크기가 같은 분수: 분모·분자에 같은 수를 곱하거나 나누기',
  typePrefix: 'E5-REDX',
  titles: const ['□ 안의 수', '거꾸로 생각하기', '분수와 소수', '조건에 맞는 분수', '시간 단축 도전'],
  blank: (r, i) {
    final b = rnd(r, 3, 12), a = rnd(r, 1, b - 1), k = rnd(r, 2, 9);
    return numQ('${fr(a * k, b * k)} = $a/□', b, '분모와 분자를 ${euro(k)} 나누어요.');
  },
  reverse: (r, i) {
    final b = rnd(r, 3, 15), a = rnd(r, 1, b - 1), k = rnd(r, 2, 9);
    final g = gcdInt(a, b);
    final a1 = a ~/ g, b1 = b ~/ g;
    return numQ('분모가 ${b1 * k}인 분수를 약분했더니 ${iGa(fr(a1, b1))} 되었어요. 처음 분수의 분자는?', a1 * k, '${fr(a1, b1)} = ${fr(a1 * k, b1 * k)}');
  },
  mix: (r, i) {
    final (n, d) = pick(r, const [(1, 2), (1, 4), (3, 4), (1, 5), (2, 5), (3, 5), (4, 5), (3, 10), (7, 10), (9, 10)]);
    final v = n * 100 ~/ d;
    var w = v + rnd(r, -30, 30);
    if (w == v || w <= 0) w = v + 7;
    final s = dec(w, 2);
    return choiceQ(r, '${waGwa(fr(n, d))} $s 중 더 큰 수는?', w > v ? s : fr(n, d), [w > v ? fr(n, d) : s], '${fr(n, d)} = ${dec(v, 2)}', count: 2);
  },
  twoStep: (r, i) {
    final d = rnd(r, 3, 12), lo = rnd(r, 1, d - 2), hi = rnd(r, lo + 1, d - 1);
    final m = rnd(r, 2, 5);
    final cnt = hi * m - lo * m - 1;
    return numQ('${fr(lo, d)}보다 크고 ${fr(hi, d)}보다 작은 분수 중에서 분모가 ${d * m}인 분수는 몇 개일까요?', cnt,
        '${waGwa(fr(lo * m, d * m))} ${fr(hi * m, d * m)} 사이: 분자 ${lo * m + 1}부터 ${hi * m - 1}까지 $cnt개');
  },
  speed: (r, i) {
    final b = rnd(r, 2, 9), a = rnd(r, 1, b - 1), k = rnd(r, 2, 9);
    return numQ('${fr(a, b)} = □/${b * k}', a * k, '${a * k}');
  },
  speedSeconds: 5,
);

final ElemUnit unitG5Reduce = ElemUnit(
  id: 'g5-reduce',
  grade: 5,
  term: 1,
  title: '약분과 통분',
  achievementCodes: const ['6수01-06', '6수01-07', '6수01-12'],
  trees: [_g5Reduce, _g5Common],
  applied: _g5ReduceApplied,
);

// ─────────────────────────────────────────────────────────────
// 5. 분수의 덧셈과 뺄셈 (분모가 다른 분수)
// ─────────────────────────────────────────────────────────────

/// 서로 다른 두 분모.
(int, int) twoDens(Random r) {
  final d1 = rnd(r, 2, 10);
  var d2 = rnd(r, 2, 12);
  if (d2 == d1) d2 = d1 + rnd(r, 1, 3);
  return (d1, d2);
}

final ElemTree _g5FracAddP = conceptTree(
  id: '초5-분덧-01',
  title: '분모가 다른 진분수의 덧셈과 뺄셈',
  codes: const ['6수01-08'],
  summary: '통분해서 분모를 같게 한 뒤 분자끼리 계산하고 기약분수로 나타내요.',
  legacy: const ['add_18', 'sub_18'],
  intro: introScreen('1/2 L와 1/3 L를 합하면 몇 L일까요?', figure: const ElemFractionFigure(5, 6)),
  teach: [
    talk('통분해서 더하기', '1/2 + 1/3은요?', '6으로 통분하면 3/6 + 2/6 = 5/6이에요.', figure: const ElemFractionFigure(5, 6)),
    talk('뺄셈도 같아요', '3/4 − 1/6은요?', '12로 통분하면 9/12 − 2/12 = 7/12이에요.'),
    talk('답은 기약분수로', '1/4 + 1/12 = 4/12는요?', '약분해서 1/3로 나타내요.'),
  ],
  core: coreScreen('통분 → 분자끼리 계산 → 약분', '분모의 최소공배수로 통분하면 편해요.'),
  check: checkScreen('1/2 + 1/4 = ?', const ['2/6', '3/4', '2/4'], 1, '2/4 + 1/4 = 3/4예요.'),
  stages: [
    stage('초5-분덧-01', 'compute', _c, '진분수 덧셈 · 뺄셈', 16, 'E5-FRA-01-C', (r, i) {
      final (d1, d2) = twoDens(r);
      final n1 = rnd(r, 1, d1 - 1), n2 = rnd(r, 1, d2 - 1);
      final l = lcmInt(d1, d2);
      final v1 = n1 * l ~/ d1, v2 = n2 * l ~/ d2;
      if (i.isEven || v1 == v2) {
        return fracAnyQ(r, '${fr(n1, d1)} + ${fr(n2, d2)} = ?', v1 + v2, l, '${fr(v1, l)} + ${fr(v2, l)} = ${fr(v1 + v2, l)} → ${frMixedS(v1 + v2, l)}');
      }
      final (hi, lo, hv, lv) = v1 > v2 ? (fr(n1, d1), fr(n2, d2), v1, v2) : (fr(n2, d2), fr(n1, d1), v2, v1);
      return fracAnyQ(r, '$hi − $lo = ?', hv - lv, l, '${fr(hv, l)} − ${fr(lv, l)} = ${fr(hv - lv, l)} → ${frS(hv - lv, l)}');
    }),
    ...upperWordStages('초5-분덧-01', 'E5-FRA-01', (r, i) {
      final (d1, d2) = twoDens(r);
      final n1 = rnd(r, 1, d1 - 1), n2 = rnd(r, 1, d2 - 1);
      final l = lcmInt(d1, d2);
      final v1 = n1 * l ~/ d1, v2 = n2 * l ~/ d2;
      final a = fr(n1, d1), b = fr(n2, d2);
      if (i % 3 != 2 || v1 == v2) {
        final sum = v1 + v2;
        if (sum > l) {
          return WordSpec(
            prompt: '물통에 물이 $a L 있었는데 $b L를 더 부었어요. 물은 모두 몇 L일까요? 가분수로 답하세요.',
            answer: frS(sum, l),
            explanation: '$a + $b = ${frS(sum, l)}',
            expr: '$a + $b',
            wrongExprs: [if (v1 > v2) '$a − $b' else '$b − $a', '$a × $b', '1 − $a'],
            figure: ElemFractionFigure(sum % l, l, wholes: sum ~/ l),
            hint: '통분해서 더해요.',
          );
        }
        return WordSpec(
          prompt: '피자를 언니가 $a, 동생이 $b 먹었어요. 두 사람이 먹은 피자는 전체의 얼마일까요?',
          answer: frS(sum, l),
          explanation: '${fr(v1, l)} + ${fr(v2, l)} = ${frS(sum, l)}',
          expr: '$a + $b',
          wrongExprs: ['1 − $b', '$a × $b', '1 − $a'],
          figure: ElemFractionFigure(sum, l, shape: ElemFracShape.circle),
          hint: '분모의 최소공배수로 통분해요.',
        );
      }
      final (hi, lo, hv, lv) = v1 > v2 ? (a, b, v1, v2) : (b, a, v2, v1);
      return WordSpec(
        prompt: '리본 $hi m 중에서 $lo m를 잘라 썼어요. 남은 리본은 몇 m일까요?',
        answer: frS(hv - lv, l),
        explanation: '${fr(hv, l)} − ${fr(lv, l)} = ${frS(hv - lv, l)}',
        expr: '$hi − $lo',
        wrongExprs: ['$hi + $lo', '$lo − $hi', '1 − $lo'],
        figure: ElemFractionFigure(hv, l),
        hint: '남은 길이는 빼요.',
      );
    }),
  ],
);

final ElemTree _g5FracAddM = conceptTree(
  id: '초5-분덧-02',
  title: '분모가 다른 대분수의 덧셈과 뺄셈',
  codes: const ['6수01-08'],
  summary: '자연수끼리, 분수끼리 계산하거나 가분수로 바꾸어 계산해요.',
  legacy: const ['add_19', 'sub_19'],
  intro: introScreen('1과 1/2 + 2와 1/3은 어떻게 계산할까요?'),
  teach: [
    talk('자연수끼리, 분수끼리', '1과 1/2 + 2와 1/3은요?', '자연수 1 + 2 = 3, 분수 3/6 + 2/6 = 5/6, 모두 3과 5/6이에요.'),
    talk('받아내림', '3과 1/4 − 1과 2/3은요?', '통분하면 3과 3/12 − 1과 8/12. 3/12에서 8/12를 뺄 수 없어 2와 15/12로 바꾸면 1과 7/12예요.'),
  ],
  core: coreScreen('통분 → 자연수끼리 · 분수끼리 → 받아올림·받아내림', '가분수로 바꾸어 계산해도 같아요.'),
  check: checkScreen('1과 1/2 + 1과 1/4 = ?', const ['2와 3/4', '2와 2/6', '3과 1/4'], 0, '2와 2/4 + 1/4 = 2와 3/4예요.'),
  stages: [
    stage('초5-분덧-02', 'compute', _c, '대분수 덧셈 · 뺄셈', 20, 'E5-FRA-02-C', (r, i) {
      final (d1, d2) = twoDens(r);
      final w1 = rnd(r, 1, 6), w2 = rnd(r, 1, 5), n1 = rnd(r, 1, d1 - 1), n2 = rnd(r, 1, d2 - 1);
      final l = lcmInt(d1, d2);
      final x = (w1 * d1 + n1) * (l ~/ d1), y = (w2 * d2 + n2) * (l ~/ d2);
      final a = mixed(w1, n1, d1), b = mixed(w2, n2, d2);
      if (i.isEven || x == y) {
        return fracAnyQ(r, '$a + $b = ?', x + y, l, '통분: ${toMixed(x, l)} + ${toMixed(y, l)} = ${frMixedS(x + y, l)}');
      }
      final (hi, lo, hv, lv) = x > y ? (a, b, x, y) : (b, a, y, x);
      return fracAnyQ(r, '$hi − $lo = ?', hv - lv, l, '통분: ${toMixed(hv, l)} − ${toMixed(lv, l)} = ${frMixedS(hv - lv, l)}');
    }),
  ],
);

final ElemTree _g5FracAddApplied = appliedTree(
  id: '초5-분덧-응용',
  title: '분모가 다른 분수의 덧셈과 뺄셈 응용·심화',
  codes: const ['6수01-08'],
  summary: '□가 있는 식, 어떤 수, 세 분수의 계산, 일한 양 문제를 풀어요.',
  legacy: const ['add_19', 'sub_19'],
  remember: '통분 → 계산 → 약분',
  core: '전체 일의 양은 1로 생각해요.',
  typePrefix: 'E5-FRAX',
  titles: const ['□ 안의 분수', '어떤 수 구하기', '세 분수의 계산', '일한 양', '시간 단축 도전'],
  blank: (r, i) {
    final (d1, d2) = twoDens(r);
    final n1 = rnd(r, 1, d1 - 1), n2 = rnd(r, 1, d2 - 1);
    final l = lcmInt(d1, d2);
    final s = n1 * l ~/ d1 + n2 * l ~/ d2;
    return strQ('${fr(n1, d1)} + □ = ${frS(s, l)}', fr(n2, d2), '${frS(s, l)} − ${fr(n1, d1)} = ${fr(n2, d2)}');
  },
  reverse: (r, i) {
    final (d1, d2) = twoDens(r);
    final n1 = rnd(r, 1, d1 - 1), n2 = rnd(r, 1, d2 - 1);
    final l = lcmInt(d1, d2);
    final s = n1 * l ~/ d1 + n2 * l ~/ d2;
    return fracAnyQ(r, '어떤 수에서 ${eulReul(fr(n2, d2))} 뺐더니 ${iGa(fr(n1, d1))} 되었어요. 어떤 수는?', s, l, '${fr(n1, d1)} + ${fr(n2, d2)} = ${frMixedS(s, l)}');
  },
  mix: (r, i) {
    final d1 = pick(r, const [2, 3, 4]), d2 = pick(r, const [5, 6]), d3 = pick(r, const [8, 9, 10, 12]);
    final n1 = rnd(r, 1, d1 - 1), n2 = rnd(r, 1, d2 - 1), n3 = rnd(r, 1, d3 - 1);
    final l = lcmInt(lcmInt(d1, d2), d3);
    final s = n1 * l ~/ d1 + n2 * l ~/ d2 + n3 * l ~/ d3;
    return fracAnyQ(r, '${fr(n1, d1)} + ${fr(n2, d2)} + ${fr(n3, d3)} = ?', s, l, '${euro(l)} 통분하면 ${fr(s, l)} = ${frMixedS(s, l)}');
  },
  twoStep: (r, i) {
    final a = rnd(r, 2, 9);
    var b = rnd(r, 2, 12);
    if (b == a) b = a + 1;
    final l = lcmInt(a, b);
    final day = l ~/ a + l ~/ b;
    return fracAnyQ(r, '어떤 일을 하루에 형은 전체의 ${fr(1, a)}, 동생은 ${fr(1, b)}만큼 해요. 둘이 함께 하루 동안 하는 일은 전체의 얼마일까요?', day, l,
        '${fr(1, a)} + ${fr(1, b)} = ${frMixedS(day, l)}');
  },
  speed: (r, i) {
    final d = rnd(r, 2, 12);
    final k = rnd(r, 2, 5);
    return strQ('${fr(1, d)} + ${fr(1, d * k)} = ?', frS(k + 1, d * k), frS(k + 1, d * k));
  },
  speedSeconds: 8,
);

final ElemUnit unitG5FracAdd = ElemUnit(
  id: 'g5-fracadd',
  grade: 5,
  term: 1,
  title: '분수의 덧셈과 뺄셈',
  achievementCodes: const ['6수01-08'],
  trees: [_g5FracAddP, _g5FracAddM],
  applied: _g5FracAddApplied,
);

// ─────────────────────────────────────────────────────────────
// 6. 다각형의 둘레와 넓이
// ─────────────────────────────────────────────────────────────

const List<(double, double)> kRhomPts = [(0.5, 0), (1, 0.5), (0.5, 1), (0, 0.5)];

final ElemTree _g5Perim = conceptTree(
  id: '초5-넓이-01',
  title: '둘레와 직사각형의 넓이',
  codes: const ['6수03-11', '6수03-12', '6수03-13'],
  summary: '도형의 둘레를 구하고, 1cm², 1m², 1km²를 알고 직사각형·정사각형의 넓이를 구해요.',
  legacy: const ['E-QUAD-01', 'E-QUAD-02', 'E-QUAD-03', 'E-QUAD-04'],
  intro: introScreen('가로 5cm, 세로 3cm인 직사각형 안에 1cm² 정사각형이 몇 개 들어갈까요?', figure: const ElemArrayFigure(3, 5)),
  teach: [
    talk('둘레', '직사각형의 둘레는요?', '(가로 + 세로) × 2예요. 정사각형은 (한 변) × 4예요.',
        figure: const ElemPolyFigure(kRectPts, sideLabels: ['5cm', '3cm', '', ''])),
    talk('넓이 단위', '1cm²는요?', '한 변이 1cm인 정사각형의 넓이예요. 1제곱센티미터라고 읽어요.', figure: const ElemArrayFigure(3, 5)),
    talk('직사각형의 넓이', '1cm²가 몇 개인지 세지 않고 구하려면요?', '(가로) × (세로)예요. 5 × 3 = 15cm²예요.'),
    talk('큰 넓이 단위', '1m²와 1km²는요?', '1m² = 10000cm², 1km² = 1000000m²예요.', why: '1m = 100cm라서 100 × 100 = 10000이에요.'),
  ],
  core: coreScreen('직사각형 넓이 = 가로 × 세로, 정사각형 넓이 = 한 변 × 한 변', '1m² = 10000cm², 1km² = 1000000m²'),
  check: checkScreen('한 변이 6cm인 정사각형의 넓이는?', const ['24cm²', '36cm²', '12cm²'], 1, '6 × 6 = 36cm²예요.'),
  stages: [
    stage('초5-넓이-01', 'compute', _c, '둘레 · 넓이 구하기', 12, 'E5-AREA-01-C', (r, i) {
      final w = rnd(r, 3, 25), h = rnd(r, 2, 20), s = rnd(r, 2, 20);
      return switch (i % 5) {
        0 => numQ('가로 ${w}cm, 세로 ${h}cm인 직사각형의 둘레는 몇 cm일까요?', 2 * (w + h), '($w + $h) × 2 = ${2 * (w + h)} cm',
            figure: ElemPolyFigure(kRectPts, sideLabels: ['${w}cm', '${h}cm', '', ''])),
        1 => numQ('가로 ${w}cm, 세로 ${h}cm인 직사각형의 넓이는 몇 cm²일까요?', w * h, '${times(w, h)} = ${w * h} cm²',
            figure: ElemPolyFigure(kRectPts, sideLabels: ['${w}cm', '${h}cm', '', ''])),
        2 => numQ('한 변이 ${s}cm인 정사각형의 넓이는 몇 cm²일까요?', s * s, '${times(s, s)} = ${s * s} cm²',
            figure: ElemPolyFigure(kSquarePts, sideLabels: ['${s}cm', '', '', ''])),
        3 => numQ('넓이가 ${w * h}cm²이고 가로가 ${w}cm인 직사각형의 세로는 몇 cm일까요?', h, '${divide(w * h, w)} = $h cm'),
        _ => () {
            final m = rnd(r, 2, 30);
            return i % 10 == 4
                ? numQ('$m m²는 몇 cm²일까요?', m * 10000, '1 m² = 10000 cm², ${times(m, 10000)} = ${m * 10000} cm²')
                : numQ('가로 ${m}m, 세로 ${s}m인 꽃밭의 넓이는 몇 m²일까요?', m * s, '${times(m, s)} = ${m * s} m²');
          }(),
      };
    }),
  ],
);

final ElemTree _g5AreaPT = conceptTree(
  id: '초5-넓이-02',
  title: '평행사변형과 삼각형의 넓이',
  codes: const ['6수03-14'],
  summary: '평행사변형은 잘라 붙여 직사각형으로, 삼각형은 두 개를 붙여 평행사변형으로 바꾸어 넓이를 구해요.',
  legacy: const ['E-QUAD-05', 'E-QUAD-06', 'E-QUAD-07', 'E-QUAD-08', 'E-TRM-01', 'E-TRM-02', 'E-TRM-03', 'E-TRM-04', 'E-TRM-05'],
  intro: introScreen('평행사변형의 한쪽을 잘라 옮기면 어떤 모양이 될까요?',
      figure: const ElemPolyFigure(kParaPts, extra: [((0.25, 0.1), (0.25, 0.9))])),
  teach: [
    talk('밑변과 높이', '평행사변형의 높이는요?', '평행한 두 밑변 사이의 거리예요. 점선처럼 밑변에 수직으로 재요.',
        figure: const ElemPolyFigure(kParaPts, sideLabels: ['', '', '밑변', ''], extra: [((0.25, 0.1), (0.25, 0.9))])),
    talk('평행사변형의 넓이', '잘라 붙이면요?', '직사각형이 돼요. 넓이 = 밑변 × 높이예요.'),
    talk('삼각형의 넓이', '똑같은 삼각형 두 개를 붙이면요?', '평행사변형이 되니 삼각형 넓이 = 밑변 × 높이 ÷ 2예요.',
        figure: const ElemPolyFigure(kAcuteTriPts, extra: [((0.5, 0), (0.5, 1))])),
  ],
  core: coreScreen('평행사변형 = 밑변 × 높이, 삼각형 = 밑변 × 높이 ÷ 2', '밑변과 높이가 같으면 모양이 달라도 넓이가 같아요.'),
  check: checkScreen('밑변 8cm, 높이 5cm인 삼각형의 넓이는?', const ['40cm²', '20cm²', '13cm²'], 1, '8 × 5 ÷ 2 = 20cm²예요.'),
  stages: [
    stage('초5-넓이-02', 'compute', _c, '평행사변형 · 삼각형', 12, 'E5-AREA-02-C', (r, i) {
      final b = rnd(r, 3, 25), h = rnd(r, 2, 20);
      final bt = b.isOdd && h.isOdd ? b + 1 : b;
      return switch (i % 4) {
        0 => numQ('밑변 ${b}cm, 높이 ${h}cm인 평행사변형의 넓이는 몇 cm²일까요?', b * h, '${times(b, h)} = ${b * h}',
            figure: ElemPolyFigure(kParaPts, sideLabels: ['', '', '${b}cm', ''], extra: const [((0.25, 0.1), (0.25, 0.9))])),
        1 => numQ('밑변 ${bt}cm, 높이 ${h}cm인 삼각형의 넓이는 몇 cm²일까요?', bt * h ~/ 2, '${times(bt, h)} ÷ 2 = ${bt * h ~/ 2}',
            figure: ElemPolyFigure(kAcuteTriPts, sideLabels: ['', '${bt}cm', ''], extra: const [((0.5, 0), (0.5, 1))])),
        2 => numQ('넓이가 ${b * h}cm²이고 밑변이 ${b}cm인 평행사변형의 높이는 몇 cm일까요?', h, '${divide(b * h, b)} = $h'),
        _ => numQ('넓이가 ${bt * h ~/ 2}cm²이고 높이가 ${h}cm인 삼각형의 밑변은 몇 cm일까요?', bt, '${bt * h ~/ 2} × 2 ÷ $h = $bt'),
      };
    }),
  ],
);

final ElemTree _g5AreaRT = conceptTree(
  id: '초5-넓이-03',
  title: '마름모와 사다리꼴의 넓이',
  codes: const ['6수03-14'],
  summary: '마름모는 두 대각선, 사다리꼴은 윗변·아랫변·높이로 넓이를 구해요.',
  legacy: const ['E-QUAD-09', 'E-QUAD-10', 'E-QUAD-11', 'E-QUAD-12', 'E-QUAD-13', 'E-QUAD-14'],
  intro: introScreen('마름모를 둘러싼 직사각형과 마름모의 넓이는 어떤 관계일까요?',
      figure: const ElemPolyFigure(kRhomPts, extra: [((0.5, 0), (0.5, 1)), ((0, 0.5), (1, 0.5))])),
  teach: [
    talk('마름모의 넓이', '마름모를 둘러싼 직사각형은요?', '마름모 넓이는 그 직사각형의 반, 곧 (한 대각선) × (다른 대각선) ÷ 2예요.',
        figure: const ElemPolyFigure(kRhomPts, extra: [((0.5, 0), (0.5, 1)), ((0, 0.5), (1, 0.5))])),
    talk('사다리꼴의 넓이', '똑같은 사다리꼴을 뒤집어 붙이면요?', '평행사변형이 돼요. 넓이 = (윗변 + 아랫변) × 높이 ÷ 2예요.',
        figure: const ElemPolyFigure(kTrapPts, sideLabels: ['윗변', '', '아랫변', ''], extra: [((0.25, 0.1), (0.25, 0.9))])),
  ],
  core: coreScreen('마름모 = 대각선 × 대각선 ÷ 2, 사다리꼴 = (윗변 + 아랫변) × 높이 ÷ 2', '여러 도형으로 나누어 구해도 돼요.'),
  check: checkScreen('두 대각선이 6cm, 10cm인 마름모의 넓이는?', const ['60cm²', '30cm²', '16cm²'], 1, '6 × 10 ÷ 2 = 30cm²예요.'),
  stages: [
    stage('초5-넓이-03', 'compute', _c, '마름모 · 사다리꼴', 14, 'E5-AREA-03-C', (r, i) {
      final p = rnd(r, 2, 20) * 2, q = rnd(r, 2, 20);
      final top = rnd(r, 2, 15), bot = top + rnd(r, 1, 12) * 2, h = rnd(r, 2, 15);
      final hh = (top + bot).isOdd && h.isOdd ? h + 1 : h;
      return switch (i % 3) {
        0 => numQ('두 대각선이 ${p}cm, ${q}cm인 마름모의 넓이는 몇 cm²일까요?', p * q ~/ 2, '${times(p, q)} ÷ 2 = ${p * q ~/ 2}',
            figure: const ElemPolyFigure(kRhomPts, extra: [((0.5, 0), (0.5, 1)), ((0, 0.5), (1, 0.5))])),
        1 => numQ('윗변 ${top}cm, 아랫변 ${bot}cm, 높이 ${hh}cm인 사다리꼴의 넓이는 몇 cm²일까요?', (top + bot) * hh ~/ 2,
            '($top + $bot) × $hh ÷ 2 = ${(top + bot) * hh ~/ 2}',
            figure: ElemPolyFigure(kTrapPts, sideLabels: ['${top}cm', '', '${bot}cm', ''], extra: const [((0.25, 0.1), (0.25, 0.9))])),
        _ => numQ('넓이가 ${p * q ~/ 2}cm²인 마름모의 한 대각선이 ${p}cm예요. 다른 대각선은 몇 cm일까요?', q, '${p * q ~/ 2} × 2 ÷ $p = $q'),
      };
    }),
    ...upperWordStages('초5-넓이-03', 'E5-AREA-03', (r, i) {
      final w = rnd(r, 4, 30), h = rnd(r, 3, 20), cw = rnd(r, 1, 3), ch = rnd(r, 1, 2);
      if (i % 2 == 0) {
        return WordSpec(
          prompt: '가로 ${w}m, 세로 ${h}m인 텃밭에 폭 ${cw}m인 길을 가로질러 하나 냈어요(길은 세로 방향). 길을 뺀 텃밭의 넓이는 몇 m²일까요?',
          answer: '${(w - cw) * h}',
          explanation: '($w − $cw) × $h = ${(w - cw) * h}',
          expr: '($w − $cw) × $h',
          wrongExprs: ['$w × $h − $cw', '($w + $h) × 2 − $cw', '$w × ($h − $cw)'],
          figure: ElemPolyFigure(kRectPts, sideLabels: ['${w}m', '${h}m', '', ''], extra: const [((0.45, 0.15), (0.45, 0.85))]),
          hint: '길을 빼고 남은 땅을 붙이면 직사각형이 돼요.',
        );
      }
      final b = rnd(r, 4, 20) * 2;
      return WordSpec(
        prompt: '밑변이 ${b}m, 높이가 ${h + ch}m인 삼각형 모양 잔디밭이 있어요. 잔디밭의 넓이는 몇 m²일까요?',
        answer: '${b * (h + ch) ~/ 2}',
        explanation: '$b × ${h + ch} ÷ 2 = ${b * (h + ch) ~/ 2}',
        expr: '$b × ${h + ch} ÷ 2',
        wrongExprs: ['$b × ${h + ch}', '($b + ${h + ch}) × 2', '$b + ${h + ch} ÷ 2'],
        figure: ElemPolyFigure(kAcuteTriPts, sideLabels: ['', '${b}m', ''], extra: const [((0.5, 0), (0.5, 1))]),
        hint: '삼각형은 ÷ 2를 잊지 마요.',
      );
    }),
  ],
);

final ElemTree _g5AreaApplied = appliedTree(
  id: '초5-넓이-응용',
  title: '다각형의 둘레와 넓이 응용·심화',
  codes: const ['6수03-11', '6수03-12', '6수03-13', '6수03-14'],
  summary: '넓이가 같은 도형, 둘레로 넓이 구하기, 단위 바꾸기, 복잡한 도형의 넓이를 풀어요.',
  legacy: const ['E-QUAD-15', 'E-TRM-06', 'E-TRM-07', 'E-TRM-08', 'E-TRM-09', 'E-TRM-10'],
  remember: '넓이 = 밑변 × 높이 (÷ 2)',
  core: '복잡한 도형은 나누거나 큰 도형에서 빼요.',
  typePrefix: 'E5-AREAX',
  titles: const ['□ 안의 길이', '둘레로 넓이', '넓이 단위', '빼서 구하기', '시간 단축 도전'],
  blank: (r, i) {
    final b = rnd(r, 2, 15) * 2, h = rnd(r, 2, 20);
    return numQ('삼각형: □ × $h ÷ 2 = ${b * h ~/ 2}', b, '${b * h ~/ 2} × 2 ÷ $h = $b');
  },
  reverse: (r, i) {
    final s = rnd(r, 2, 30);
    return i.isEven
        ? numQ('둘레가 ${4 * s}cm인 정사각형의 넓이는 몇 cm²일까요?', s * s, '한 변 ${4 * s} ÷ 4 = $s, ${times(s, s)} = ${s * s}')
        : numQ('넓이가 ${s * s}cm²인 정사각형의 둘레는 몇 cm일까요?', 4 * s, '한 변 $s, ${times(s, 4)} = ${4 * s}');
  },
  mix: (r, i) {
    final k = rnd(r, 2, 90);
    return switch (i % 3) {
      0 => numQ('$k km²는 몇 m²일까요?', k * 1000000, '1km² = 1000000m²'),
      1 => numQ('${k * 10000}cm²는 몇 m²일까요?', k, '10000cm² = 1m²'),
      _ => numQ('가로 ${k}00m, 세로 1km인 땅의 넓이는 몇 m²일까요?', k * 100 * 1000, '1km = 1000m, ${k * 100} × 1000 = ${k * 100000}'),
    };
  },
  twoStep: (r, i) {
    final w = rnd(r, 6, 20), h = rnd(r, 5, 15), cw = rnd(r, 1, w - 3), chh = rnd(r, 1, h - 3);
    return numQ('가로 ${w}cm, 세로 ${h}cm인 직사각형의 한 귀퉁이에서 가로 ${cw}cm, 세로 ${chh}cm인 직사각형을 잘라 냈어요. 남은 넓이는 몇 cm²일까요?',
        w * h - cw * chh, '${w * h} − ${cw * chh} = ${w * h - cw * chh}');
  },
  speed: (r, i) {
    final b = rnd(r, 2, 15), h = rnd(r, 2, 15);
    return numQ('평행사변형 밑변 $b, 높이 $h → 넓이 □', b * h, '${b * h}');
  },
  speedSeconds: 5,
);

final ElemUnit unitG5Area = ElemUnit(
  id: 'g5-area',
  grade: 5,
  term: 1,
  title: '다각형의 둘레와 넓이',
  achievementCodes: const ['6수03-11', '6수03-12', '6수03-13', '6수03-14'],
  trees: [_g5Perim, _g5AreaPT, _g5AreaRT],
  applied: _g5AreaApplied,
);
