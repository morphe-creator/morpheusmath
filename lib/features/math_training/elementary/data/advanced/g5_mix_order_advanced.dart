/// 초5 「자연수의 혼합 계산」(대단원 `g5-mix`, 저장 기준 `초5-혼합-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 상위 문제집(디딤돌 기본+응용 · 쎈 B/C · 최상위S · 최상위)의 **사고 패턴만** 참고해 숫자·상황이 바뀌는
/// 자체 생성기로 만들었다(문항을 옮겨 오지 않는다). 모든 답은 깔끔한 자연수(0 포함)이고,
/// 중간 계산도 나누어떨어지며 음수가 생기지 않는다. 각 문항은 [ElemAdvancedItem.facts] ·
/// [ElemAdvancedItem.bound]로 검증 식을 함께 낸다(테스트가 독립 계산기로 다시 확인한다).
///
/// 체감 난이도 순서(2026-12-01 재정렬):
/// - Lv 2 응용: 간단한 □ 거꾸로 구하기 · 3항 혼합식 활용 · 2단계 실생활 문장제
/// - Lv 3 심화: **항 4개 식에 괄호 두 곳(여는 · 닫는 자리) 직접 넣기** · 약속 기호(한 번 적용 · □ 역산) · 조건이 겹친 문장제
/// - Lv 4 최상위: 약속 기호 중첩 `(가 ★ 나) ★ 다` · 두 약속 기호 조합 · 약속 기호 역산 응용 ·
///   항 4개 식의 기호 · 괄호로 가장 큰/작은 값 만들기 · 수 카드 최대 · 다단계 사고력 문장제
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_mix_order_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_paren_problem.dart';

const String _m = '−';
const String _x = '×';
const String _d = '÷';

String _ye(Object v) => yeyo('$v');

/// 생성기 안에서 쓰는 작은 계산기: + − × ÷ 와 괄호. 나누어떨어지지 않거나 음수가 되면 null.
int? g5MixEval(String expr) => elemIntEval(expr);

ElemAdvancedItem _num(String prompt, int answer, String explanation, List<String> facts,
        {ElemFigure? figure, List<String> bound = const [], bool boundMax = true}) =>
    ElemAdvancedItem(
      numQ(prompt, answer, explanation, figure: figure),
      facts: facts,
      bound: bound,
      boundMax: boundMax,
    );

List<List<int>> _perms(List<int> xs) {
  if (xs.length <= 1) return [List.of(xs)];
  final out = <List<int>>[];
  for (var i = 0; i < xs.length; i++) {
    final rest = [...xs]..removeAt(i);
    for (final p in _perms(rest)) {
      out.add([xs[i], ...p]);
    }
  }
  return out;
}

String _fill(String pattern, List<int> nums) {
  var k = 0;
  return pattern.replaceAllMapped(RegExp('□'), (_) => '${nums[k++]}');
}

List<int> _cards(Random r, int n) {
  final pool = [for (var v = 2; v <= 9; v++) v]..shuffle(r);
  return pool.sublist(0, n)..sort();
}

// ─────────────────────────────────────────────────────────────
// 약속 기호
// ─────────────────────────────────────────────────────────────

/// 약속 기호 한 가지: `가 ★ 나 = <rule>`.
class _Rule {
  const _Rule(this.rule);

  /// 가 · 나가 들어간 식(예: `가 + 나 × 가`).
  final String rule;

  /// 가 = [a], 나 = [b]를 넣은 식 글.
  String fill(Object a, Object b) =>
      rule.replaceAllMapped(RegExp('[가나]'), (m) => m[0] == '가' ? '$a' : '$b');

  int? apply(int a, int b) => elemIntEval(fill(a, b));
}

const List<_Rule> _rules = [
  _Rule('가 + 나 $_x 가'),
  _Rule('가 $_x 나 $_m 나'),
  _Rule('(가 + 나) $_x 가'),
  _Rule('가 $_x 가 $_m 나'),
  _Rule('가 $_x 2 + 나'),
  _Rule('(가 $_m 나) $_x 나'),
  _Rule('가 $_x 나 + 가'),
];

/// 「가 + 나 × 가」로 / 「가 × 2 + 나」로처럼 받침에 맞는 조사.
String _ro(String rule) => euro(rule.substring(rule.length - 1)).substring(1);

String _promise(String sym, _Rule rule) => '가 $sym 나를 「${rule.rule}」${_ro(rule.rule)} 약속할 때,';

