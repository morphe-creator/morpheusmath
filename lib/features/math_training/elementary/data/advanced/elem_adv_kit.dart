/// 초등 심화 사다리(Lv 2~4) 생성기 공용 도구.
///
/// - [advNum]: 자연수(0 포함) 답 문항.
/// - [advFrac]: 분수 값 답 문항. 늘 기약분수로 답하게 하고(분모 1이면 자연수), 1보다 크면 대분수 보기로 고른다.
/// - [advChoice]: 보기 문항. 정답이 보기에 꼭 들어가고 보기끼리 겹치지 않는다.
/// - [advDec]: 유한소수 답 문항(끝자리 0은 지운 표기).
/// - [advTidy]: 분모가 너무 큰 문항(답 · 보기 60 초과, 문제 120 초과)은 다시 뽑는다.
///
/// 모든 문항은 검증식([ElemAdvancedItem.facts])을 함께 낸다. 검증식은 `좌변 = 우변`(`<`, `>`, `<=`, `>=`, `!=`)이고
/// 수는 자연수 · 분수 `3/4` · 소수 `0.25`, 연산은 `+ − × ÷ ( )`, 함수는 `gcd`, `lcm`, `ndiv`, `sdiv`, `mod`,
/// `cntmul`, `irr`, `irrsum`, `between`, `denbetween`, `glp`, `cntdiv`, `cdiv`, `rup` · `rdown` · `rhalf`(올림 · 버림 · 반올림)를 쓴다(테스트의 독립 계산기가 다시 계산한다).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

ElemAdvancedItem advNum(String prompt, int answer, String explanation, List<String> facts,
        {ElemFigure? figure, List<String> bound = const [], bool boundMax = true}) =>
    ElemAdvancedItem(numQ(prompt, answer, explanation, figure: figure), facts: facts, bound: bound, boundMax: boundMax);

/// 분수 값 [n]/[d] 답. 진분수 · 자연수는 기약분수로 직접 쓰고, 1보다 크면 대분수 보기에서 고른다.
/// 대분수 보기의 오답도 모두 기약분수(분수 부분 약분 끝)이고, 정답과 겹치지 않는다.
ElemAdvancedItem advFrac(Random r, String prompt, int n, int d, String explanation, List<String> facts,
    {ElemFigure? figure, List<String> bound = const [], bool boundMax = true}) {
  final g = gcdInt(n, d);
  final a = n ~/ g, b = d ~/ g;
  if (b == 1 || a < b) {
    return ElemAdvancedItem(strQ(prompt, frS(a, b), explanation, figure: figure),
        facts: facts, bound: bound, boundMax: boundMax);
  }
  final w = a ~/ b, rm = a % b;
  final ans = mixed(w, rm, b);
  final wrongs = <String>{mixed(w + 1, rm, b), if (w > 1) mixed(w - 1, rm, b)};
  var near = 0;
  for (final delta in const [1, -1, 2, -2, 3, -3, 4, -4]) {
    final k = rm + delta;
    if (near >= 2 || k <= 0 || k >= b || gcdInt(k, b) != 1) continue;
    wrongs.add(mixed(w, k, b));
    near++;
  }
  if (wrongs.length < 3) wrongs.add(mixed(w + 2, rm, b));
  wrongs.remove(ans);
  return ElemAdvancedItem(choiceQ(r, prompt, ans, wrongs.toList()..shuffle(r), explanation, figure: figure),
      facts: facts, bound: bound, boundMax: boundMax);
}

ElemAdvancedItem advChoice(Random r, String prompt, String answer, Iterable<String> wrong, String explanation,
        List<String> facts, {ElemFigure? figure}) =>
    ElemAdvancedItem(
      choiceQ(r, prompt, answer, [for (final w in wrong) if (w != answer) w], explanation, figure: figure),
      facts: facts,
    );

int gcdAll(List<int> xs) => xs.reduce(gcdInt);
int lcmAll(List<int> xs) => xs.reduce(lcmInt);

/// 검증식용 기약분수 글(분모 1이면 자연수).
String qv(int n, int d) => frS(n, d);

/// 분수 값 비교용: a/b ? c/d → 부호.
int cmpFrac(int a, int b, int c, int d) => (a * d - c * b).sign;

/// 서로소인 수.
int coprimeTo(int base, int start) {
  var q = start;
  while (gcdInt(base, q) != 1) {
    q++;
  }
  return q;
}

/// 수 카드에서 서로 다른 [k]장을 고른다(작은 수부터).
List<int> pickCards(Random r, int k, {int lo = 1, int hi = 9}) {
  final pool = [for (var v = lo; v <= hi; v++) v]..shuffle(r);
  return pool.sublist(0, k)..sort();
}

List<List<int>> permsOf(List<int> xs) {
  if (xs.length <= 1) return [List.of(xs)];
  final out = <List<int>>[];
  for (var i = 0; i < xs.length; i++) {
    final rest = [...xs]..removeAt(i);
    for (final p in permsOf(rest)) {
      out.add([xs[i], ...p]);
    }
  }
  return out;
}

/// 유한소수 답: 값은 [v] × 10^(−[places]) (예: v = 48, places = 2 → 0.48). 끝자리 0은 지운다.
ElemAdvancedItem advDec(String prompt, int v, int places, String explanation, List<String> facts,
        {ElemFigure? figure, List<String> bound = const [], bool boundMax = true}) =>
    ElemAdvancedItem(strQ(prompt, dec(v, places), explanation, figure: figure),
        facts: facts, bound: bound, boundMax: boundMax);

/// 소수 글(끝자리 0은 지운다). [dec]와 같다.
String dq(int v, int places) => dec(v, places);

final _advDenRe = RegExp(r'\d+/(\d+)');
bool _advDenOk(String s, int max) => _advDenRe.allMatches(s).every((m) => int.parse(m[1]!) <= max);

/// 분모가 너무 커지는 문항(답 · 보기 [answerMax] 초과, 문제 [promptMax] 초과)은 다시 뽑는다.
ElemAdvancedItem advTidy(Random r, int i, ElemAdvancedItem Function(Random, int) gen,
    {int answerMax = 60, int promptMax = 120}) {
  var item = gen(r, i);
  for (var t = 0; t < 40; t++) {
    final p = item.problem;
    if (_advDenOk(p.prompt, promptMax) && _advDenOk([p.answer, ...?p.choices].join(' '), answerMax)) return item;
    item = gen(r, i);
  }
  return item;
}
