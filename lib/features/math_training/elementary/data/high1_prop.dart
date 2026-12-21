/// 고1 2학기 2단원 「명제」 (고1 과정 grade 10, 2022 개정 공통수학2).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h1-prop.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다, O/X는 꼭 맞는 곳에만)
/// → 연산(진리집합 · 반례 · 범위) → 2순환 응용 → 심화 사다리 Lv 2~4(data/advanced/h1_prop_advanced.dart) → 대단원 평가.
///
/// 소단원
/// - 고1-명제-01 명제와 조건 · 진리집합
/// - 고1-명제-02 명제의 참 · 거짓과 반례
/// - 고1-명제-03 명제의 역 · 대우와 귀류법
/// - 고1-명제-04 충분조건 · 필요조건 (1학기 방정식 · 부등식 조건 미니 복습)
/// - 고1-명제-05 절대부등식과 산술 · 기하평균
///
/// 단계 key 규칙은 집합 단원과 같다: `check`(개념 이해), `compute` · `compute2`(연산),
/// 응용 트리는 [appliedTree] 규칙, 심화는 `adv<N>`, 평가는 `exam-<난이도>`, 옆가지는 `br-<key>`.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_prop_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_set_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

const List<String> _codes1 = ['10공수2-03-04'];
const List<String> _codes2 = ['10공수2-03-04', '10공수2-03-05'];
const List<String> _codes3 = ['10공수2-03-05', '10공수2-03-07'];
const List<String> _codes4 = ['10공수2-03-06'];
const List<String> _codes5 = ['10공수2-03-08'];

/// 소수가 아닌 2 이상의 수(합성수).
int _composite(Random r, int lo, int hi) {
  while (true) {
    final n = rnd(r, lo, hi);
    if (!isPrime(n)) return n;
  }
}

// ───────────────────────── 01 명제와 조건 · 진리집합 ─────────────────────────

/// 명제(참 · 거짓을 가릴 수 있는 문장). (문장, 참인지)
(String, bool) _propSentence(Random r) {
  switch (rnd(r, 0, 4)) {
    case 0:
      final b = rnd(r, 6, 40), a = rnd(r, 2, 9);
      return ('${eunNeun(a)} $b의 약수이다.', b % a == 0);
    case 1:
      final n = rnd(r, 10, 60);
      return ('${eunNeun(n)} 소수이다.', isPrime(n));
    case 2:
      final a = rnd(r, 3, 20), b = rnd(r, 3, 20), d = pick<int>(r, const [0, 0, 1, -1]);
      return ('$a + $b = ${a + b + d}이다.', d == 0);
    case 3:
      final a = rnd(r, 2, 9);
      return switch (rnd(r, 0, 2)) {
        0 => ('${a * a}의 양의 제곱근은 $a이다.', true),
        1 => ('${a * a}의 양의 제곱근은 ${a + 1}이다.', false),
        _ => ('${eunNeun(a * a + 1)} 어떤 자연수의 제곱이다.', false),
      };
    default:
      final m = rnd(r, 2, 9), k = rnd(r, 2, 9);
      return r.nextBool() ? ('${eunNeun(m * k)} $m의 배수이다.', true) : ('${eunNeun(m * k + 1)} $m의 배수이다.', false);
  }
}

/// 명제가 아닌 문장(변수가 있는 조건 또는 기준이 흐린 문장).
String _notPropSentence(Random r) {
  final k = rnd(r, 2, 30);
  return switch (rnd(r, 0, 5)) {
    0 => 'x + $k = ${k + rnd(r, 2, 9)}이다.',
    1 => 'x는 $k의 약수이다.',
    2 => 'x² > ${k * k}이다.',
    3 => '${eunNeun(k * 10)} 큰 수이다.',
    4 => '${eunNeun(k)} 100에 가까운 수이다.',
    _ => '2x − 1 ≥ $k이다.',
  };
}

ElemProblem _t1Check(Random r, int i) {
  switch (i % 5) {
    case 0:
      // 명제인지(O/X): 거짓인 문장도 명제라는 함정을 일부러 자주 낸다.
      final isProp = r.nextBool();
      if (isProp) {
        final (s, t) = _propSentence(r);
        return h1Ox(
          '${br(s)}는 명제이다.',
          true,
          '참인지 거짓인지 분명하게 판별할 수 있으니 명제예요. 이 문장은 ${t ? '참' : '거짓'}인 명제예요. 거짓인 문장도 명제라는 점이 핵심이에요.',
        );
      }
      final s = _notPropSentence(r);
      final vague = !s.startsWith('x') && !s.startsWith('2x');
      return h1Ox(
        '${br(s)}는 명제이다.',
        false,
        vague
            ? '「크다」 · 「가깝다」는 사람마다 기준이 달라서 참 · 거짓을 판별할 수 없어요. 그래서 명제가 아니에요.'
            : 'x의 값에 따라 참이 되기도 하고 거짓이 되기도 해요. 이런 문장은 명제가 아니라 조건이에요.',
      );
    case 1:
      // 「모든 · 어떤」 참 · 거짓(O/X)
      final n = rnd(r, 4, 9);
      final u = rangeText(n);
      switch (rnd(r, 0, 3)) {
        case 0:
          final a = rnd(r, 1, 6), b = rnd(r, 2, 9);
          final t = 1 + a > b;
          return h1Ox(
            '전체집합 U = $u에 대하여 명제 ${br('모든 x에 대하여 x + $a > $b이다.')}는 참이다.',
            t,
            t
                ? '가장 작은 x = 1에서도 1 + $a = ${a + 1} > ${yo(b)}. 모든 원소가 만족하니 참이에요.'
                : 'x = 1이면 1 + $a = ${eunNeun(a + 1)} $b보다 크지 않아요. 반례가 하나라도 있으면 「모든」 명제는 거짓이에요.',
          );
        case 1:
          final a = rnd(r, 1, 6), b = rnd(r, n, n + 9);
          final t = n + a > b;
          return h1Ox(
            '전체집합 U = $u에 대하여 명제 ${br('어떤 x에 대하여 x + $a > $b이다.')}는 참이다.',
            t,
            t
                ? 'x = $n이면 $n + $a = ${n + a} > ${yo(b)}. 만족하는 원소가 하나라도 있으니 참이에요.'
                : '가장 큰 x = $n에서도 $n + $a = ${eunNeun(n + a)} $b보다 크지 않아요. 만족하는 x가 하나도 없으니 거짓이에요.',
          );
        case 2:
          final m = rnd(r, 2, n + 3);
          final t = r.nextBool();
          final shown = t ? m * m : m * m + pick<int>(r, const [1, 2]);
          final has = isqrt(shown) != null && isqrt(shown)! <= n;
          return h1Ox(
            '전체집합 U = $u에 대하여 명제 ${br('어떤 x에 대하여 x² = $shown이다.')}는 참이다.',
            has,
            has
                ? 'x = ${isqrt(shown)}이면 x² = ${yo(shown)}. 하나라도 있으니 참이에요.'
                : 'U의 원소를 제곱하면 ${[for (var k = 1; k <= n; k++) k * k].join(', ')}뿐이라 ${iga(shown)} 되는 x가 없어요. 그래서 거짓이에요.',
          );
        default:
          final m = rnd(r, n * n - 2 * n, n * n + 6);
          final t = n * n <= m;
          return h1Ox(
            '전체집합 U = $u에 대하여 명제 ${br('모든 x에 대하여 x² ≤ $m이다.')}는 참이다.',
            t,
            t
                ? '가장 큰 x = $n에서 x² = ${n * n} ≤ ${yo(m)}. 가장 큰 원소가 되면 나머지도 모두 돼요.'
                : 'x = $n이면 x² = ${eunNeun(n * n)} $m보다 커요. 반례가 있으니 거짓이에요.',
          );
      }
    case 2:
      // 부정(O/X)
      final k = rnd(r, 1, 9);
      switch (rnd(r, 0, 3)) {
        case 0:
          final strict = r.nextBool();
          final c = strict ? condGe(k, strict: true) : condGe(k);
          final right = r.nextBool();
          final shown = right ? c.neg : (strict ? 'x < $k' : 'x ≤ $k');
          return h1Ox(
            '조건 ${br(c.text)}의 부정은 ${br(shown)}이다.',
            right,
            '${br(c.text)}의 부정은 ${yo(c.neg)}. 등호가 있던 쪽은 부정에서 빠지고, 없던 쪽은 부정에서 생겨요.',
          );
        case 1:
          final a = rnd(r, -5, 3), b = a + rnd(r, 2, 6);
          final c = condBetween(a, b, loStrict: true);
          final right = r.nextBool();
          final shown = right ? c.neg : 'x ≤ ${numText(a)} 그리고 x > ${numText(b)}';
          return h1Ox(
            '조건 ${br(c.text)}의 부정은 ${br(shown)}이다.',
            right,
            '${eunNeun(c.text)} ${brYo('x > ${numText(a)} 그리고 x ≤ ${numText(b)}')}. 「그리고」의 부정은 「또는」이라서 부정은 ${yo(c.neg)}.',
          );
        case 2:
          final a = rnd(r, 1, 9), b = rnd(r, 1, 9);
          final right = r.nextBool();
          final shown = right ? 'x ≠ $a 또는 y ≠ $b' : 'x ≠ $a 그리고 y ≠ $b';
          return h1Ox(
            '조건 ${br('x = $a 그리고 y = $b')}의 부정은 ${br(shown)}이다.',
            right,
            '「그리고」의 부정은 「또는」이에요(드모르간의 법칙). 그래서 부정은 ${brYo('x ≠ $a 또는 y ≠ $b')}. 둘 중 하나만 달라도 원래 조건이 깨져요.',
          );
        default:
          final m = rnd(r, 2, 12);
          final right = r.nextBool();
          final shown = right ? '어떤 실수 x에 대하여 x² < $m이다.' : '모든 실수 x에 대하여 x² < $m이다.';
          return h1Ox(
            '명제 ${br('모든 실수 x에 대하여 x² ≥ $m이다.')}의 부정은 ${br(shown)}이다.',
            right,
            '「모든 x에 대하여 p」의 부정은 「어떤 x에 대하여 ~p」예요. 「모든」은 「어떤」으로, 부등호 ≥는 <로 함께 바꿔요.',
          );
      }
    case 3:
      // 명제 고르기(5지)
      switch (rnd(r, 0, 2)) {
        case 0:
          final (s, _) = _propSentence(r);
          final wrong = <String>{};
          while (wrong.length < 6) {
            wrong.add(_notPropSentence(r));
          }
          return h1Choice(r, '다음 중 명제인 것은?', s, wrong,
              '${br(s)}는 참 · 거짓을 분명하게 판별할 수 있어요. 나머지는 x의 값에 따라 달라지는 조건이거나 기준이 흐린 문장이에요.');
        case 1:
          final s = _notPropSentence(r);
          final wrong = <String>{};
          while (wrong.length < 6) {
            wrong.add(_propSentence(r).$1);
          }
          return h1Choice(r, '다음 중 명제가 아닌 것은?', s, wrong,
              '${br(s)}는 참 · 거짓을 하나로 정할 수 없어요. 나머지는 거짓인 것도 있지만 모두 참 · 거짓이 분명한 명제예요.');
        default:
          var (s, t) = _propSentence(r);
          while (!t) {
            (s, t) = _propSentence(r);
          }
          final wrong = <String>{};
          var guard = 0;
          while (wrong.length < 6 && guard++ < 400) {
            final (w, wt) = _propSentence(r);
            if (!wt) wrong.add(w);
          }
          return h1Choice(r, '다음 중 참인 명제는?', s, wrong, '${br(s)}만 참이에요. 나머지는 모두 거짓인 명제예요(거짓이어도 명제예요).');
      }
    default:
      // 진리집합(5지)
      return _truthSetChoice(r);
  }
}