// ─────────────────────────────────────────────────────────────
// 괄호 두 곳 고르기(항 4개)
// ─────────────────────────────────────────────────────────────

const List<List<String>> _parenOps = [
  ['+', _x, _m],
  [_m, _x, '+'],
  [_x, '+', _x],
  ['+', _x, '+'],
  [_x, _m, '+'],
  ['+', _d, _x],
  [_x, '+', _d],
  ['+', _x, _d],
];

/// 괄호를 한 쌍 넣어 [target]을 만드는 문항. 괄호가 없을 때 값 ≠ 목표값, 정답 자리가 하나 이상임을 확인한다.
ElemAdvancedItem g5MixParenItem(Random r, int variant) {
  ElemParenProblem? fallback;
  for (var attempt = 0; attempt < 4000; attempt++) {
    final ops = _parenOps[(variant + (attempt ~/ 400)) % _parenOps.length];
    final terms = [for (var k = 0; k < 4; k++) rnd(r, 2, 12)];
    final plain = ElemParenProblem.render(terms, ops, null, null);
    final plainValue = elemIntEval(plain);
    if (plainValue == null) continue;
    final pairs = ElemParenProblem.validPairs(4);
    final (o, c) = pairs[r.nextInt(pairs.length)];
    final target = elemIntEval(ElemParenProblem.render(terms, ops, o, c));
    if (target == null || target == 0 || target == plainValue || target > 300) continue;
    final answer = ElemParenProblem.render(terms, ops, o, c);
    final sols = [
      for (final (so, sc) in pairs)
        if (elemIntEval(ElemParenProblem.render(terms, ops, so, sc)) == target) (so, sc),
    ];
    final others = [
      for (final (so, sc) in sols)
        if (!(so == o && sc == c)) ElemParenProblem.render(terms, ops, so, sc),
    ];
    final p = ElemParenProblem(
      terms: terms,
      ops: ops,
      target: target,
      open: o,
      close: c,
      prompt: '식 $plain에 괄호를 한 쌍 넣어 계산 결과가 ${iGa(target)} 되게 하려고 한다. '
          '여는 괄호 ( 자리와 닫는 괄호 ) 자리를 차례로 눌러 식을 완성하시오.',
      explanation: '$answer = ${_ye(target)}. 계산 순서: ${ElemParenProblem.steps(terms, ops, o, c)}. '
          '괄호가 없으면 $plain = ${_ye(plainValue)}.'
          '${others.isEmpty ? '' : ' 참고로 ${others.join(', ')}도 계산 결과가 ${_ye(target)}. 이런 자리도 모두 정답이에요.'}',
    );
    if (sols.length > 1 && attempt < 3000) {
      fallback ??= p;
      continue;
    }
    return _parenItem(p);
  }
  return _parenItem(fallback!);
}

ElemAdvancedItem _parenItem(ElemParenProblem p) => ElemAdvancedItem(
      p,
      facts: [
        '${p.answer} = ${p.target}',
        '${p.plain} != ${p.target}',
      ],
    );

// ─────────────────────────────────────────────────────────────
// Lv 2 응용: 간단한 □ 역산 · 3항 혼합식 활용 · 2단계 실생활 문장제
// ─────────────────────────────────────────────────────────────

ElemAdvancedItem g5MixLv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final a = rnd(r, 3, 9), x = rnd(r, 3, 15), c = rnd(r, 10, 60);
      final res = c + a * x;
      return _num(
        '$c + $a $_x □ = $res에서 □ 안에 알맞은 수를 구하시오.',
        x,
        '$a $_x □를 한 덩어리로 봐요. 덩어리 = $res $_m $c = ${a * x}이고, □ = ${a * x} $_d $a = ${_ye(x)}.',
        ['$c + $a $_x $x = $res'],
      );
    case 1:
      final a = rnd(r, 3, 9), q = rnd(r, 4, 15), b = rnd(r, 5, 40);
      final x = a * q + b;
      return _num(
        '(□ $_m $b) $_d $a = $q에서 □ 안에 알맞은 수를 구하시오.',
        x,
        '마지막에 한 ÷ $a부터 거꾸로 풀어요. □ $_m $b = $q $_x $a = ${a * q}, □ = ${a * q} + $b = ${_ye(x)}.',
        ['($x $_m $b) $_d $a = $q'],
      );
    case 2:
      final a = rnd(r, 2, 9), k = rnd(r, 3, 12), big = rnd(r, k + 10, 95);
      final res = big - k;
      return _num(
        '$big $_m □ $_d $a = $res에서 □ 안에 알맞은 수를 구하시오.',
        a * k,
        '□ $_d $a를 한 덩어리로 봐요. 덩어리 = $big $_m $res = $k이고, □ = $k $_x $a = ${_ye(a * k)}.',
        ['$big $_m ${a * k} $_d $a = $res'],
      );
    case 3:
      final x = rnd(r, 5, 40), a = rnd(r, 2, 9), b = rnd(r, 2, 30);
      final res = x * a + b;
      return _num(
        '어떤 수에 ${eulReul(a)} 곱하고 ${eulReul(b)} 더했더니 ${iGa(res)} 되었다. 어떤 수를 구하시오.',
        x,
        '마지막에 한 계산부터 거꾸로 풀어요. $res $_m $b = ${res - b}, ${res - b} $_d $a = ${_ye(x)}.',
        ['$x $_x $a + $b = $res'],
      );
    case 4:
      final a = rnd(r, 2, 9), b = rnd(r, 2, 9), c = rnd(r, 3, 9);
      final v1 = a + b * c, v2 = (a + b) * c;
      return _num(
        '두 식 ㉠ $a + $b $_x $c, ㉡ ($a + $b) $_x $c의 계산 결과의 차를 구하시오.',
        v2 - v1,
        '㉠은 곱셈 먼저: $a + ${b * c} = ${_ye(v1)}. ㉡은 괄호 먼저: ${a + b} $_x $c = ${_ye(v2)}. 차는 $v2 $_m $v1 = ${_ye(v2 - v1)}.',
        ['($a + $b) $_x $c $_m ($a + $b $_x $c) = ${v2 - v1}'],
      );
    case 5:
      final a = rnd(r, 2, 6), b = rnd(r, 2, 5), k = rnd(r, 2, 6);
      final n = a * b * k;
      final v1 = k, v2 = n ~/ a * b;
      return _num(
        '$n $_d ($a $_x $b)와 $n $_d $a $_x $b의 계산 결과의 합을 구하시오.',
        v1 + v2,
        '괄호가 있으면 $a $_x $b = ${eulReul(a * b)} 먼저 해서 $n $_d ${a * b} = ${_ye(v1)}. '
            '괄호가 없으면 앞에서부터 $n $_d $a = ${n ~/ a}, ${n ~/ a} $_x $b = ${_ye(v2)}. 합은 ${_ye(v1 + v2)}.',
        ['$n $_d ($a $_x $b) + $n $_d $a $_x $b = ${v1 + v2}'],
      );
    case 6:
      while (true) {
        final a = rnd(r, 6, 15), b = rnd(r, 3, 8), d = rnd(r, 3, 8), e = rnd(r, 4, 12);
        final c = a * b - d * e;
        if (c < 1 || c > a * b - d) continue;
        return _num(
          '사과가 한 상자에 $a개씩 $b상자 있다. 그중 $c개를 먹고, 남은 사과를 $d명에게 똑같이 나누어 주었다. '
              '한 명이 받은 사과는 몇 개인지 구하시오.',
          e,
          '하나의 식으로 쓰면 ($a $_x $b $_m $c) $_d ${_ye(d)}. 전체 ${a * b}개, 남은 ${a * b - c}개, ${a * b - c} $_d $d = ${_ye(e)}.',
          ['($a $_x $b $_m $c) $_d $d = $e'],
          figure: ElemTableFigure(const ['한 상자', '상자 수', '먹은 수', '사람 수'], [
            ['$a개', '$b상자', '$c개', '$d명'],
          ]),
        );
      }
    case 7:
      final p = rnd(r, 5, 15) * 100, n = rnd(r, 2, 5), q = rnd(r, 2, 8) * 100, m = rnd(r, 2, 6);
      final cost = p * n + q * m;
      final paid = (cost ~/ 1000 + 1 + rnd(r, 0, 2)) * 1000;
      return _num(
        '한 권에 $p원인 공책 $n권과 한 자루에 $q원인 연필 $m자루를 사고 $paid원을 냈다. 거스름돈은 얼마인지 구하시오.',
        paid - cost,
        '물건값을 괄호로 묶어요: $paid $_m ($p $_x $n + $q $_x $m) = $paid $_m $cost = ${paid - cost}(원)이에요.',
        ['$paid $_m ($p $_x $n + $q $_x $m) = ${paid - cost}'],
        figure: ElemTableFigure(const ['공책', '연필', '낸 돈'], [
          ['$p원 × $n권', '$q원 × $m자루', '$paid원'],
        ]),
      );
    case 8:
      final c = rnd(r, 3, 9), s = rnd(r, 2, 4), b = rnd(r, 2, 8);
      final a = c * s;
      return _num(
        '구슬이 한 봉지에 $a개씩 $b봉지 있다. 이 구슬을 한 모둠에 $c개씩 나누어 주면 몇 모둠에게 줄 수 있는지 구하시오.',
        s * b,
        '전체 구슬은 $a $_x $b = ${a * b}개예요. 한 모둠에 $c개씩이니 ${a * b} $_d $c = ${s * b}(모둠)이에요. 식: $a $_x $b $_d $c',
        ['$a $_x $b $_d $c = ${s * b}'],
      );
    default:
      final adult = rnd(r, 8, 20) * 100, diff = rnd(r, 2, 6) * 100, na = rnd(r, 2, 4), nk = rnd(r, 2, 6);
      final kid = adult - diff;
      final total = adult * na + kid * nk;
      return _num(
        '어른 $na명과 어린이 $nk명이 박물관에 갔다. 어른 입장료는 $adult원이고, 어린이 입장료는 어른보다 $diff원 싸다. '
            '입장료는 모두 얼마인지 구하시오.',
        total,
        '어린이 입장료는 $adult $_m $diff = $kid원이에요. $adult $_x $na + ($adult $_m $diff) $_x $nk = ${adult * na} + ${kid * nk} = $total(원)이에요.',
        ['$adult $_x $na + ($adult $_m $diff) $_x $nk = $total'],
      );
  }
}