/// U = {1, …, n}에서 조건의 진리집합 고르기.
ElemProblem _truthSetChoice(Random r) {
  final n = rnd(r, 8, 12);
  final uText = rangeText(n);
  final u = [for (var k = 1; k <= n; k++) k];
  late String cond;
  late Set<int> ans;
  late String why;
  switch (rnd(r, 0, 3)) {
    case 0:
      final r1 = rnd(r, 1, n - 4), r2 = r1 + rnd(r, 2, 4);
      cond = '${quadOfRoots(r1, r2)} ≤ 0';
      ans = {for (final x in u) if (x >= r1 && x <= r2) x};
      why = '${quadOfRoots(r1, r2)} = (${xMinus(r1)})(${xMinus(r2)}) ≤ 0이니 ${yo(betweenText(r1, r2))}. U에서 고르면 ${yo(setText(ans))}.';
    case 1:
      final k = pick<int>(r, const [12, 18, 20, 24, 30, 36]);
      cond = 'x는 $k의 약수';
      ans = {for (final x in u) if (k % x == 0) x};
      why = 'U의 원소 중 $k의 약수만 고르면 ${yo(setText(ans))}. U 밖의 약수는 넣지 않아요.';
    case 2:
      final k = rnd(r, 2, n - 2);
      cond = '~p (p: x ≤ $k)';
      ans = {for (final x in u) if (x > k) x};
      why = '~p는 「x > $k」이고, 진리집합은 Pᶜ = ${yo(setText(ans))}.';
    default:
      final a = rnd(r, 2, 3), k = rnd(r, 3, n - 3);
      cond = 'x는 $a의 배수 그리고 x > $k';
      ans = {for (final x in u) if (x % a == 0 && x > k) x};
      if (ans.isEmpty) return _truthSetChoice(r);
      why = '「그리고」는 두 진리집합의 교집합이에요. $a의 배수 중 $k보다 큰 것은 ${yo(setText(ans))}.';
  }
  final wrong = <String>{};
  final sorted = ans.toList()..sort();
  wrong.add(setText({...ans, if (sorted.first > 1) sorted.first - 1}));
  wrong.add(setText({...ans, if (sorted.last < n) sorted.last + 1}));
  if (ans.length > 1) wrong.add(setText(sorted.skip(1)));
  if (ans.length > 1) wrong.add(setText(sorted.take(sorted.length - 1)));
  wrong.add(setText(u.where((x) => !ans.contains(x))));
  var guard = 0;
  while (wrong.length < 8 && guard++ < 200) {
    wrong.add(setText(pickDistinct(r, rnd(r, 1, 4), 1, n)));
  }
  wrong.remove(setText(ans));
  return h1Choice(r, '전체집합 U = $uText에 대하여 조건 ${br(cond)}의 진리집합은?', setText(ans), wrong, why);
}

ElemProblem _t1Count(Random r, int i) {
  switch (i % 4) {
    case 0:
      final n = rnd(r, 20, 60);
      final ab = pickDistinct(r, 2, 2, 7);
      final a = ab[0], b = ab[1], l = lcm(a, b);
      final ans = n ~/ a + n ~/ b - n ~/ l;
      return numQ('전체집합 U = {1, 2, 3, …, $n}에 대하여 조건 ${br('x는 $a의 배수 또는 $b의 배수')}의 진리집합을 P라 할 때, n(P)의 값은?', ans,
          '「또는」은 합집합이에요. $a의 배수 ${n ~/ a}개, $b의 배수 ${n ~/ b}개, 둘 다인 $l의 배수 ${n ~/ l}개이니 '
              '${n ~/ a} + ${n ~/ b} − ${n ~/ l} = ${yo(ans)}.');
    case 1:
      final n = rnd(r, 10, 20);
      final r1 = rnd(r, -6, n - 3), r2 = r1 + rnd(r, 2, 9);
      final lo = max(1, r1), hi = min(n, r2);
      if (lo > hi) return _t1Count(r, i);
      final ans = hi - lo + 1;
      return numQ('전체집합 U = {1, 2, 3, …, $n}에 대하여 조건 ${br('${quadOfRoots(r1, r2)} ≤ 0')}의 진리집합을 P라 할 때, n(P)의 값은?', ans,
          '(${xMinus(r1)})(${xMinus(r2)}) ≤ 0이니 ${yo(betweenText(r1, r2))}. U 안에서는 $lo부터 $hi까지라서 ${yo(ans)}.');
    case 2:
      final n = rnd(r, 12, 40);
      final k = pick<int>(r, const [12, 18, 20, 24, 30, 36]);
      final p = [for (var x = 1; x <= n; x++) if (k % x == 0) x];
      return numQ('전체집합 U = {1, 2, 3, …, $n}에 대하여 조건 p: x는 $k의 약수일 때, 조건 ~p의 진리집합의 원소의 개수는?', n - p.length,
          'P = ${setText(p)}이고 ~p의 진리집합은 Pᶜ이에요. n(Pᶜ) = n(U) − n(P) = $n − ${p.length} = ${yo(n - p.length)}.');
    default:
      final n = rnd(r, 15, 40), a = rnd(r, 2, 5), k = rnd(r, 3, n - 6);
      final ans = n ~/ a - k ~/ a;
      return numQ('전체집합 U = {1, 2, 3, …, $n}에 대하여 두 조건 p: x는 $a의 배수, q: x > $k일 때, 조건 ${br('p 그리고 q')}의 진리집합의 원소의 개수는?', ans,
          '「그리고」는 교집합 P ∩ Q예요. $a의 배수 ${n ~/ a}개 중 $k 이하인 ${k ~/ a}개를 빼면 ${yo(ans)}.');
  }
}

ElemProblem _t1Neg(Random r, int i) {
  switch (i % 4) {
    case 0:
      final a = rnd(r, -6, 4), b = a + rnd(r, 2, 7);
      final c = condBetween(a, b, loStrict: true);
      final at = numText(a), bt = numText(b);
      return h1Choice(r, '조건 ${br(c.text)}의 부정은?', c.neg, [
        'x < $at 또는 x ≥ $bt',
        'x ≤ $at 그리고 x > $bt',
        'x < $at 또는 x > $bt',
        'x ≤ $at 또는 x ≥ $bt',
        'x ≥ $at 또는 x < $bt',
      ], '${eunNeun(c.text)} ${brYo('x > $at 그리고 x ≤ $bt')}. 각각 부정하고 「그리고」를 「또는」으로 바꾸면 ${yo(c.neg)}.');
    case 1:
      final r1 = rnd(r, -5, 4), r2 = r1 + rnd(r, 1, 6);
      final e = quadOfRoots(r1, r2);
      return h1Choice(r, '명제 ${br('모든 실수 x에 대하여 $e > 0이다.')}의 부정은?', '어떤 실수 x에 대하여 $e ≤ 0이다.', [
        '모든 실수 x에 대하여 $e ≤ 0이다.',
        '어떤 실수 x에 대하여 $e < 0이다.',
        '모든 실수 x에 대하여 $e < 0이다.',
        '어떤 실수 x에 대하여 $e > 0이다.',
      ], '「모든」은 「어떤」으로, > 0은 ≤ 0으로 바꿔요. 참고로 x = ${numText(r1)}이면 식의 값이 0이라서 원래 명제는 거짓, 부정은 참이에요.');
    case 2:
      final a = rnd(r, 1, 9), b = rnd(r, 1, 9);
      return h1Choice(r, '조건 ${br('x = $a 또는 y = $b')}의 부정은?', 'x ≠ $a 그리고 y ≠ $b', [
        'x ≠ $a 또는 y ≠ $b',
        'x = $a 그리고 y = $b',
        'x ≠ $a 또는 y = $b',
        'x = $a 그리고 y ≠ $b',
      ], '「또는」의 부정은 「그리고」예요. 「적어도 하나 같다」가 아니면 「둘 다 다르다」예요. 집합의 (A ∪ B)ᶜ = Aᶜ ∩ Bᶜ과 같은 법칙이에요.');
    default:
      final k = _composite(r, 6, 40);
      return h1Choice(r, '명제 ${br('어떤 자연수 x에 대하여 x는 $k의 약수이다.')}의 부정은?', '모든 자연수 x에 대하여 x는 $k의 약수가 아니다.', [
        '어떤 자연수 x에 대하여 x는 $k의 약수가 아니다.',
        '모든 자연수 x에 대하여 x는 $k의 약수이다.',
        '어떤 자연수 x에 대하여 x는 $k의 배수이다.',
        '모든 자연수 x에 대하여 x는 $k의 배수이다.',
      ], '「어떤 x에 대하여 p」의 부정은 「모든 x에 대하여 ~p」예요. 원래 명제는 x = 1이 있어서 참이고, 부정은 거짓이에요.');
  }
}

final ElemTree _h1Prop1 = manuscriptTree(
  id: '고1-명제-01',
  title: '명제와 조건 · 진리집합',
  codes: _codes1,
  summary: '참 · 거짓을 분명히 가릴 수 있는 문장이 명제, 전체집합에서 자유롭게 남아 있는 변수 x에 값을 넣어 참과 거짓을 판단하는 식이나 문장이 조건이에요. 모든 값에서 참이거나 모든 값에서 거짓일 수도 있어요. '
      '조건을 참이 되게 하는 x를 모은 것이 진리집합이고, 「그리고」는 ∩, 「또는」은 ∪, 부정 ~p는 여집합 Pᶜ에 대응해요. '
      '「모든 x에 대하여 p」의 부정은 「어떤 x에 대하여 ~p」예요.',
  stages: [
    stage('고1-명제-01', 'check', _check, '개념 이해', 25, 'H1-PROP-01-K', _t1Check),
    stage('고1-명제-01', 'compute', _c, '진리집합의 원소의 개수', 30, 'H1-PROP-01-C', _t1Count),
    stage('고1-명제-01', 'compute2', _c, '부정 · 모든과 어떤', 30, 'H1-PROP-01-D', _t1Neg),
  ],
);

// ───────────────────────── 02 명제의 참 · 거짓과 반례 ─────────────────────────

/// 실수 조건 짝(p, q) 묶음: 명제 p → q의 참 · 거짓은 진리집합 포함 P ⊂ Q로 판정한다.
(PCond, PCond) _realPair(Random r) {
  final a = rnd(r, 2, 9);
  switch (rnd(r, 0, 9)) {
    case 0:
      return (condEq(a), condSq(a));
    case 1:
      return (condSq(a), condEq(a));
    case 2:
      return (condGe(a, strict: true), condSqGt(a));
    case 3:
      return (condSqGt(a), condGe(a, strict: true));
    case 4:
      final k = rnd(r, 1, 5);
      return (condLe(a, strict: true), condLe(a + k, strict: true));
    case 5:
      final k = rnd(r, 1, 5);
      return (condLe(a + k, strict: true), condLe(a, strict: true));
    case 6:
      return (condSqLe(a, strict: true), condLe(a, strict: true));
    case 7:
      return (condLe(a, strict: true), condSqLe(a, strict: true));
    case 8:
      final r1 = rnd(r, -4, 4), r2 = r1 + rnd(r, 1, 5);
      return (condQuadEq(r1, r2), r.nextBool() ? condEq(r1) : condBetween(r1, r2));
    default:
      final r1 = rnd(r, -4, 4), r2 = r1 + rnd(r, 2, 6);
      final c = rnd(r, r1 - 1, r1 + 1);
      return (condQuadLe(r1, r2), condGe(c));
  }
}

/// 명제 p → q 참 · 거짓 풀이(진리집합과 반례).
String _whyImplies(PCond p, PCond q) {
  final t = implies(p, q);
  final note = [
    if (!p.isSolved) 'p: ${solvedNote(p)}',
    if (!q.isSolved) 'q: ${solvedNote(q)}',
  ].join(', ');
  final head = note.isEmpty ? '' : '$note. ';
  if (t) return '${head}p를 만족시키는 x는 모두 q도 만족시켜요(P ⊂ Q). 그래서 참이에요.';
  final c = counterOf(p, q)!;
  return '$head반례 ${xIs(c)}: p는 만족시키지만 q는 만족시키지 않아요(P ⊄ Q). 그래서 거짓이에요.';
}

const List<(String, bool, String)> _setLinkFacts = [
  ('명제 p → q가 참이면 P ⊂ Q이다.', true, '「p이면 q」가 참이라는 것은 p를 만족시키는 원소가 모두 q도 만족시킨다는 뜻, 곧 P ⊂ Q예요.'),
  ('P ⊂ Q이면 명제 q → p는 참이다.', false, 'P ⊂ Q는 p → q가 참이라는 뜻이에요. q → p는 Q ⊂ P일 때 참이에요. 반례: P = {1}, Q = {1, 2}.'),
  ('명제 p → q가 거짓이면 P에는 속하지만 Q에는 속하지 않는 원소가 있다.', true, '거짓이면 P ⊄ Q이니 P − Q ≠ ∅이에요. 그 원소가 바로 반례예요.'),
  ('명제 p → q의 반례는 P ∩ Qᶜ의 원소이다.', true, '반례는 「p는 만족시키고 q는 만족시키지 않는」 원소, 곧 P ∩ Qᶜ = P − Q의 원소예요.'),
  ('명제 p → q의 반례는 Pᶜ ∩ Q의 원소이다.', false, 'Pᶜ ∩ Q의 원소는 p를 만족시키지 않아요. 반례는 P − Q, 곧 P ∩ Qᶜ의 원소예요.'),
  ('P − Q = ∅이면 명제 p → q는 참이다.', true, 'P − Q = ∅이면 P ⊂ Q이니 반례가 없어요.'),
  ('Q = U이면 명제 p → q는 참이다.', true, '모든 원소가 q를 만족시키니 P ⊂ U = Q예요.'),
  ('P ∪ Q = P이면 명제 p → q는 참이다.', false, 'P ∪ Q = P는 Q ⊂ P라는 뜻이에요. p → q는 P ⊂ Q가 필요해요. 반례: P = {1, 2}, Q = {1}.'),
  ('P ∩ Q = P이면 명제 p → q는 참이다.', true, 'P ∩ Q = P는 P ⊂ Q라는 뜻이에요.'),
  ('명제 p → q가 참이면 Q의 원소는 모두 p를 만족시킨다.', false, 'P ⊂ Q일 뿐 Q가 P에 들어가는 것은 아니에요. 반례: P = {1}, Q = {1, 2}이면 2는 p를 만족시키지 않아요.'),
];

/// 반례 고르기: 보기 중 정확히 하나만 반례가 되게 만든다.
ElemProblem _counterChoice(Random r, PCond p, PCond qq, String lead) {
  final counters = <int>[], nonCounters = <int>[];
  for (var x = -12; x <= 12; x++) {
    final d = x.toDouble();
    (p.holds(d) && !qq.holds(d) ? counters : nonCounters).add(x);
  }
  if (counters.isEmpty) throw StateError('반례가 없는 명제: ${p.text} → ${qq.text}');
  counters.shuffle(r);
  nonCounters.shuffle(r);
  // p를 만족시키지 않는 값과 p · q를 모두 만족시키는 값을 섞어 함정을 만든다.
  final both = nonCounters.where((x) => p.holds(x.toDouble())).toList();
  final neither = nonCounters.where((x) => !p.holds(x.toDouble())).toList();
  final wrong = <int>[...both.take(2), ...neither.take(3), ...nonCounters];
  final ans = counters.first;
  return h1Choice(
    r,
    '$lead의 반례인 것은?',
    xIs(ans),
    [for (final w in wrong) xIs(w)],
    '반례는 p를 만족시키면서 q를 만족시키지 않는 값이에요. ${xIs(ans)}이면 ${eunNeun(p.text)} 성립하지만 ${eunNeun(qq.text)} 성립하지 않아요.'
        '${p.isSolved ? '' : ' (p: ${solvedNote(p)})'}${qq.isSolved ? '' : ' (q: ${solvedNote(qq)})'}',
  );
}

ElemProblem _t2Check(Random r, int i) {
  switch (i % 5) {
    case 0:
      final (p, qq) = _realPair(r);
      return h1Ox('실수 x에 대하여 명제 ${br(ifThen(p.text, qq.text))}는 참이다.', implies(p, qq), _whyImplies(p, qq));
    case 1:
      final f = pick(r, _setLinkFacts);
      return h1Ox('전체집합 U에서 두 조건 p, q의 진리집합을 각각 P, Q라 할 때, ${f.$1}', f.$2, f.$3);
    case 2:
      // 전체집합 U = {1, …, 12}의 약수 · 배수 조건
      final a = pick<int>(r, const [2, 3, 4, 6, 12]), b = pick<int>(r, const [2, 3, 4, 6, 12]);
      if (a == b) return _t2Check(r, i);
      final pSet = {for (var x = 1; x <= 12; x++) if (a % x == 0) x};
      final qSet = {for (var x = 1; x <= 12; x++) if (b % x == 0) x};
      final t = qSet.containsAll(pSet);
      final diff = pSet.difference(qSet).toList()..sort();
      return h1Ox(
        '전체집합 U = {1, 2, 3, …, 12}에 대하여 두 조건 p: x는 $a의 약수, q: x는 $b의 약수일 때, 명제 p → q는 참이다.',
        t,
        'P = ${setText(pSet)}, Q = ${yo(setText(qSet))}. ${t ? 'P ⊂ Q이니 참이에요.' : 'P ⊄ Q예요. ${eunNeun(diff.first)} P에 있지만 Q에 없는 반례라서 거짓이에요.'}',
      );
    case 3:
      final (p, qq) = _counterPair(r);
      return _counterChoice(r, p, qq, '명제 ${br(ifThen(p.text, qq.text))}');
    default:
      // 모든 실수 x에 대하여 x² − 2kx + m > 0 (1학기 완전제곱식)
      final k = rnd(r, 1, 7);
      final m = k * k + pick<int>(r, const [-2, -1, 0, 1, 2, 3]);
      final t = m > k * k;
      return h1Ox(
        '명제 ${br('모든 실수 x에 대하여 ${quadText(2 * k, m)} > 0이다.')}는 참이다.',
        t,
        '${quadText(2 * k, m)} = ${yo('(${xMinus(k)})² ${m - k * k >= 0 ? '+ ${m - k * k}' : '− ${k * k - m}'}')}. '
            '${t ? '(${xMinus(k)})² ≥ 0이고 ${eulReul(m - k * k)} 더하니 늘 0보다 커요. 참이에요.' : 'x = $k이면 식의 값이 ${raseo(numText(m - k * k))} 0보다 크지 않아요. 반례가 있으니 거짓이에요.'}',
      );
  }
}

/// 반례가 반드시 있는 실수 조건 짝.
(PCond, PCond) _counterPair(Random r) {
  while (true) {
    final pq = _realPair(r);
    if (!implies(pq.$1, pq.$2)) return pq;
  }
}

ElemProblem _t2Count(Random r, int i) {
  switch (i % 4) {
    case 0:
      final n = rnd(r, 20, 50);
      final ab = pickDistinct(r, 2, 2, 8);
      final a = ab[0], b = ab[1];
      if (b % a == 0) return _t2Count(r, i);
      final l = lcm(a, b);
      final ans = n ~/ a - n ~/ l;
      return numQ('전체집합 U = {1, 2, 3, …, $n}에 대하여 명제 ${br('x가 $a의 배수이면 x는 $b의 배수이다.')}의 반례의 개수는?', ans,
          '반례는 $a의 배수이면서 $b의 배수가 아닌 수, 곧 P − Q의 원소예요. n(P) − n(P ∩ Q) = ${n ~/ a} − ${n ~/ l} = ${yo(ans)}. '
              'P ∩ Q는 $l의 배수예요.');
    case 1:
      final ab = pickDistinct(r, 2, 6, 48);
      final a = ab[0], b = ab[1];
      final da = divisorsOf(a).toSet(), db = divisorsOf(b).toSet();
      final diff = da.difference(db);
      if (diff.isEmpty) return _t2Count(r, i);
      return numQ('명제 ${br('자연수 x가 $a의 약수이면 x는 $b의 약수이다.')}의 반례의 개수는?', diff.length,
          '$a의 약수 ${setText(da)} 중 $b의 약수가 아닌 것이 반례예요. 반례는 ${setText(diff)}의 ${diff.length}개예요. '
              '공약수(최대공약수 ${gcd(a, b)}의 약수)는 반례가 아니에요.');
    case 2:
      final a = rnd(r, 1, 10), b = a + rnd(r, 2, 8);
      if (r.nextBool()) {
        return numQ('명제 ${br('${betweenText(a, b)}이면 x ≤ k이다.')}가 참이 되도록 하는 실수 k의 최솟값은?', b,
            'P = {x | ${betweenText(a, b)}}, Q = {x | x ≤ k}에서 P ⊂ Q여야 해요. P의 가장 큰 수 $b까지 들어가야 하니 k ≥ ${yo(b)}. 최솟값은 ${yo(b)}.');
      }
      return numQ('명제 ${br('${betweenText(a, b)}이면 x > k이다.')}가 참이 되도록 하는 정수 k의 최댓값은?', a - 1,
          'P ⊂ Q여야 하니 P의 가장 작은 수 ${eunNeun(a)} k보다 커야 해요(k < $a). 등호가 없으니 k = ${eunNeun(a)} 안 돼요. 정수 k의 최댓값은 ${yo(a - 1)}.');
    default:
      final a = rnd(r, -3, 6), w = rnd(r, 1, 4), b = a + 2 * w - rnd(r, 0, 2 * w - 1);
      final e = rnd(r, (b - a + 1) ~/ 2, (b - a + 1) ~/ 2 + 4);
      final ans = 2 * e - (b - a) + 1;
      if (ans <= 0) return _t2Count(r, i);
      return numQ('두 조건 p: ${betweenText(a, b)}, q: |x − k| ≤ $e에 대하여 명제 p → q가 참이 되도록 하는 정수 k의 개수는?', ans,
          'q는 k − $e ≤ x ≤ k + ${yo(e)}. P ⊂ Q이려면 k − $e ≤ ${numText(a)}이고 ${numText(b)} ≤ k + ${yo(e)}. '
              '곧 ${numText(b - e)} ≤ k ≤ ${numText(a + e)}이니 정수 k는 ${yo(ans)}.');
  }
}

ElemProblem _t2Use(Random r, int i) {
  switch (i % 3) {
    case 0:
      // 자연수 조건의 반례 고르기
      final a = rnd(r, 2, 6), b = a * rnd(r, 2, 3);
      final cands = [for (var x = a; x <= 60; x += a) x]..shuffle(r);
      final counter = cands.firstWhere((x) => x % b != 0);
      final good = cands.where((x) => x % b == 0).take(2).toList();
      final others = [for (var x = 1; x <= 60; x++) if (x % a != 0) x]..shuffle(r);
      return h1Choice(r, '명제 ${br('자연수 x가 $a의 배수이면 x는 $b의 배수이다.')}의 반례인 것은?', xIs(counter),
          [for (final w in [...good, ...others.take(4)]) xIs(w)],
          '반례는 $a의 배수이면서 $b의 배수가 아닌 수예요. ${eunNeun(counter)} $a의 배수지만 $b의 배수가 아니에요. '
              '${good.isEmpty ? '' : '${eunNeun(good.first)} 둘 다라서 반례가 아니에요. '}$a의 배수가 아닌 수는 p부터 만족시키지 않아요.');
    case 1:
      final m = rnd(r, 1, 9);
      return numQ('명제 ${br('모든 실수 x에 대하여 x² + 2kx + ${m * m} ≥ 0이다.')}가 참이 되도록 하는 정수 k의 개수는?', 2 * m + 1,
          '풀이 1(완전제곱식): x² + 2kx + ${m * m} = (x + k)² + ${m * m} − k²이 늘 0 이상이려면 ${m * m} − k² ≥ 0이에요.\n'
              '풀이 2(판별식): 그래프가 x축 아래로 내려가지 않으려면 판별식 D ≤ 0, 곧 {D/4} = k² − ${m * m} ≤ 0이에요.\n'
              '어느 풀이든 −$m ≤ k ≤ $m이니 정수 k는 ${yo(2 * m + 1)}.');
    default:
      final (p, qq) = _counterPair(r);
      final right = r.nextBool();
      final c = counterOf(p, qq)!;
      final fakes = [for (var x = -9; x <= 9; x++) if (!(p.holds(x.toDouble()) && !qq.holds(x.toDouble()))) x];
      final v = right ? c : pick(r, fakes);
      final pv = p.holds(v.toDouble());
      return h1Ox(
        '실수 x에 대하여 명제 ${br(ifThen(p.text, qq.text))}의 반례로 ${eulReul(xIs(v))} 들 수 있다.',
        right,
        right
            ? '${xIs(v)}이면 ${eunNeun(p.text)} 성립하지만 ${eunNeun(qq.text)} 성립하지 않아요. p는 만족시키고 q는 만족시키지 않으니 반례예요.'
            : pv
                ? '${xIs(v)}이면 ${p.text}도 ${qq.text}도 모두 성립해요. 결론까지 맞으니 반례가 아니에요. 반례는 예를 들어 ${yo(xIs(c))}.'
                : '${xIs(v)}이면 가정 ${p.text}부터 성립하지 않아요. 반례는 가정은 만족시키고 결론은 만족시키지 않아야 해요. 반례는 예를 들어 ${yo(xIs(c))}.',
      );
  }
}