// ─────────────────────────────────────────────────────────────
// Lv 3 심화: 괄호 두 곳 · 약속 기호(한 번 · 역산) · 조건이 겹친 문장제
// ─────────────────────────────────────────────────────────────

ElemAdvancedItem g5MixLv3(Random r, int i) {
  switch (i % 10) {
    case 0:
    case 1:
    case 2:
    case 3:
      return g5MixParenItem(r, i % 10 * 2 + r.nextInt(2));
    case 4:
    case 5:
      while (true) {
        final rule = _rules[r.nextInt(_rules.length)];
        final a = rnd(r, 2, 12), b = rnd(r, 2, 9);
        final v = rule.apply(a, b);
        if (v == null || v == 0 || v > 200) continue;
        return _num(
          '${_promise('★', rule)} $a ★ $b의 값을 구하시오.',
          v,
          '가 자리에 $a, 나 자리에 ${eulReul(b)} 그대로 넣어요. $a ★ $b = ${rule.fill(a, b)} = ${_ye(v)}. '
              '약속 식 안에서도 괄호 → 곱셈·나눗셈 → 덧셈·뺄셈 순서를 지켜요.',
          ['${rule.fill(a, b)} = $v'],
        );
      }
    case 6:
      // 나 자리 역산: 가 ★ □ = 값.
      switch (r.nextInt(3)) {
        case 0:
          final a = rnd(r, 2, 9), x = rnd(r, 2, 12);
          final res = a + x * a;
          return _num(
            '${_promise('★', _rules[0])} $a ★ □ = ${iGa(res)} 되는 □를 구하시오.',
            x,
            '약속대로 쓰면 $a + □ $_x $a = $res. □ $_x $a = $res $_m $a = ${res - a}, □ = ${res - a} $_d $a = ${_ye(x)}.',
            ['$a + $x $_x $a = $res'],
          );
        case 1:
          final a = rnd(r, 2, 15), x = rnd(r, 2, 30);
          final res = a * 2 + x;
          return _num(
            '${_promise('★', _rules[4])} $a ★ □ = ${iGa(res)} 되는 □를 구하시오.',
            x,
            '약속대로 쓰면 $a $_x 2 + □ = $res. $a $_x 2 = ${a * 2}이니 □ = $res $_m ${a * 2} = ${_ye(x)}.',
            ['$a $_x 2 + $x = $res'],
          );
        default:
          final a = rnd(r, 3, 9), x = rnd(r, 2, 12);
          final res = a * x - x;
          return _num(
            '${_promise('★', _rules[1])} $a ★ □ = ${iGa(res)} 되는 □를 구하시오.',
            x,
            '약속대로 쓰면 $a $_x □ $_m □ = $res. □가 $a번에서 1번 빠졌으니 □ $_x ${a - 1} = $res, □ = $res $_d ${a - 1} = ${_ye(x)}.',
            ['$a $_x $x $_m $x = $res', '$res $_d ${a - 1} = $x'],
          );
      }
    case 7:
      if (r.nextBool()) {
        final x = rnd(r, 4, 30), a = rnd(r, 3, 9);
        final wrong = x + a;
        return _num(
          '어떤 수에 ${eulReul(a)} 곱해야 할 것을 잘못하여 ${eulReul(a)} 더했더니 ${iGa(wrong)} 되었다. 바르게 계산한 값을 구하시오.',
          x * a,
          '먼저 잘못한 계산을 거꾸로 해서 어떤 수를 찾아요: $wrong $_m $a = $x. 바르게 계산하면 $x $_x $a = ${_ye(x * a)}.',
          ['$wrong $_m $a = $x', '$x $_x $a = ${x * a}'],
        );
      }
      final a = rnd(r, 2, 6), k = rnd(r, 2, 12);
      final x = a * k, wrong = x * a;
      return _num(
        '어떤 수를 ${euro(a)} 나누어야 할 것을 잘못하여 ${eulReul(a)} 곱했더니 ${iGa(wrong)} 되었다. 바르게 계산한 값을 구하시오.',
        k,
        '거꾸로 계산해 어떤 수를 찾아요: $wrong $_d $a = $x. 바르게 계산하면 $x $_d $a = ${_ye(k)}.',
        ['$wrong $_d $a = $x', '$x $_d $a = $k'],
      );
    case 8:
      final x = rnd(r, 2, 15), c = rnd(r, 2, 20), a = rnd(r, 3, 9);
      final wrong = (c + x) * a, right = c + x * a;
      return _num(
        '$c + □ $_x $a를 계산해야 하는데 잘못하여 ($c + □) $_x $a로 계산했더니 ${iGa(wrong)} 되었다. 바르게 계산한 값을 구하시오.',
        right,
        '잘못한 식에서 □를 찾아요: $c + □ = $wrong $_d $a = ${c + x}, □ = $x. 바른 식은 $c + $x $_x $a = $c + ${x * a} = ${_ye(right)}.',
        ['$wrong $_d $a $_m $c = $x', '$c + $x $_x $a = $right'],
      );
    default:
      while (true) {
        final a = rnd(r, 6, 15), b = rnd(r, 2, 6), c = rnd(r, 1, 9), d = rnd(r, 3, 9), e = rnd(r, 1, 5);
        final total = a * b + c;
        if (total <= e || (total - e) % d != 0 || e >= d) continue;
        final q = (total - e) ~/ d;
        return _num(
          '귤이 한 상자에 $a개씩 $b상자 있고, 낱개로 $c개가 더 있다. 이 귤을 $d명에게 똑같이 나누어 주었더니 $e개가 남았다. '
              '한 명이 받은 귤은 몇 개인지 구하시오.',
          q,
          '전체 귤은 $a $_x $b + $c = $total개예요. 남은 $e개를 빼면 나누어 준 귤은 ${total - e}개, '
              '한 명은 ${total - e} $_d $d = $q개예요. 하나의 식: ($a $_x $b + $c $_m $e) $_d $d',
          ['($a $_x $b + $c $_m $e) $_d $d = $q'],
        );
      }
  }
}

// ─────────────────────────────────────────────────────────────
// Lv 4 최상위: 약속 기호 중첩 · 두 기호 조합 · 역산 응용 · 기호·괄호 최대/최소 · 수 카드 · 다단계 문장제
// ─────────────────────────────────────────────────────────────

ElemAdvancedItem g5MixLv4(Random r, int i) {
  switch (i % 10) {
    case 0:
      while (true) {
        final rule = [_rules[0], _rules[4], _rules[1], _rules[6]][r.nextInt(4)];
        final a = rnd(r, 2, 6), b = rnd(r, 2, 5), c = rnd(r, 2, 5);
        final inner = rule.apply(a, b);
        if (inner == null || inner == 0) continue;
        final v = rule.apply(inner, c);
        if (v == null || v == 0 || v > 400) continue;
        return _num(
          '${_promise('★', rule)} ($a ★ $b) ★ $c의 값을 구하시오.',
          v,
          '괄호 안의 약속부터 해요. $a ★ $b = ${rule.fill(a, b)} = ${_ye(inner)}. '
              '그다음 $inner ★ $c = ${rule.fill(inner, c)} = ${_ye(v)}.',
          ['${rule.fill(a, b)} = $inner', '${rule.fill(inner, c)} = $v'],
        );
      }
    case 1:
      while (true) {
        final ri = r.nextInt(_rules.length);
        var rj = r.nextInt(_rules.length);
        if (rj == ri) rj = (rj + 1) % _rules.length;
        final star = _rules[ri], ring = _rules[rj];
        final a = rnd(r, 2, 8), b = rnd(r, 2, 6), c = rnd(r, 2, 6);
        final inner = star.apply(a, b);
        if (inner == null || inner == 0 || inner > 60) continue;
        final v = ring.apply(inner, c);
        if (v == null || v == 0 || v > 400) continue;
        return _num(
          '가 ★ 나를 「${star.rule}」${_ro(star.rule)}, 가 ◎ 나를 「${ring.rule}」${_ro(ring.rule)} 약속할 때, '
              '($a ★ $b) ◎ $c의 값을 구하시오.',
          v,
          '★부터 해요: $a ★ $b = ${star.fill(a, b)} = ${_ye(inner)}. '
              '그다음 ◎: $inner ◎ $c = ${ring.fill(inner, c)} = ${_ye(v)}.',
          ['${star.fill(a, b)} = $inner', '${ring.fill(inner, c)} = $v'],
        );
      }
    case 2:
      if (r.nextBool()) {
        // (□ ★ 2) ★ c, 가 ★ 나 = 가 × 나 + 가 → □ × 3 × (c + 1).
        final x = rnd(r, 2, 9), c = rnd(r, 2, 4);
        final inner = x * 2 + x, res = inner * c + inner;
        return _num(
          '${_promise('★', _rules[6])} (□ ★ 2) ★ $c = ${iGa(res)} 되는 □를 구하시오.',
          x,
          '괄호 안을 덩어리로 봐요. 덩어리 ★ $c = 덩어리 $_x $c + 덩어리 = 덩어리 $_x ${c + 1} = $res이니 덩어리 = ${res ~/ (c + 1)}. '
              '□ ★ 2 = □ $_x 2 + □ = □ $_x 3 = $inner이니 □ = $inner $_d 3 = ${_ye(x)}.',
          ['($x $_x 2 + $x) $_x $c + ($x $_x 2 + $x) = $res', '$res $_d ${c + 1} = $inner', '$inner $_d 3 = $x'],
        );
      }
      // a ★ (□ ◎ b), ★: 가 × 2 + 나, ◎: 가 + 나 × 가.
      final a = rnd(r, 2, 12), x = rnd(r, 2, 9), b = rnd(r, 2, 5);
      final inner = x + b * x, res = a * 2 + inner;
      return _num(
        '가 ★ 나를 「${_rules[4].rule}」${_ro(_rules[4].rule)}, 가 ◎ 나를 「${_rules[0].rule}」${_ro(_rules[0].rule)} 약속할 때, '
            '$a ★ (□ ◎ $b) = ${iGa(res)} 되는 □를 구하시오.',
        x,
        '바깥 약속부터 거꾸로 풀어요. $a ★ 덩어리 = $a $_x 2 + 덩어리 = $res이니 덩어리 = $res $_m ${a * 2} = $inner. '
            '□ ◎ $b = □ + $b $_x □ = □ $_x ${b + 1} = $inner이니 □ = $inner $_d ${b + 1} = ${_ye(x)}.',
        ['$a $_x 2 + ($x + $b $_x $x) = $res', '$inner $_d ${b + 1} = $x'],
      );
    case 3:
    case 4:
      // 항 4개 식에 괄호 한 쌍을 넣어 만들 수 있는 가장 큰/작은 값.
      while (true) {
        final ops = _parenOps[r.nextInt(5)];
        final terms = [for (var k = 0; k < 4; k++) rnd(r, 2, 9)];
        final exprs = [
          for (final (o, c) in ElemParenProblem.validPairs(4)) ElemParenProblem.render(terms, ops, o, c),
        ];
        final vals = <String, int>{
          for (final e in exprs)
            e: ?elemIntEval(e),
        };
        if (vals.length < 3) continue;
        final isMax = i % 10 == 3;
        final best = isMax ? vals.values.reduce(max) : vals.values.reduce(min);
        if (vals.values.where((v) => v == best).length != 1) continue;
        final bestExpr = vals.entries.firstWhere((e) => e.value == best).key;
        final plain = ElemParenProblem.render(terms, ops, null, null);
        return _num(
          '식 $plain에 괄호를 한 쌍 넣으려고 한다. 괄호는 두 항 이상을 묶되 식 전체를 묶지 않고, '
              '나누어떨어지지 않거나 뺄 수 없는 식은 생각하지 않는다. 만들 수 있는 계산 결과 중 가장 ${isMax ? '큰' : '작은'} 값을 구하시오.',
          best,
          '괄호를 넣을 수 있는 자리를 모두 따져 봐요. '
              '${[for (final e in vals.entries) '${e.key} = ${e.value}'].join(', ')}. '
              '그중 가장 ${isMax ? '큰' : '작은'} 값은 $bestExpr = ${_ye(best)}.',
          ['$bestExpr = $best'],
          bound: exprs,
          boundMax: isMax,
        );
      }
    case 5:
      // 서로 다른 기호 세 개를 넣어 가장 큰 값.
      while (true) {
        final terms = [for (var k = 0; k < 4; k++) rnd(r, 2, 9)];
        final exprs = <String>[];
        const all = ['+', _m, _x, _d];
        for (final a in all) {
          for (final b in all) {
            for (final c in all) {
              if (a == b || b == c || a == c) continue;
              exprs.add(ElemParenProblem.render(terms, [a, b, c], null, null));
            }
          }
        }
        final vals = <String, int>{
          for (final e in exprs)
            e: ?elemIntEval(e),
        };
        if (vals.length < 4) continue;
        final best = vals.values.reduce(max);
        final bestExpr = vals.entries.firstWhere((e) => e.value == best).key;
        final shown = ElemParenProblem.render(terms, const ['○', '○', '○'], null, null);
        return _num(
          '식 $shown의 ○ 안에 +, $_m, $_x, $_d 중 서로 다른 기호를 하나씩 넣으려고 한다. '
              '계산 결과가 자연수가 되는 식 중에서 가장 큰 값을 구하시오.',
          best,
          '× 는 큰 수끼리, ÷ 는 결과를 작게 만들지 않는 자리에, − 는 작은 수 앞에 두는 게 유리해요. '
              '가능한 식을 비교하면 $bestExpr = ${_ye(best)}.',
          ['$bestExpr = $best'],
          bound: exprs,
        );
      }
    case 6:
      final cards = _cards(r, 4);
      const pattern = '□ $_x □ $_m □ $_x □';
      final exprs = [for (final p in _perms(cards)) _fill(pattern, p)];
      var best = -1;
      var bestExpr = '';
      for (final e in exprs) {
        final v = g5MixEval(e);
        if (v != null && v > best) {
          best = v;
          bestExpr = e;
        }
      }
      return _num(
        '수 카드 ${eulReul(cards.join(', '))} $pattern의 □ 안에 한 번씩 넣어 만들 수 있는 가장 큰 값을 구하시오.',
        best,
        '빼어지는 곱은 크게, 빼는 곱은 작게 해요. 큰 두 수끼리, 작은 두 수끼리 곱하면 $bestExpr = ${_ye(best)}.',
        ['$bestExpr = $best'],
        bound: exprs,
      );
    case 7:
      final cards = _cards(r, 4);
      const pattern = '□ $_x (□ + □) $_m □';
      final exprs = [for (final p in _perms(cards)) _fill(pattern, p)];
      var best = -1;
      var bestExpr = '';
      for (final e in exprs) {
        final v = g5MixEval(e);
        if (v != null && v > best) {
          best = v;
          bestExpr = e;
        }
      }
      return _num(
        '수 카드 ${eulReul(cards.join(', '))} $pattern의 □ 안에 한 번씩 넣어 만들 수 있는 가장 큰 값을 구하시오.',
        best,
        '빼는 수는 가장 작은 카드로, 나머지 세 장으로 곱을 크게 만들어요. 경우를 비교하면 $bestExpr = ${_ye(best)}.',
        ['$bestExpr = $best'],
        bound: exprs,
      );
    case 8:
      final q = rnd(r, 2, 12) * 50, dd = rnd(r, 2, 10) * 50, n = rnd(r, 2, 5), m = rnd(r, 2, 6);
      final total = n * (q + dd) + m * q;
      return _num(
        '공책 $n권과 연필 $m자루의 값은 모두 $total원이다. 공책 한 권은 연필 한 자루보다 $dd원 비싸다. 공책 한 권은 얼마인지 구하시오.',
        q + dd,
        '공책을 연필 값 + $dd원으로 바꿔 봐요. 연필 ${n + m}자루 값 = $total $_m $n $_x $dd = ${total - n * dd}원, '
            '연필 한 자루 = ${total - n * dd} $_d ${n + m} = $q원, 공책 한 권 = $q + $dd = ${q + dd}(원)이에요.',
        ['($total $_m $n $_x $dd) $_d ${n + m} = $q', '$q + $dd = ${q + dd}'],
      );
    default:
      if (r.nextBool()) {
        final y = rnd(r, 10, 40), dd = rnd(r, 2, 15);
        final g = rnd(r, 1, y + dd - 1);
        final sum = 2 * y + dd;
        return _num(
          '형과 동생이 가진 구슬은 모두 $sum개이고, 형이 동생보다 $dd개 더 많다. 형이 동생에게 구슬 $g개를 주면 동생의 구슬은 몇 개가 되는지 구하시오.',
          y + g,
          '두 사람의 차 $dd개를 빼면 똑같이 나눌 수 있어요. 동생 = ($sum $_m $dd) $_d 2 = $y개, 받은 뒤 = $y + $g = ${y + g}(개)예요.',
          ['($sum $_m $dd) $_d 2 = $y', '$y + $dd + $y = $sum', '$y + $g = ${y + g}'],
          figure: ElemTableFigure(const ['모두', '차', '준 개수'], [
            ['$sum개', '$dd개', '$g개'],
          ]),
        );
      }
      while (true) {
        final a = rnd(r, 2, 6), t = rnd(r, 2, 8), c = rnd(r, 2, 9);
        final x = a * t;
        final maxQ = (a * x - 1) ~/ c;
        if (maxQ < 1) continue;
        final q = rnd(r, 1, maxQ);
        final b = a * x - q * c;
        if (b < 1) continue;
        return _num(
          '어떤 수에 ${eulReul(a)} 곱하고 ${eulReul(b)} 뺀 다음 ${euro(c)} 나누었더니 ${iGa(q)} 되었다. 어떤 수에 ${eulReul(c)} 곱하고 ${euro(a)} 나눈 값을 구하시오.',
          t * c,
          '거꾸로, 연산도 반대로 풀어요: $q $_x $c = ${q * c}, ${q * c} + $b = ${a * x}, ${a * x} $_d $a = $x(어떤 수). '
              '바라는 값은 $x $_x $c $_d $a = ${_ye(t * c)}.',
          ['($x $_x $a $_m $b) $_d $c = $q', '$x $_x $c $_d $a = ${t * c}'],
        );
      }
  }
}