final ElemTree _h1Prop2 = manuscriptTree(
  id: '고1-명제-02',
  title: '명제의 참 · 거짓과 반례',
  codes: _codes2,
  summary: '명제 p → q가 참이라는 것은 진리집합으로 P ⊂ Q라는 뜻이에요. 거짓임을 보일 때는 p는 만족시키지만 q는 만족시키지 않는 반례 하나면 충분해요. '
      '반례는 P − Q의 원소예요. 1학기에 배운 인수분해 · 부등식 풀이로 진리집합을 먼저 구하면 판단이 쉬워져요.',
  stages: [
    stage('고1-명제-02', 'check', _check, '개념 이해', 30, 'H1-PROP-02-K', _t2Check),
    stage('고1-명제-02', 'compute', _c, '반례의 개수 · 참이 되는 범위', 35, 'H1-PROP-02-C', _t2Count),
    stage('고1-명제-02', 'compute2', _c, '반례 찾기 · 모든 실수 x', 35, 'H1-PROP-02-D', _t2Use),
  ],
);

// ───────────────────────── 03 명제의 역 · 대우와 귀류법 ─────────────────────────

const List<(String, bool, String)> _formFacts = [
  ('명제가 참이면 그 역도 반드시 참이다.', false,
      '「x = 2이면 x² = 4이다」는 참이지만 역 「x² = 4이면 x = 2이다」는 x = −2가 반례라서 거짓이에요.'),
  ('명제가 참이면 그 대우도 반드시 참이다.', true, 'p → q가 참이면 P ⊂ Q이고, 이것은 Qᶜ ⊂ Pᶜ, 곧 대우 ~q → ~p가 참이라는 것과 같아요.'),
  ('명제가 거짓이면 그 대우도 거짓이다.', true, '명제와 대우는 참 · 거짓이 늘 같아요. P ⊄ Q이면 Qᶜ ⊄ Pᶜ이에요.'),
  ('명제의 역과 이는 참 · 거짓이 항상 같다.', true, '이 ~p → ~q는 역 q → p의 대우예요. 그래서 둘은 참 · 거짓이 같아요.'),
  ('명제 p → q의 대우는 ~p → ~q이다.', false, '~p → ~q는 「이」예요. 대우는 가정과 결론을 바꾸고 둘 다 부정한 ~q → ~p예요.'),
  ('명제 p → q의 역은 q → p이다.', true, '역은 가정과 결론의 자리만 바꾼 명제예요.'),
  ('명제 p → q의 이는 ~p → ~q이다.', true, '이는 가정과 결론을 자리는 그대로 두고 각각 부정한 명제예요.'),
  ('명제의 역이 거짓이면 원래 명제도 거짓이다.', false,
      '「x = 2이면 x² = 4이다」는 참인데 역은 거짓이에요. 역의 참 · 거짓은 원래 명제와 상관없어요.'),
  ('명제가 참이면 그 이도 반드시 참이다.', false,
      '「x = 2이면 x² = 4이다」는 참이지만 이 「x ≠ 2이면 x² ≠ 4이다」는 x = −2가 반례라서 거짓이에요.'),
];

/// 역 · 이 · 대우 보기용 조건 짝: (p, ~p, q, ~q, 원래 명제가 참인지).
(String, String, String, String, bool) _formPair(Random r) {
  final a = rnd(r, 2, 9);
  switch (rnd(r, 0, 4)) {
    case 0:
      return ('x = $a', 'x ≠ $a', 'x² = ${a * a}', 'x² ≠ ${a * a}', true);
    case 1:
      return ('x > $a', 'x ≤ $a', 'x² > ${a * a}', 'x² ≤ ${a * a}', true);
    case 2:
      return ('x > 0 그리고 y > 0', 'x ≤ 0 또는 y ≤ 0', 'xy > 0', 'xy ≤ 0', true);
    case 3:
      final b = rnd(r, 1, 9);
      return ('x = $a 그리고 y = $b', 'x ≠ $a 또는 y ≠ $b', 'x + y = ${a + b}', 'x + y ≠ ${a + b}', true);
    default:
      final r1 = rnd(r, 1, 6), r2 = r1 + rnd(r, 1, 4);
      return ('${quadOfRoots(r1, r2)} = 0', '${quadOfRoots(r1, r2)} ≠ 0', 'x = $r1', 'x ≠ $r1', false);
  }
}

ElemProblem _formChoice(Random r) {
  final (p, np, qq, nq, _) = _formPair(r);
  final forms = <String, String>{
    '역': ifThen(qq, p),
    '이': ifThen(np, nq),
    '대우': ifThen(nq, np),
  };
  final extra = [ifThen(p, qq), ifThen(qq, np), ifThen(np, qq), ifThen(p, nq)];
  final ask = pick(r, forms.keys.toList());
  final ans = forms[ask]!;
  final wrong = [for (final e in forms.entries) if (e.key != ask) e.value, ...extra];
  final how = switch (ask) {
    '역' => '역은 가정과 결론의 자리만 바꿔요(q → p).',
    '이' => '이는 자리는 그대로 두고 가정과 결론을 각각 부정해요(~p → ~q).',
    _ => '대우는 자리를 바꾸고 둘 다 부정해요(~q → ~p).',
  };
  return h1Choice(r, '명제 ${br(ifThen(p, qq))}의 ${eunNeun(ask)}?', ans, wrong, '$how 그래서 ${brYo(ans)}.');
}

/// 실수 조건 짝으로 역 · 이 · 대우의 참 · 거짓.
ElemProblem _formTruth(Random r) {
  final (p, qq) = _realPair(r);
  final pq = implies(p, qq), qp = implies(qq, p);
  final ask = pick(r, const ['역', '이', '대우']);
  final truth = ask == '대우' ? pq : qp;
  final form = switch (ask) {
    '역' => ifThen(qq.text, p.text),
    '이' => ifThen(p.neg, qq.neg),
    _ => ifThen(qq.neg, p.neg),
  };
  final why = switch (ask) {
    '대우' => '대우는 원래 명제와 참 · 거짓이 같아요. 원래 명제를 판단하면 돼요. ${_whyImplies(p, qq)}',
    '이' => '이는 역의 대우라서 역과 참 · 거짓이 같아요. 역 「q이면 p」를 판단하면 돼요. ${_whyImplies(qq, p)}',
    _ => '역은 「q이면 p」예요. ${_whyImplies(qq, p)}',
  };
  return h1Ox('실수 x에 대하여 명제 ${br(ifThen(p.text, qq.text))}의 $ask ${br(form)}는 참이다.', truth, why);
}

/// 귀류법 · 대우 증명에 대한 문장(O/X).
(String, bool, String) _proofFact(Random r) {
  final m = pick<int>(r, const [2, 3, 5, 7, 11]);
  final sq = '√$m';
  switch (rnd(r, 0, 5)) {
    case 0:
      return ('$sq${h1Batchim(sq) ? '이' : '가'} 무리수임을 귀류법으로 증명할 때는 먼저 $sq${h1Batchim(sq) ? '이' : '가'} 유리수라고 가정한다.', true,
          '귀류법은 결론을 부정해서 시작해요. 「무리수이다」의 부정은 「유리수이다」예요.');
    case 1:
      return ('$sq${h1Batchim(sq) ? '이' : '가'} 무리수임을 귀류법으로 증명할 때 $sq = {a/b}로 놓으면 a, b는 서로소인 자연수로 잡는다.', true,
          '서로소로 잡아 두어야 「a, b가 모두 $m의 배수」라는 결론이 가정에 모순이 돼요.');
    case 2:
      return ('자연수 n에 대하여 명제 「n²이 $m의 배수이면 n은 $m의 배수이다.」는 n이 $m의 배수일 때 n²이 $m의 배수임을 보이면 증명된다.', false,
          '그것은 역 「n이 $m의 배수이면 n²이 $m의 배수」를 증명한 거예요. 대우 「n이 $m의 배수가 아니면 n²도 $m의 배수가 아니다」를 보여야 해요.');
    case 3:
      return ('자연수 n에 대하여 명제 「n²이 $m의 배수이면 n은 $m의 배수이다.」는 n이 $m의 배수가 아닐 때 n²도 $m의 배수가 아님을 보이면 증명된다.', true,
          '그것이 대우 ~q → ~p예요. 대우가 참이면 원래 명제도 참이에요. n을 ${m}k + r로 놓고 계산하면 바로 보여요.');
    case 4:
      return ('명제 p → q를 증명하는 대신 그 역 q → p를 증명해도 된다.', false, '역은 원래 명제와 참 · 거짓이 다를 수 있어요. 대신 증명해도 되는 것은 대우 ~q → ~p예요.');
    default:
      return ('귀류법은 결론을 부정하였을 때 모순이 생김을 보여 명제가 참임을 증명하는 방법이다.', true,
          '결론을 부정하면 가정이나 이미 아는 사실과 부딪친다는 것을 보여요. 그러면 결론을 부정할 수 없으니 참이에요.');
  }
}

/// 대우 · 귀류법 증명 빈칸(5지).
ElemProblem _proofBlank(Random r) {
  final m = pick<int>(r, const [2, 3, 5, 7]);
  if (r.nextBool()) {
    final body = '다음은 자연수 n에 대하여 명제 「n²이 $m의 배수이면 n은 $m의 배수이다.」를 대우를 이용하여 증명한 것이다.\n'
        '주어진 명제의 대우는 「n이 $m의 배수가 아니면 n²은 (가)」이다.\n'
        'n = ${m}k + r (k는 0 이상의 정수, r은 $m보다 작은 자연수)로 놓으면\n'
        'n² = $m(${m}k² + 2kr) + (나)\n'
        '이고 (나)는 $m의 배수가 아니므로 n²은 $m의 배수가 아니다. 대우가 참이므로 주어진 명제도 참이다.\n';
    if (r.nextBool()) {
      return h1Choice(r, '$body(가)에 알맞은 것은?', '$m의 배수가 아니다', ['$m의 배수이다', '${m * m}의 배수이다', '$m의 약수이다', '$m의 배수가 아닐 수도 있다'],
          '대우는 결론의 부정(n이 $m의 배수가 아니다)을 가정으로, 가정의 부정(n²이 $m의 배수가 아니다)을 결론으로 써요.');
    }
    return h1Choice(r, '$body(나)에 알맞은 것은?', 'r²', ['r', '2r', '2kr', '${m}k²'],
        '(${m}k + r)² = ${m * m}k² + ${2 * m}kr + r² = $m(${m}k² + 2kr) + r²이에요. r은 1 이상 ${m - 1} 이하라서 r²은 $m의 배수가 아니에요(${eunNeun(m)} 소수).');
  }
  final sq = '√$m';
  final body = '다음은 $sq${h1Batchim(sq) ? '이' : '가'} 무리수임을 귀류법으로 증명한 것이다.\n'
      '$sq${h1Batchim(sq) ? '이' : '가'} 유리수라고 가정하면 $sq = {a/b} (a, b는 (가)인 자연수)로 놓을 수 있다.\n'
      '양변을 제곱하면 a² = ${m}b²이므로 a²은 $m의 배수이고, a도 $m의 배수이다.\n'
      'a = ${m}c로 놓으면 ${m}c² = b²이므로 b도 $m의 배수이다.\n'
      '이것은 a, b가 (가)라는 가정에 모순이므로 $sq${h1Batchim(sq) ? '은' : '는'} (나)이다.\n';
  if (r.nextBool()) {
    return h1Choice(r, '$body(가)에 알맞은 것은?', '서로소', ['짝수', '홀수', '$m의 배수', '소수'],
        'a, b를 더 이상 약분되지 않는 서로소로 잡아야 「둘 다 $m의 배수」가 모순이 돼요.');
  }
  return h1Choice(r, '$body(나)에 알맞은 것은?', '무리수', ['유리수', '정수', '자연수', '$m의 배수'],
      '유리수라고 가정했더니 모순이 생겼어요. 그러니 $sq${h1Batchim(sq) ? '은' : '는'} 유리수가 아닌 실수, 곧 무리수예요.');
}

ElemProblem _t3Check(Random r, int i) {
  switch (i % 5) {
    case 0:
      final f = pick(r, _formFacts);
      return h1Ox(f.$1, f.$2, f.$3);
    case 1:
      return _formTruth(r);
    case 2:
      return _formChoice(r);
    case 3:
      final f = _proofFact(r);
      return h1Ox(f.$1, f.$2, f.$3);
    default:
      return _proofBlank(r);
  }
}

ElemProblem _t3Count(Random r, int i) {
  switch (i % 4) {
    case 0:
      final n = rnd(r, 20, 60), b = rnd(r, 2, 5), a = b * rnd(r, 2, 4);
      final ans = n ~/ b - n ~/ a;
      return numQ('전체집합 U = {1, 2, 3, …, $n}에 대하여 명제 ${br('x가 $a의 배수이면 x는 $b의 배수이다.')}의 역의 반례의 개수는?', ans,
          '역은 「x가 $b의 배수이면 x는 $a의 배수이다」예요. 반례는 $b의 배수 중 $a의 배수가 아닌 수라서 ${n ~/ b} − ${n ~/ a} = ${yo(ans)}. '
              '(원래 명제는 참이에요. $a의 배수는 모두 $b의 배수거든요.)');
    case 1:
      final ab = pickDistinct(r, 2, 1, 9);
      final a = ab[0], b = ab[1];
      return numQ('명제 ${br('${quadOfRoots(a, b)} ≠ 0이면 x ≠ k이다.')}가 참이 되도록 하는 모든 실수 k의 값의 합은?', a + b,
          '풀이 1(직접): 「≠」가 들어간 가정은 다루기 어려워요.\n'
              '풀이 2(대우): 대우 「x = k이면 ${quadOfRoots(a, b)} = 0이다」가 참이면 돼요. 곧 k가 방정식의 근이어야 해서 k = $a 또는 k = ${yo(b)}. 합은 ${yo(a + b)}.\n'
              '발상 트리거: 가정 · 결론에 ≠가 있으면 대우로 바꿔 =로 만들어요.');
    case 2:
      final a = rnd(r, 1, 12), b = rnd(r, 1, 12);
      return numQ('실수 x, y에 대하여 명제 ${br('x + y ≤ k이면 x ≤ $a 또는 y ≤ $b이다.')}가 참이 되도록 하는 실수 k의 최댓값은?', a + b,
          '대우 「x > $a 그리고 y > $b이면 x + y > k이다」를 봐요. x > $a, y > $b이면 x + y > ${eunNeun(a + b)} 늘 성립하니 k ≤ ${a + b}이면 참이에요. '
              'k가 ${a + b}보다 크면 x, y를 $a, $b보다 조금씩만 크게 잡은 반례가 생겨요. 최댓값은 ${yo(a + b)}.');
    default:
      final (p, qq) = _realPair(r);
      final pq = implies(p, qq), qp = implies(qq, p);
      final ans = (pq ? 1 : 0) + (qp ? 2 : 0);
      return numQ('실수 x에 대하여 명제 ${br(ifThen(p.text, qq.text))}의 역, 이, 대우 중 참인 것의 개수는?', ans,
          '대우는 원래 명제와, 이는 역과 참 · 거짓이 같아요. 원래 명제는 ${pq ? '참' : '거짓'}, 역은 ${qp ? '참' : '거짓'}이에요. '
              '${pq ? '' : '(원래 명제 반례 ${xIs(counterOf(p, qq)!)}) '}${qp ? '' : '(역의 반례 ${xIs(counterOf(qq, p)!)}) '}그래서 $ans개예요.');
  }
}

ElemProblem _t3Proof(Random r, int i) {
  switch (i % 3) {
    case 0:
      return _formChoice(r);
    case 1:
      return _proofBlank(r);
    default:
      final a = rnd(r, 1, 9), b = rnd(r, 1, 9);
      return numQ('양수 x, y에 대하여 명제 ${br('xy < k이면 x < $a 또는 y < $b이다.')}가 참이 되도록 하는 실수 k의 최댓값은?', a * b,
          '대우 「x ≥ $a 그리고 y ≥ $b이면 xy ≥ k이다」를 봐요. 이때 xy의 최솟값은 $a × $b = ${yo(a * b)}(x = $a, y = $b). '
              '그래서 k ≤ ${a * b}일 때 참이고 최댓값은 ${yo(a * b)}.\n발상 트리거: 결론이 「또는」이면 대우로 바꿔 「그리고」 조건 두 개를 함께 쓰면 편해요.');
  }
}

final ElemTree _h1Prop3 = manuscriptTree(
  id: '고1-명제-03',
  title: '명제의 역 · 대우와 귀류법',
  codes: _codes3,
  summary: '명제 p → q의 역은 q → p, 이는 ~p → ~q, 대우는 ~q → ~p예요. 명제와 대우는 참 · 거짓이 늘 같고(P ⊂ Q ⇔ Qᶜ ⊂ Pᶜ), 역과 이도 서로 같아요. '
      '직접 보이기 어려운 명제는 대우를 증명하거나, 결론을 부정해 모순을 끌어내는 귀류법으로 증명해요.',
  stages: [
    stage('고1-명제-03', 'check', _check, '개념 이해', 30, 'H1-PROP-03-K', _t3Check),
    stage('고1-명제-03', 'compute', _c, '역 · 대우 활용', 40, 'H1-PROP-03-C', _t3Count),
    stage('고1-명제-03', 'compute2', _c, '대우 · 귀류법 증명', 45, 'H1-PROP-03-D', _t3Proof),
  ],
);

// ───────────────────────── 04 충분조건 · 필요조건 ─────────────────────────

/// 조건 이름 뒤 은/는 · 이/가(r은 「알」로 읽어 받침이 있다).
String _eun(String n) => n.endsWith('r') ? '$n은' : '$n는';

const List<(String, bool, String)> _relFacts = [
  ('p ⇒ q이면 p는 q이기 위한 충분조건이다.', true, 'p이기만 하면 q가 보장되니 p는 q가 되기에 「충분」해요.'),
  ('p ⇒ q이면 p는 q이기 위한 필요조건이다.', false, 'p ⇒ q이면 q가 p의 필요조건이에요. 화살표가 나가는 쪽이 충분, 들어오는 쪽이 필요예요.'),
  ('P ⊂ Q이면 q는 p이기 위한 필요조건이다.', true, 'P ⊂ Q는 p ⇒ q예요. 화살표를 받는 q가 필요조건이에요.'),
  ('Q ⊂ P이면 p는 q이기 위한 충분조건이다.', false, 'Q ⊂ P는 q ⇒ p예요. p는 q이기 위한 필요조건이에요.'),
  ('P = Q이면 p는 q이기 위한 필요충분조건이다.', true, 'P ⊂ Q이고 Q ⊂ P이니 p ⇔ q예요.'),
  ('p가 q이기 위한 충분조건이면 ~q는 ~p이기 위한 충분조건이다.', true, 'p ⇒ q이면 대우 ~q ⇒ ~p도 참이에요.'),
  ('p가 q이기 위한 필요조건이면 ~p는 ~q이기 위한 필요조건이다.', false,
      'q ⇒ p이면 대우는 ~p ⇒ ~q라서 ~p는 ~q이기 위한 충분조건이에요. 필요조건이 되려면 ~q ⇒ ~p, 곧 p ⇒ q여야 해요.'),
  ('P ∩ Q = P이면 p는 q이기 위한 충분조건이다.', true, 'P ∩ Q = P는 P ⊂ Q, 곧 p ⇒ q예요.'),
  ('P ∪ Q = P이면 p는 q이기 위한 충분조건이다.', false, 'P ∪ Q = P는 Q ⊂ P, 곧 q ⇒ p예요. p는 필요조건이에요.'),
];

const List<(String, bool, String)> _twoVarFacts = [
  ('xy = 0은 x = 0이기 위한 필요조건이다.', true, 'x = 0이면 xy = 0이에요(x = 0 ⇒ xy = 0). 거꾸로 xy = 0이어도 y = 0일 수 있어요.'),
  ('xy = 0은 x = 0이기 위한 충분조건이다.', false, '반례: x = 1, y = 0이면 xy = 0이지만 x ≠ 0이에요.'),
  ('x² + y² = 0은 x = 0 그리고 y = 0이기 위한 필요충분조건이다.', true, '실수의 제곱은 0 이상이라 합이 0이면 둘 다 0이고, 거꾸로도 성립해요.'),
  ('x > 0 그리고 y > 0은 xy > 0이기 위한 필요조건이다.', false, '반례: x = y = −1이면 xy > 0이지만 x > 0이 아니에요. 충분조건이기만 해요.'),
  ('x > 0 그리고 y > 0은 xy > 0이기 위한 충분조건이다.', true, '양수끼리 곱하면 양수예요.'),
  ('x + y > 0 그리고 xy > 0은 x > 0 그리고 y > 0이기 위한 필요충분조건이다.', true,
      'xy > 0이면 두 수의 부호가 같고, 합이 양수이니 둘 다 양수예요. 거꾸로도 성립해요.'),
  ('x = y는 x² = y²이기 위한 충분조건이다.', true, 'x = y이면 제곱도 같아요.'),
  ('x² = y²은 x = y이기 위한 충분조건이다.', false, '반례: x = 1, y = −1이면 x² = y²이지만 x ≠ y예요. x² = y² ⇔ x = y 또는 x = −y예요.'),
  ('|x| + |y| = 0은 x = 0 그리고 y = 0이기 위한 필요충분조건이다.', true, '절댓값은 0 이상이라 합이 0이면 둘 다 0이에요.'),
  ('x > y는 x² > y²이기 위한 충분조건이다.', false, '반례: x = 1, y = −2이면 x > y이지만 x² = 1 < 4 = y²이에요.'),
  ('|x + y| = |x| + |y|는 xy ≥ 0이기 위한 필요충분조건이다.', true, '두 수의 부호가 같거나 하나가 0일 때만 절댓값이 그대로 더해져요.'),
];

/// 관계를 알아볼 실수 조건 짝(1학기 인수분해 · 절댓값 · 이차부등식 조건 포함).
(PCond, PCond) _relPair(Random r) {
  final a = rnd(r, 1, 7);
  switch (rnd(r, 0, 9)) {
    case 0:
      return r.nextBool() ? (condEq(a), condSq(a)) : (condSq(a), condEq(a));
    case 1:
      final r1 = rnd(r, -4, 4), r2 = r1 + rnd(r, 1, 5);
      return r.nextBool() ? (condQuadEq(r1, r2), condOr(r1, r2)) : (condQuadEq(r1, r2), condOr(r1, r2 + 1));
    case 2:
      final c = rnd(r, -3, 4), d = rnd(r, 1, 4);
      return (condAbs(c, d, strict: true), condBetween(c - d, c + d + rnd(r, 0, 1), loStrict: true, hiStrict: true));
    case 3:
      final b = a + rnd(r, 1, 4);
      return r.nextBool() ? (condGe(b, strict: true), condGe(a, strict: true)) : (condGe(a, strict: true), condGe(b, strict: true));
    case 4:
      final r1 = rnd(r, -3, 3), r2 = r1 + rnd(r, 2, 5);
      return (condQuadLe(r1, r2), condGe(rnd(r, r1 - 2, r2)));
    case 5:
      final r1 = rnd(r, -3, 3), r2 = r1 + rnd(r, 2, 5);
      final c = rnd(r, r1, r2), d = rnd(r, 1, 4);
      return r.nextBool() ? (condAbs(c, d), condQuadLe(r1, r2)) : (condQuadLe(r1, r2), condAbs(c, d));
    case 6:
      return r.nextBool() ? (condSqGt(a), condGe(a, strict: true)) : (condGe(a, strict: true), condSqGt(a));
    case 7:
      return (condSqLe(a), condAbs(0, a + rnd(r, 0, 1)));
    case 8:
      final b = a + rnd(r, 1, 5);
      return (condGe(a), condLe(b));
    default:
      final r1 = rnd(r, -3, 3), r2 = r1 + rnd(r, 1, 4);
      return r.nextBool() ? (condQuadLe(r1, r2, strict: true), condBetween(r1, r2)) : (condBetween(r1, r2), condQuadLe(r1, r2, strict: true));
  }
}