/// 초5 「자연수의 혼합 계산」 심화 사다리(대단원 `g5-mix`).
final ElemAdvancedLadder g5MixOrderLadder = ElemAdvancedLadder(
  unitId: 'g5-mix',
  treeId: '초5-혼합-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '□ 거꾸로 · 3항 혼합식 · 2단계 문장제',
      summary: '간단한 □ 거꾸로 구하기, 항이 3개인 혼합 식 활용, 두 단계로 푸는 실생활 문장제를 풀어요.',
      typeTitles: const ['□ 거꾸로 구하기', '3항 혼합식 활용', '2단계 실생활 문장제'],
      seconds: 45,
      gen: g5MixLv2,
      guideSource: g5MixOrderGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '괄호 두 곳 · 약속 기호 · 조건 문장제',
      summary: '항이 4개인 식에 여는 괄호와 닫는 괄호를 직접 넣고, 약속 기호를 한 번 쓰거나 거꾸로 풀고, 조건이 겹친 문장제에 도전해요.',
      typeTitles: const ['괄호 두 곳 직접 넣기', '약속 기호 계산 · □ 역산', '조건이 겹친 문장제'],
      seconds: 75,
      gen: g5MixLv3,
      guideSource: g5MixOrderGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '약속 기호 중첩 · 기호·괄호 추론 · 다단계',
      summary: '약속 기호를 겹쳐 쓰거나 두 기호를 섞고, 기호·괄호로 가장 큰·작은 값을 만들고, 여러 단계 사고력 문장제에 도전해요.',
      typeTitles: const ['약속 기호 중첩 · 조합 · 역산', '기호 · 괄호로 최대 · 최소', '다단계 사고력 문장제'],
      seconds: 100,
      gen: g5MixLv4,
      guideSource: g5MixOrderGuideLv4,
    ),
  ],
);

/// 같은 파일 안 생성기를 단계로 쓸 때(테스트·도구용).
ElemStage g5MixAdvancedStage(int level) {
  final step = g5MixOrderLadder.step(level)!;
  return ElemStage(
    id: ElemAdvanced.stageId(g5MixOrderLadder.treeId, level),
    kind: ElemStageKind.applied,
    title: step.title,
    seconds: step.seconds,
    typeId: ElemAdvanced.stageId(g5MixOrderLadder.treeId, level),
    gen: (r, i) => step.gen(r, i).problem,
  );
}