String _relWhy(PCond p, PCond q) {
  final rel = relOf(p, q);
  final notes = [
    'p: ${solvedNote(p)}',
    'q: ${solvedNote(q)}',
  ].join(', ');
  final pq = implies(p, q), qp = implies(q, p);
  final arrows = '${pq ? 'p ⇒ q' : 'p ⇒ q 아님(반례 ${xIs(counterOf(p, q)!)})'}, ${qp ? 'q ⇒ p' : 'q ⇒ p 아님(반례 ${xIs(counterOf(q, p)!)})'}';
  return '진리집합부터 구해요(1학기 인수분해 · 절댓값 · 부등식 풀이). $notes.\n$arrows. 그래서 p는 q이기 위한 ${rel.koYo}.';
}

ElemProblem _relPick(Random r, PRel target) {
  (PCond, PCond) find(bool Function(PRel) ok) {
    while (true) {
      final pr = _relPair(r);
      if (ok(relOf(pr.$1, pr.$2))) return pr;
    }
  }

  String label((PCond, PCond) pr) => 'p: ${pr.$1.text}, q: ${pr.$2.text}';
  final ans = find((x) => x == target);
  final wrong = <String>{};
  var guard = 0;
  while (wrong.length < 4 && guard++ < 300) {
    final w = find((x) => x != target);
    final l = label(w);
    if (l != label(ans)) wrong.add(l);
  }
  final what = switch (target) {
    PRel.suff => '충분조건이지만 필요조건이 아닌',
    PRel.nec => '필요조건이지만 충분조건이 아닌',
    PRel.iff => '필요충분조건인',
    PRel.none => '충분조건도 필요조건도 아닌',
  };
  return h1Choice(r, '다음 중 p가 q이기 위한 $what 것은?', label(ans), wrong, _relWhy(ans.$1, ans.$2));
}

/// 세 조건의 연쇄(P ⊂ Q ⊂ R 꼴)에서 항상 참인 것 고르기.
ElemProblem _chainChoice(Random r) {
  final names = ['p', 'q', 'r']..shuffle(r);
  // names[0] ⇒ names[1] ⇒ names[2]
  String premise(String x, String y) => switch (rnd(r, 0, 2)) {
        0 => '${_eun(x)} $y이기 위한 충분조건',
        1 => '${_eun(y)} $x이기 위한 필요조건',
        _ => '명제 ~$y → ~$x${x.endsWith('r') ? '이' : '가'} 참',
      };
  final s1 = premise(names[0], names[1]), s2 = premise(names[1], names[2]);
  int idx(String n) => names.indexOf(n);
  final truths = <String>[], falses = <String>[];
  for (final x in names) {
    for (final y in names) {
      if (x == y) continue;
      (idx(x) < idx(y) ? truths : falses).add('${_eun(x)} $y이기 위한 충분조건이다.');
      (idx(x) > idx(y) ? truths : falses).add('${_eun(x)} $y이기 위한 필요조건이다.');
      (idx(y) < idx(x) ? truths : falses).add('~${_eun(x)} ~$y이기 위한 충분조건이다.');
    }
  }
  final ans = pick(r, truths);
  return h1Choice(r, '세 조건 p, q, r에 대하여 $s1이고, $s2일 때, 다음 중 항상 참인 것은?', ans, falses..shuffle(r),
      '주어진 조건을 화살표로 쓰면 ${names[0]} ⇒ ${names[1]} ⇒ ${lyo(names[2])}. 진리집합으로는 ${names[0].toUpperCase()} ⊂ ${names[1].toUpperCase()} ⊂ ${lyo(names[2].toUpperCase())}. '
          '화살표를 따라가면 ${names[0]} ⇒ ${names[2]}도 참이고, 대우로 ~${names[2]} ⇒ ~${names[1]} ⇒ ~${lyo(names[0])}. '
          '화살표가 나가는 쪽이 충분조건, 들어오는 쪽이 필요조건이에요.');
}

ElemProblem _t4Check(Random r, int i) {
  switch (i % 5) {
    case 0:
      final f = pick(r, _relFacts);
      return h1Ox('두 조건 p, q의 진리집합을 각각 P, Q라 할 때, ${f.$1}', f.$2, f.$3);
    case 1:
      final (p, qq) = _relPair(r);
      final kind = rnd(r, 0, 2);
      final pq = implies(p, qq), qp = implies(qq, p);
      final (word, truth) = switch (kind) { 0 => ('충분조건', pq), 1 => ('필요조건', qp), _ => ('필요충분조건', pq && qp) };
      return h1Ox('두 조건 p: ${p.text}, q: ${qq.text}에 대하여 p는 q이기 위한 $word이다.', truth, _relWhy(p, qq));
    case 2:
      return _relPick(r, pick(r, const [PRel.suff, PRel.nec, PRel.iff]));
    case 3:
      final f = pick(r, _twoVarFacts);
      return h1Ox('실수 x, y에 대하여 ${f.$1}', f.$2, f.$3);
    default:
      return _chainChoice(r);
  }
}

ElemProblem _t4Count(Random r, int i) {
  switch (i % 4) {
    case 0:
      final a = rnd(r, 1, 12), b = a + rnd(r, 2, 8);
      final strict = r.nextBool();
      final ans = strict ? a - 1 : a;
      return numQ('두 조건 p: ${betweenText(a, b)}, q: x ${strict ? '>' : '≥'} k에 대하여 p가 q이기 위한 충분조건이 되도록 하는 정수 k의 최댓값은?', ans,
          'p ⇒ q, 곧 P ⊂ Q여야 해요. P의 가장 작은 수 $a도 Q에 들어가야 하니 ${yo(strict ? 'k < $a' : 'k ≤ $a')}. 정수 k의 최댓값은 ${yo(ans)}.'
              '${strict ? ' 등호가 없어서 k = ${eunNeun(a)} 안 돼요.' : ''}');
    case 1:
      final c = rnd(r, 0, 9), d = rnd(r, 1, 6);
      return numQ('두 조건 p: |${xMinus(c)}| ≤ $d, q: x ≤ k에 대하여 q가 p이기 위한 필요조건이 되도록 하는 실수 k의 최솟값은?', c + d,
          '「q가 p이기 위한 필요조건」은 p ⇒ q예요. p는 ${yo(betweenText(c - d, c + d))}(1학기 절댓값 부등식). '
              'P ⊂ Q이려면 k ≥ ${c + d}이니 최솟값은 ${yo(c + d)}.');
    case 2:
      final r1 = rnd(r, -3, 5), r2 = r1 + rnd(r, 1, 6);
      final e = rnd(r, (r2 - r1 + 1) ~/ 2, (r2 - r1 + 1) ~/ 2 + 3);
      final ans = 2 * e - (r2 - r1) + 1;
      return numQ('두 조건 p: ${quadOfRoots(r1, r2)} ≤ 0, q: |x − k| ≤ $e에 대하여 p가 q이기 위한 충분조건이 되도록 하는 정수 k의 개수는?', ans,
          'p: (${xMinus(r1)})(${xMinus(r2)}) ≤ 0 ⇔ ${betweenText(r1, r2)}, q: k − $e ≤ x ≤ k + ${yo(e)}. '
              'P ⊂ Q이려면 k − $e ≤ ${numText(r1)}이고 ${numText(r2)} ≤ k + $e, 곧 ${numText(r2 - e)} ≤ k ≤ ${yo(numText(r1 + e))}. 정수 k는 ${yo(ans)}.');
    default:
      final a = rnd(r, -4, 4), e = rnd(r, 1, 3), b = a + 2 * e + rnd(r, 0, 6);
      final ans = b - a - 2 * e + 1;
      return numQ('두 조건 p: |x − k| ≤ $e, q: ${betweenText(a, b)}에 대하여 p가 q이기 위한 충분조건이 되도록 하는 정수 k의 개수는?', ans,
          'p ⇔ k − $e ≤ x ≤ k + ${yo(e)}. P ⊂ Q이려면 ${numText(a)} ≤ k − $e이고 k + $e ≤ ${numText(b)}, 곧 ${numText(a + e)} ≤ k ≤ ${numText(b - e)}. 정수 k는 ${yo(ans)}.');
  }
}

ElemProblem _t4Rel(Random r, int i) {
  switch (i % 3) {
    case 0:
      return _relPick(r, pick(r, PRel.values));
    case 1:
      return _chainChoice(r);
    default:
      final ab = pickDistinct(r, 2, 1, 9)..shuffle(r);
      final a = ab[0], b = ab[1];
      return numQ('두 조건 p: ${quadOfRoots(min(a, b), max(a, b))} = 0, q: x = $a 또는 x = k에 대하여 p가 q이기 위한 필요충분조건이 되도록 하는 상수 k의 값은? (단, k ≠ $a)', b,
          '필요충분조건이면 두 진리집합이 같아요. P = {${min(a, b)}, ${max(a, b)}}(인수분해), Q = {$a, k}이니 k = ${yo(b)}.');
  }
}

final ElemTree _h1Prop4 = manuscriptTree(
  id: '고1-명제-04',
  title: '충분조건 · 필요조건',
  codes: _codes4,
  summary: 'p ⇒ q일 때 p는 q이기 위한 충분조건, q는 p이기 위한 필요조건이에요. 화살표가 나가는 쪽이 충분, 들어오는 쪽이 필요이고, 양쪽이면 필요충분조건(p ⇔ q)이에요. '
      '진리집합으로는 P ⊂ Q예요. 1학기에 배운 방정식 · 부등식 풀이는 조건을 진리집합으로 바꾸는 도구예요.',
  stages: [
    stage('고1-명제-04', 'check', _check, '개념 이해', 30, 'H1-PROP-04-K', _t4Check),
    stage('고1-명제-04', 'compute', _c, '조건이 되는 범위', 40, 'H1-PROP-04-C', _t4Count),
    stage('고1-명제-04', 'compute2', _c, '조건 판별 · 세 조건', 40, 'H1-PROP-04-D', _t4Rel),
  ],
);

// ───────────────────────── 05 절대부등식과 산술 · 기하평균 ─────────────────────────

const List<(String, bool, String)> _ineqFacts = [
  ('a > 0, b > 0일 때, {a + b/2} ≥ √{ab}이다.', true, '산술평균은 기하평균보다 작지 않아요. (√a − √b)² ≥ 0을 전개하면 바로 나와요.'),
  ('a > 0, b > 0일 때, {a + b/2} ≥ √{ab}에서 등호는 a = b일 때만 성립한다.', true, '(√a − √b)² = 0일 때, 곧 a = b일 때만 등호예요.'),
  ('실수 a, b에 대하여 a + b ≥ 2√{ab}이다.', false, '양수 조건이 꼭 필요해요. 반례: a = b = −1이면 왼쪽은 −2, 오른쪽은 2예요.'),
  ('실수 a, b에 대하여 a² + b² ≥ 2ab이다.', true, 'a² + b² − 2ab = (a − b)² ≥ 0이에요. 등호는 a = b일 때예요.'),
  ('실수 a, b에 대하여 a² + b² > 2ab이다.', false, 'a = b이면 양쪽이 같아요. 반례: a = b = 1. 등호가 성립하는 경우를 빼면 안 돼요.'),
  ('실수 a, b에 대하여 |a| + |b| ≥ |a + b|이다.', true, '양변이 0 이상이라 제곱해서 비교해요. (|a| + |b|)² − |a + b|² = 2(|ab| − ab) ≥ 0이에요.'),
  ('실수 a, b에 대하여 |a + b| ≥ |a| + |b|이다.', false, '반례: a = 1, b = −1이면 왼쪽은 0, 오른쪽은 2예요.'),
  ('모든 실수 x에 대하여 x² + 1 > 2x이다.', false, 'x² − 2x + 1 = (x − 1)² ≥ 0이라 x = 1이면 등호예요. > 는 성립하지 않아요.'),
  ('모든 실수 x에 대하여 x² + 1 ≥ 2x이다.', true, 'x² − 2x + 1 = (x − 1)² ≥ 0이에요.'),
  ('실수 a, b에 대하여 a² + b² ≥ ab이다.', true, 'a² − ab + b² = (a − {b/2})² + {3b²/4} ≥ 0이에요.'),
  ('실수 a, b에 대하여 a > b이면 a² > b²이다.', false, '반례: a = 1, b = −2이면 a > b이지만 a² < b²이에요. 이건 절대부등식이 아니에요.'),
];

/// 절대부등식(모든 실수에서 성립) · 아닌 것 묶음. (글, 성립하는지)
(String, bool) _absIneq(Random r, bool want) {
  final k = rnd(r, 1, 6);
  final pool = want
      ? <String>[
          'x² + 1 ≥ 2x',
          '${quadText(2 * k, k * k)} ≥ 0',
          '${quadText(-2 * k, k * k + rnd(r, 1, 5))} > 0',
          'a² + b² ≥ 2ab',
          '|a| + |b| ≥ |a + b|',
          'a² + b² + c² ≥ ab + bc + ca',
          '${quadText(2 * k, k * k + rnd(r, 1, 5))} > 0',
        ]
      : <String>[
          'x² > 0',
          '${quadText(2 * k, k * k)} > 0',
          '${quadText(-2 * k, k * k - rnd(r, 1, 5))} > 0',
          '|a + b| ≥ |a| + |b|',
          'a² + b² > 2ab',
          'x + ${k * k} > x²',
          '${quadText(2 * k, k * k - rnd(r, 0, 4))} > 0',
        ];
  return (pick(r, pool), want);
}

ElemProblem _absChoice(Random r) {
  final findNon = r.nextBool();
  final ans = _absIneq(r, !findNon).$1;
  final wrong = <String>{};
  var guard = 0;
  while (wrong.length < 6 && guard++ < 300) {
    final w = _absIneq(r, findNon).$1;
    if (w != ans) wrong.add(w);
  }
  return h1Choice(
    r,
    findNon ? '다음 중 모든 실수에 대하여 항상 성립하는 부등식(절대부등식)이 아닌 것은?' : '다음 중 모든 실수에 대하여 항상 성립하는 부등식(절대부등식)인 것은?',
    ans,
    wrong,
    findNon
        ? '${ans.startsWith('x') ? '완전제곱식으로 바꾸거나 판별식을 보면' : '반례를 넣어 보면'} ${eunNeun(ans)} 등호나 반대 부호가 되는 값이 있어요. 나머지는 (완전제곱식) ≥ 0 꼴이거나 판별식이 음수라서 늘 성립해요.'
        : '$ans만 늘 성립해요. 이차식은 (완전제곱식) + (양수) 꼴인지, 판별식 D < 0인지 확인해요. 나머지는 등호가 되거나 반대가 되는 값(반례)이 있어요.',
  );
}

/// ax + b/x (x > 0)의 최솟값 묶음: b = a·x0²이면 최솟값 2a·x0 (x = x0일 때).
({int a, int b, int x0, int min}) _amgm(Random r) {
  final a = rnd(r, 1, 5), x0 = rnd(r, 1, 6);
  return (a: a, b: a * x0 * x0, x0: x0, min: 2 * a * x0);
}

String _amgmWhy(({int a, int b, int x0, int min}) g) =>
    '${ax(g.a)} > 0, ${frac(g.b, 'x')} > 0이고 곱이 ${ax(g.a)} × ${frac(g.b, 'x')} = ${ro(g.a * g.b)} 일정해요. '
    '산술 · 기하평균에서 ${ax(g.a)} + ${frac(g.b, 'x')} ≥ 2√{${g.a * g.b}} = ${yo(g.min)}. '
    '등호는 ${ax(g.a)} = ${frac(g.b, 'x')}, 곧 x = ${g.x0}일 때 성립하니 최솟값은 ${yo(g.min)}.';

ElemProblem _trapChoice(Random r) {
  final ab = pick(r, const [(1, 4), (1, 9), (4, 9), (1, 16), (4, 25), (9, 16), (1, 25)]);
  final a = ab.$1, b = ab.$2;
  final sa = isqrt(a)!, sb = isqrt(b)!;
  final ans = (sa + sb) * (sa + sb), trap = 4 * sa * sb;
  return h1Choice(r, 'x > 0일 때, (x + ${frac(a, 'x')})(x + ${frac(b, 'x')})의 최솟값은?', '$ans', [
    '$trap',
    '${a + b}',
    '${2 * sa * sb}',
    '${ans + 1}',
    '${ans - 1}',
  ], '함정: x + ${frac(a, 'x')} ≥ ${2 * sa}, x + ${frac(b, 'x')} ≥ ${yo(2 * sb)}. 곱해서 ${ira(trap)} 하면 틀려요. 앞은 x = $sa, 뒤는 x = $sb일 때 등호라서 동시에 등호가 될 수 없거든요.\n'
      '바른 풀이: 전개하면 x² + ${frac(a * b, 'x²')} + ${a + b} ≥ 2√{${a * b}} + ${a + b} = ${yo(ans)}. 등호는 x² = ${sa * sb}일 때 성립해요.\n'
      '발상 트리거: 산술 · 기하평균을 두 번 쓰면 등호 조건이 같은지 꼭 확인해요.');
}

ElemProblem _t5Check(Random r, int i) {
  switch (i % 5) {
    case 0:
      if (r.nextInt(3) == 0) {
        final k = rnd(r, 2, 7);
        final sq = r.nextBool();
        final m = sq ? k * k : pick<int>(r, const [2, 3, 5, 6, 7, 8]);
        // x + m/x ≥ 2k: 참 ⇔ 2√m ≥ 2k ⇔ m ≥ k²
        final t = m >= k * k;
        return h1Ox('x > 0일 때, x + ${frac(m, 'x')} ≥ ${2 * k}이다.', t,
            t
                ? '산술 · 기하평균에서 x + ${frac(m, 'x')} ≥ 2√$m${sq ? ' = ${2 * k}' : ''}이고 2√$m ≥ ${yo(2 * k)}.'
                : 'x + ${frac(m, 'x')}의 최솟값은 2√$m인데 이것은 ${2 * k}보다 작아요. x = √$m이면 반례예요.');
      }
      final f = pick(r, _ineqFacts);
      return h1Ox(f.$1, f.$2, f.$3);
    case 1:
      final g = _amgm(r);
      final right = r.nextBool();
      final fakes = {g.a + g.b, g.a * g.x0, 4 * g.a * g.x0, g.min + 1, g.min + 2}..remove(g.min);
      final shown = right ? g.min : pick(r, fakes.toList());
      return h1Ox('x > 0일 때, ${ax(g.a)} + ${frac(g.b, 'x')}의 최솟값은 $shown이다.', right, _amgmWhy(g));
    case 2:
      final g = _amgm(r);
      return h1Choice(r, 'x > 0일 때, ${ax(g.a)} + ${frac(g.b, 'x')}의 최솟값은?', '${g.min}',
          ['${g.a + g.b}', '${g.a * g.x0}', '${4 * g.a * g.x0}', '${g.min + 1}', '${g.min + 2}', '${g.min - 1}', '${g.min + 3}', '${g.min + 4}'], _amgmWhy(g));
    case 3:
      if (r.nextBool()) {
        final s = rnd(r, 3, 9);
        final right = r.nextBool();
        final shown = right ? s * s : pick(r, [2 * s * s, 4 * s * s, 2 * s]);
        return h1Ox('x > 0, y > 0이고 x + y = ${2 * s}일 때, xy의 최댓값은 $shown이다.', right,
            '${2 * s} = x + y ≥ 2√{xy}이니 √{xy} ≤ $s, 곧 xy ≤ ${yo(s * s)}. 등호는 x = y = $s일 때라서 최댓값은 ${yo(s * s)}.');
      }
      final ab = pick(r, const [(1, 4), (1, 9), (4, 9), (1, 16), (9, 16)]);
      final sa = isqrt(ab.$1)!, sb = isqrt(ab.$2)!;
      final ans = (sa + sb) * (sa + sb), trap = 4 * sa * sb;
      final right = r.nextBool();
      return h1Ox('x > 0일 때, (x + ${frac(ab.$1, 'x')})(x + ${frac(ab.$2, 'x')})의 최솟값은 ${right ? ans : trap}이다.', right,
          '각각 산술 · 기하평균을 써서 ${2 * sa} × ${2 * sb} = ${eulReul(trap)} 얻으면 틀려요. 두 등호 조건 x = $sa, x = ${eunNeun(sb)} 동시에 성립하지 않아요. '
              '전개하면 x² + ${frac(ab.$1 * ab.$2, 'x²')} + ${ab.$1 + ab.$2} ≥ ${2 * sa * sb} + ${ab.$1 + ab.$2} = ${yo(ans)}.');
    default:
      return _absChoice(r);
  }
}

ElemProblem _t5Min(Random r, int i) {
  switch (i % 5) {
    case 0:
      final g = _amgm(r);
      return numQ('x > 0일 때, ${ax(g.a)} + ${frac(g.b, 'x')}의 최솟값은?', g.min, _amgmWhy(g));
    case 1:
      final k = rnd(r, 2, 12);
      return numQ('x > 0, y > 0이고 xy = ${k * k}일 때, x + y의 최솟값은?', 2 * k,
          'x + y ≥ 2√{xy} = 2√{${k * k}} = ${yo(2 * k)}. 등호는 x = y = $k일 때예요. 곱이 일정하면 합의 최솟값을 구할 수 있어요.');
    case 2:
      final s = rnd(r, 2, 12);
      return numQ('x > 0, y > 0이고 x + y = ${2 * s}일 때, xy의 최댓값은?', s * s,
          '${2 * s} = x + y ≥ 2√{xy}이니 √{xy} ≤ $s, xy ≤ ${yo(s * s)}. 등호는 x = y = $s일 때예요. 합이 일정하면 곱의 최댓값을 구할 수 있어요.');
    case 3:
      final c = rnd(r, 1, 9), m = rnd(r, 1, 6);
      return numQ('x > $c일 때, x + ${frac(m * m, xMinus(c))}의 최솟값은?', c + 2 * m,
          '풀이 1(그대로): x와 ${frac(m * m, xMinus(c))}의 곱이 일정하지 않아서 산술 · 기하평균을 바로 쓸 수 없어요.\n'
              '풀이 2(모양 맞추기): x = (${xMinus(c)}) + ${ro(c)} 보면 (${xMinus(c)}) + ${frac(m * m, xMinus(c))} + $c ≥ 2√{${m * m}} + $c = ${yo(c + 2 * m)}. '
              '등호는 ${xMinus(c)} = $m, 곧 x = ${c + m}일 때예요.\n발상 트리거: 분모와 똑같은 식을 앞에 만들어 곱이 일정하게 해요.');
    default:
      final g = _amgm(r);
      return numQ('x > 0일 때, ${ax(g.a)} + ${frac(g.b, 'x')}의 값이 최소가 되도록 하는 x의 값은?', g.x0,
          '등호 조건 ${ax(g.a)} = ${frac(g.b, 'x')}에서 ${ax(g.a, 'x²')} = ${g.b}, x² = ${g.x0 * g.x0}이고 x > 0이니 x = ${yo(g.x0)}. 이때 최솟값은 ${yo(g.min)}.');
  }
}

ElemProblem _t5Use(Random r, int i) {
  switch (i % 4) {
    case 0:
      final k = rnd(r, 2, 8);
      return numQ('양수 a, b에 대하여 (a + b)(${frac(1, 'a')} + ${frac(k * k, 'b')})의 최솟값은?', (1 + k) * (1 + k),
          '전개하면 1 + ${k * k} + ${frac('${k * k}a', 'b')} + ${frac('b', 'a')}예요. 뒤의 두 항은 곱이 ${ro(k * k)} 일정하니 합은 2√{${k * k}} = ${2 * k} 이상이에요. '
              '그래서 ${1 + k * k} + ${2 * k} = ${yo((1 + k) * (1 + k))}. 등호는 b = ${k}a일 때예요.');
    case 1:
      final t = pick(r, const [(3, 4, 5), (4, 3, 5), (6, 8, 10), (8, 6, 10), (5, 12, 13), (12, 5, 13)]);
      final rr = rnd(r, 1, 5);
      return numQ('실수 x, y에 대하여 x² + y² = ${rr * rr}일 때, ${t.$1}x + ${t.$2}y의 최댓값은?', rr * t.$3,
          '코시-슈바르츠 부등식 (${t.$1}² + ${t.$2}²)(x² + y²) ≥ (${t.$1}x + ${t.$2}y)²에서 ${t.$1 * t.$1 + t.$2 * t.$2} × ${rr * rr} ≥ (${t.$1}x + ${t.$2}y)²이에요. '
              '그래서 −${rr * t.$3} ≤ ${t.$1}x + ${t.$2}y ≤ ${yo(rr * t.$3)}. 등호는 {x/${t.$1}} = {y/${t.$2}}일 때라서 최댓값은 ${yo(rr * t.$3)}.');
    case 2:
      final ab = pick(r, const [(1, 2), (2, 1), (1, 3), (3, 1), (2, 3), (3, 2)]);
      final s = ab.$1 * ab.$1 + ab.$2 * ab.$2, tt = rnd(r, 1, 3);
      return numQ('실수 x, y에 대하여 ${ax(ab.$1)} + ${ax(ab.$2, 'y')} = ${s * tt}일 때, x² + y²의 최솟값은?', s * tt * tt,
          '코시-슈바르츠 부등식 (${ab.$1}² + ${ab.$2}²)(x² + y²) ≥ (${ax(ab.$1)} + ${ax(ab.$2, 'y')})²에서 $s(x² + y²) ≥ ${s * tt}²이에요. '
              '그래서 x² + y² ≥ ${yo(s * tt * tt)}. 등호는 x = ${ab.$1 * tt}, y = ${ab.$2 * tt}일 때예요.');
    default:
      return _trapChoice(r);
  }
}

final ElemTree _h1Prop5 = manuscriptTree(
  id: '고1-명제-05',
  title: '절대부등식과 산술 · 기하평균',
  codes: _codes5,
  summary: '모든 실수에서 늘 성립하는 부등식이 절대부등식이에요. a > 0, b > 0일 때 {a + b/2} ≥ √{ab}(등호는 a = b)이고, '
      '합이 일정하면 곱의 최댓값, 곱이 일정하면 합의 최솟값을 구할 수 있어요. 최솟값이라고 말하려면 등호가 실제로 성립하는지 꼭 확인해요.',
  stages: [
    stage('고1-명제-05', 'check', _check, '개념 이해', 30, 'H1-PROP-05-K', _t5Check),
    stage('고1-명제-05', 'compute', _c, '산술 · 기하평균으로 최솟값', 35, 'H1-PROP-05-C', _t5Min),
    stage('고1-명제-05', 'compute2', _c, '코시-슈바르츠 · 등호 조건', 45, 'H1-PROP-05-D', _t5Use),
  ],
);

// ───────────────────────── 2순환 응용 ─────────────────────────

final ElemTree _h1PropApplied = appliedTree(
  id: '고1-명제-응용',
  title: '명제 응용',
  codes: const ['10공수2-03-04', '10공수2-03-05', '10공수2-03-06', '10공수2-03-07', '10공수2-03-08'],
  summary: '진리집합(1단원 집합) · 반례 · 대우 · 충분 · 필요조건 · 산술 · 기하평균을 거꾸로 쓰거나 두 단계로 이어 써요. '
      '1학기의 인수분해 · 절댓값 부등식 · 판별식이 조건을 진리집합으로 바꾸는 도구로 다시 나와요.',
  remember: 'p → q 참 ⇔ P ⊂ Q · 반례 ∈ P − Q · 명제와 대우는 참 · 거짓이 같다 · p ⇒ q이면 p는 충분, q는 필요 · {a + b/2} ≥ √{ab}(a = b일 때 등호)',
  core: '조건은 진리집합으로 바꾸고, 「≠ · 또는」이 보이면 대우를, 「곱 · 합이 일정」하면 산술 · 기하평균을 떠올려요',
  typePrefix: 'H1-PROPX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  blank: (r, i) {
    switch (i % 3) {
      case 0:
        final m = rnd(r, 2, 9);
        return numQ('x > 0일 때, x + {□/x}의 최솟값이 ${2 * m}이다. □ 안에 알맞은 자연수는?', m * m,
            'x + {□/x} ≥ 2√□이고 등호가 성립하니 2√□ = ${2 * m}, √□ = $m, □ = ${yo(m * m)}.');
      case 1:
        final ab = pickDistinct(r, 2, 1, 9);
        return numQ('명제 ${br('x = □이면 ${quadOfRoots(ab[0], ab[1])} = 0이다.')}가 참이 되도록 하는 □ 안의 수 중 큰 값은?', ab[1],
            '□가 방정식 ${quadOfRoots(ab[0], ab[1])} = 0의 근이면 참이에요. (${xMinus(ab[0])})(${xMinus(ab[1])}) = 0이니 근은 ${ab[0]}, ${eunNeun(ab[1])}, 큰 값은 ${yo(ab[1])}.');
      default:
        final b = rnd(r, 1, 15);
        return numQ('두 조건 p: x ≤ □, q: x ≤ $b에 대하여 p가 q이기 위한 충분조건이 되도록 하는 정수 □의 최댓값은?', b,
            'p ⇒ q, 곧 {x | x ≤ □} ⊂ {x | x ≤ $b}여야 하니 ${yo('□ ≤ $b')}. 최댓값은 ${yo(b)}.');
    }
  },
  reverse: (r, i) {
    switch (i % 3) {
      case 0:
        final g = _amgm(r);
        final ab = ax(g.a, 'b');
        return numQ('x > 0일 때, ${ax(g.a)} + {b/x}의 최솟값이 ${g.min}이다. 양수 b의 값은?', g.b,
            '${ax(g.a)} + {b/x} ≥ 2√{$ab}이니 2√{$ab} = ${g.min}, $ab = ${g.min * g.min ~/ 4}이니 b = ${yo(g.b)}.');
      case 1:
        final s = rnd(r, 2, 12);
        return numQ('x > 0, y > 0이고 x + y = □일 때, xy의 최댓값이 ${s * s}이다. □ 안에 알맞은 수는?', 2 * s,
            'xy ≤ ({x + y/2})²이고 등호가 성립하니 ({□/2})² = ${s * s}, {□/2} = $s, □ = ${yo(2 * s)}.');
      default:
        final t = rnd(r, 1, 6);
        return numQ('명제 ${br('모든 실수 x에 대하여 x² + 2kx + m ≥ 0이다.')}가 참이 되도록 하는 정수 k의 개수가 ${2 * t + 1}일 때, 자연수 m의 최솟값은?', t * t,
            'x² + 2kx + m = (x + k)² + m − k²이니 참 ⇔ k² ≤ m이에요. 정수 k가 −$t부터 $t까지 ${2 * t + 1}개이려면 $t² ≤ m < ${t + 1}²이니 최솟값은 ${yo(t * t)}.');
    }
  },
  mix: (r, i) {
    switch (i % 3) {
      case 0:
        final n = rnd(r, 12, 30), a = pick<int>(r, const [12, 18, 20, 24, 30]), b = rnd(r, 2, 4);
        final pSet = {for (var x = 1; x <= n; x++) if (a % x == 0) x};
        final diff = pSet.where((x) => x % b != 0).toSet();
        return numQ('전체집합 U = {1, 2, 3, …, $n}에 대하여 두 조건 p: x는 $a의 약수, q: x는 $b의 배수일 때, 명제 p → q의 반례의 개수는?', diff.length,
            '반례의 집합은 P − Q = P ∩ Qᶜ이에요(1단원 차집합). P = ${setText(pSet)}에서 $b의 배수가 아닌 것은 ${setText(diff)}의 ${diff.length}개예요.');
      case 1:
        final n = rnd(r, 12, 30), a = rnd(r, 2, 5), k = rnd(r, 3, n - 4);
        final ans = [for (var x = 1; x <= n; x++) if (x % a != 0 && x <= k) x].length;
        return numQ('전체집합 U = {1, 2, 3, …, $n}에 대하여 두 조건 p: x는 $a의 배수, q: x > $k일 때, 조건 ${br('~p 그리고 ~q')}의 진리집합의 원소의 개수는?', ans,
            '~p 그리고 ~q의 진리집합은 Pᶜ ∩ Qᶜ = (P ∪ Q)ᶜ이에요(드모르간). $k 이하인 수 $k개 중 $a의 배수 ${k ~/ a}개를 빼면 ${yo(ans)}.');
      default:
        final k = rnd(r, 2, 9);
        return numQ('명제 ${br('x > 0이면 x + ${frac(k * k, 'x')} ≥ m이다.')}가 참이 되도록 하는 실수 m의 최댓값은?', 2 * k,
            '명제가 참이려면 m이 x + ${frac(k * k, 'x')}의 최솟값 이하여야 해요. 산술 · 기하평균에서 최솟값은 2√{${k * k}} = ${2 * k}(x = $k일 때)이니 m의 최댓값은 ${yo(2 * k)}.');
    }
  },
  twoStep: (r, i) {
    switch (i % 3) {
      case 0:
        final r1 = rnd(r, -2, 5), r2 = r1 + rnd(r, 1, 6);
        final e = rnd(r, (r2 - r1 + 1) ~/ 2, (r2 - r1 + 1) ~/ 2 + 3);
        final ans = 2 * e - (r2 - r1) + 1;
        return numQ('두 조건 p: ${quadOfRoots(r1, r2)} ≤ 0, q: |x − k| ≤ $e에 대하여 q가 p이기 위한 필요조건이 되도록 하는 정수 k의 개수는?', ans,
            '1단계: p ⇔ ${betweenText(r1, r2)}(인수분해), q ⇔ k − $e ≤ x ≤ k + ${yo(e)}. 2단계: 「q가 p의 필요조건」은 p ⇒ q, 곧 P ⊂ Q라서 '
                '${numText(r2 - e)} ≤ k ≤ ${yo(numText(r1 + e))}. 정수 k는 ${yo(ans)}.');
      case 1:
        final a = rnd(r, 1, 12), b = rnd(r, 1, 12);
        return numQ('실수 x, y에 대하여 명제 ${br('x + y ≤ k이면 x ≤ $a 또는 y ≤ $b이다.')}가 참이 되도록 하는 실수 k의 최댓값은?', a + b,
            '1단계: 대우 「x > $a 그리고 y > $b이면 x + y > k이다」로 바꿔요. 2단계: 이때 x + y > ${eunNeun(a + b)} 늘 성립하니 k ≤ ${a + b}이면 참이에요. 최댓값은 ${yo(a + b)}.');
      default:
        final c = rnd(r, 1, 9), m = rnd(r, 1, 6);
        return numQ('x > $c일 때, x + ${frac(m * m, xMinus(c))}의 값이 최소가 되도록 하는 x의 값은?', c + m,
            '1단계: x = (${xMinus(c)}) + ${ro(c)} 바꿔 (${xMinus(c)}) + ${frac(m * m, xMinus(c))} ≥ ${eul(2 * m)} 써요. 2단계: 등호는 (${xMinus(c)})² = ${m * m}, ${xMinus(c)} = $m일 때라서 x = ${yo(c + m)}.');
    }
  },
  speed: (r, i) {
    switch (i % 3) {
      case 0:
        final k = rnd(r, 2, 15);
        return numQ('x > 0, y > 0, xy = ${k * k}일 때, x + y의 최솟값은?', 2 * k, '2√{${k * k}} = ${2 * k}');
      case 1:
        final n = rnd(r, 20, 60), a = rnd(r, 2, 5), b = a * 2;
        return numQ('U = {1, 2, 3, …, $n}에서 명제 ${br('x가 $a의 배수이면 x는 $b의 배수이다.')}의 반례의 개수는?', n ~/ a - n ~/ b,
            '${n ~/ a} − ${n ~/ b} = ${n ~/ a - n ~/ b}');
      default:
        final m = rnd(r, 2, 15);
        return numQ('x > 0일 때, x + ${frac(m * m, 'x')}의 최솟값은?', 2 * m, '2√{${m * m}} = ${2 * m}');
    }
  },
);

/// 고1 2학기 2단원 「명제」.
final ElemUnit unitH1Prop = ElemUnit(
  id: 'h1-prop',
  grade: 10,
  term: 2,
  title: '명제',
  achievementCodes: const ['10공수2-03-04', '10공수2-03-05', '10공수2-03-06', '10공수2-03-07', '10공수2-03-08'],
  trees: [_h1Prop1, _h1Prop2, _h1Prop3, _h1Prop4, _h1Prop5],
  applied: _h1PropApplied,
);
