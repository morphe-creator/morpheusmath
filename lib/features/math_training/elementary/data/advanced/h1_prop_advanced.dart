/// 고1 「명제」 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 약수 조건의 ㄱ·ㄴ·ㄷ, 충분 · 필요조건이 되는 범위(대우로 바꾸기), 「풀이 1 vs 풀이 2」 증명 비교.
/// - Lv 3 심화: 명제 · 조건의 성질 ㄱ·ㄴ·ㄷ, 산술 · 기하평균 등호 함정과 모양 맞추기, 「모든 · 어떤」 명제와 판별식(1학기 연계).
/// - Lv 4 최상위: 세 조건의 진리집합 ㄱ·ㄴ·ㄷ, 조건부 최솟값(산술 · 기하평균 vs 코시-슈바르츠), 대우로 범위 구하기(실수 vs 자연수).
///
/// 풀이 비교 문항은 두 풀이를 나란히 보여 주고, 언제 어느 풀이가 좋은지 「발상 트리거」 한 줄로 정리한다.
library;

import 'dart:math';

import 'h1_prop_hard_addon.dart';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_prop_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart' show eunNeun;
import 'package:morpheusmath/features/math_training/elementary/data/high1_prop_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_set_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

ElemAdvancedItem _item(ElemProblem p, [List<String> facts = const []]) => ElemAdvancedItem(p, facts: facts);

/// 목표 참 · 거짓 조합.
List<bool> _target(Random r) => pick(r, kHapTargets);

// ───────────────────────── Lv 2 ─────────────────────────

/// U = {1, …, 12}, p: x는 a의 약수, q: x는 b의 약수의 ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv2Hap(Random r) {
  const nums = [4, 6, 8, 10, 12];
  final ab = (nums.toList()..shuffle(r)).take(2).toList();
  final a = ab[0], b = ab[1];
  final pSet = {for (var x = 1; x <= 12; x++) if (a % x == 0) x};
  final qSet = {for (var x = 1; x <= 12; x++) if (b % x == 0) x};
  final pq = qSet.containsAll(pSet), qp = pSet.containsAll(qSet);
  final both = pSet.intersection(qSet), qMinusP = qSet.difference(pSet);
  final want = _target(r);
  final kinds = ([0, 1, 2, 3, 4]..shuffle(r)).take(3).toList();
  HapStmt make(int kind, bool truth) {
    switch (kind) {
      case 0:
        return (text: '명제 p → q는 참이다.', truth: pq, why: 'P = ${setText(pSet)}, Q = ${setText(qSet)}이니 ${pq ? 'P ⊂ Q라서 참이에요' : 'P ⊄ Q라서 거짓이에요'}.');
      case 1:
        return (text: '명제 ~q → ~p는 참이다.', truth: pq, why: '~q → ~p는 p → q의 대우라서 참 · 거짓이 같아요. ${pq ? 'P ⊂ Q이니 참' : 'P ⊄ Q이니 거짓'}이에요.');
      case 2:
        final shown = truth ? qMinusP.length : qMinusP.length + pick<int>(r, const [1, 2]);
        return (
          text: '명제 q → p의 반례의 개수는 $shown이다.',
          truth: shown == qMinusP.length,
          why: '반례는 Q − P = ${setText(qMinusP)}의 원소라서 ${yo(qMinusP.length)}.',
        );
      case 3:
        final sorted = both.toList()..sort();
        final shown = truth ? both : {...both, 12}.difference(sorted.length > 1 ? {sorted.last} : <int>{});
        return (
          text: '조건 「p 그리고 q」의 진리집합은 ${setText(shown)}이다.',
          truth: setText(shown) == setText(both),
          why: '「그리고」의 진리집합은 P ∩ Q = ${yo(setText(both))}. 공약수, 곧 ${gcd(a, b)}의 약수예요.',
        );
      default:
        return (text: 'p는 q이기 위한 필요조건이다.', truth: qp, why: '「p가 q의 필요조건」은 q ⇒ p, 곧 Q ⊂ P예요. ${qp ? '성립해요' : 'Q ⊄ P라서 성립하지 않아요'}.');
    }
  }

  final stmts = [for (var k = 0; k < 3; k++) make(kinds[k], want[k])];
  if (!stmts.any((s) => s.truth)) return _lv2Hap(r);
  return _item(hapQ('전체집합 U = {1, 2, 3, …, 12}에 대하여 두 조건 p: x는 $a의 약수, q: x는 $b의 약수일 때,', stmts));
}

/// q가 p이기 위한 충분조건(또는 ~p가 ~q이기 위한 충분조건)이 되는 정수 k의 개수.
ElemAdvancedItem _lv2Range(Random r) {
  final e = rnd(r, 1, 3);
  final r1 = rnd(r, -3, 4), r2 = r1 + 2 * e + rnd(r, 0, 6);
  final ans = r2 - r1 - 2 * e + 1;
  final useContra = r.nextBool();
  final ask = useContra ? '~p가 ~q이기 위한 충분조건' : 'q가 p이기 위한 충분조건';
  return _item(numQ(
    '두 조건 p: ${quadOfRoots(r1, r2)} ≤ 0, q: |x − k| ≤ $e에 대하여 $ask이 되도록 하는 정수 k의 개수는?',
    ans,
    '${useContra ? '~p ⇒ ~q는 대우로 바꾸면 q ⇒ p예요. ' : ''}q ⇒ p, 곧 Q ⊂ P여야 해요.\n'
        'p: (${xMinus(r1)})(${xMinus(r2)}) ≤ 0 ⇔ ${betweenText(r1, r2)}(1학기 이차부등식), q: k − $e ≤ x ≤ k + ${yo(e)}.\n'
        'Q ⊂ P이려면 ${numText(r1)} ≤ k − $e이고 k + $e ≤ ${numText(r2)}, 곧 ${numText(r1 + e)} ≤ k ≤ ${numText(r2 - e)}이니 정수 k는 ${yo(ans)}.\n'
        '발상 트리거: 「~가 ~의 충분조건」은 먼저 화살표로, 부정(~)이 붙어 있으면 대우로 바꿔 화살표를 뒤집어요.',
  ));
}

/// 증명 풀이 비교(보기 순서 고정).
ElemAdvancedItem _lv2Compare(Random r) {
  final m = pick<int>(r, const [2, 3, 5, 7]);
  final who = pick(r, const ['자연수', '정수']);
  final variant = rnd(r, 0, 3);
  final hard = variant == 0 || variant == 3; // 「n²이 m의 배수이면 n은 m의 배수」
  final stmt = hard ? 'n²이 $m의 배수이면 n은 $m의 배수이다.' : 'n이 $m의 배수이면 n²은 $m의 배수이다.';
  final flawedDirect = '풀이 1: n² = ${m}k로 놓으면 n = √{${m}k}이므로 n은 $m의 배수이다.';
  final contra = '풀이 2: n이 $m의 배수가 아니면 n = ${m}k + r (r은 $m보다 작은 자연수)로 놓을 수 있고 n² = $m(${m}k² + 2kr) + r²에서 '
      'r²은 $m의 배수가 아니므로 n²은 $m의 배수가 아니다.';
  final direct = '풀이 1: n = ${m}k로 놓으면 n² = $m × ${m}k²이므로 n²은 $m의 배수이다.';
  final converse = '풀이 2: n²이 $m의 배수이면 n은 $m의 배수임이 알려져 있으므로 주어진 명제도 성립한다.';
  final contra2 = '풀이 2: n²이 $m의 배수가 아니라고 하자. n이 $m의 배수라면 n²도 $m의 배수가 되어 모순이므로 n은 $m의 배수가 아니다. 대우가 참이므로 성립한다.';
  final converseHard = '풀이 2: n이 $m의 배수이면 n²도 $m의 배수이므로 주어진 명제도 성립한다.';
  final (s1, s2) = switch (variant) {
    0 => (flawedDirect, contra),
    1 => (direct, converse),
    2 => (direct, contra2),
    _ => (flawedDirect, converseHard),
  };
  const choices = [
    '풀이 1만 옳다.',
    '풀이 2만 옳다.',
    '두 풀이 모두 옳다.',
    '두 풀이 모두 옳지 않다.',
    '풀이 1은 역을, 풀이 2는 이를 증명하였다.',
  ];
  final answer = switch (variant) { 0 => choices[1], 1 => choices[0], 2 => choices[2], _ => choices[3] };
  final why = switch (variant) {
    0 => '풀이 1은 √{${m}k}가 $m의 배수라는 근거가 없어요(예: k = $m이면 √{${m * m}} = $m이지만 k = ${m * 2}이면 √{${m * m * 2}}은 자연수도 아니에요). '
        '풀이 2는 대우 「n이 $m의 배수가 아니면 n²도 아니다」를 계산으로 보였으니 옳아요.\n'
        '발상 트리거: 결론 쪽(n)이 단순하고 가정 쪽(n²)이 복잡하면, 단순한 쪽을 가정으로 쓰는 대우가 길을 열어 줘요.',
    1 => '풀이 1은 가정을 그대로 써서 결론을 끌어낸 바른 직접 증명이에요. 풀이 2는 역 「n²이 $m의 배수이면 n은 $m의 배수」를 근거로 썼는데, 역은 원래 명제를 대신할 수 없어요.\n'
        '발상 트리거: 가정이 「n = ${m}k」처럼 바로 식으로 쓰이면 직접 증명이 가장 짧아요.',
    2 => '풀이 1은 바른 직접 증명이에요. 풀이 2는 대우 「n²이 $m의 배수가 아니면 n도 아니다」를 귀류법으로 보였으니 이것도 옳아요.\n'
        '발상 트리거: 직접 증명이 한 줄이면 직접, 가정에 「아니다 · ≠」가 붙어 다루기 어려우면 대우나 귀류법을 써요.',
    _ => '풀이 1은 √{${m}k}가 $m의 배수라는 근거가 없어요. 풀이 2는 역 「n이 $m의 배수이면 n²도 $m의 배수」를 보였을 뿐이라 원래 명제의 증명이 아니에요.\n'
        '발상 트리거: 「n²이 ~이면 n이 ~」 꼴은 대우 「n이 ~가 아니면 n²도 ~가 아니다」로 바꿔 n = ${m}k + r을 계산해요.',
  };
  return _item(h1Fixed('$who n에 대하여 명제 「$stmt」를 두 학생이 다음과 같이 증명하였다.\n$s1\n$s2\n두 풀이에 대한 설명으로 옳은 것은?', answer, choices, why));
}

ElemAdvancedItem h1PropLv2(Random r, int i) => switch (i % 3) {
      0 => _lv2Hap(r),
      1 => _lv2Range(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

/// 세 조건 p, q, r와 진리집합 P, Q, R에 대한 문장(일반 성질).
const List<HapStmt> _lawTrue = [
  (text: '명제 p → q가 참이면 명제 ~q → ~p도 참이다.', truth: true, why: '대우예요. P ⊂ Q ⇔ Qᶜ ⊂ Pᶜ이에요.'),
  (text: 'p가 q이기 위한 충분조건이고 q가 r이기 위한 충분조건이면 p는 r이기 위한 충분조건이다.', truth: true, why: 'P ⊂ Q ⊂ R이니 P ⊂ R이에요(삼단논법).'),
  (text: 'P ∩ Q = P이면 q는 p이기 위한 필요조건이다.', truth: true, why: 'P ∩ Q = P ⇔ P ⊂ Q ⇔ p ⇒ q라서 q는 필요조건이에요.'),
  (text: 'P − Q = ∅이면 명제 p → q는 참이다.', truth: true, why: 'P − Q = ∅ ⇔ P ⊂ Q라서 반례가 없어요.'),
  (text: 'Pᶜ ∪ Q = U이면 명제 p → q는 참이다.', truth: true, why: 'Pᶜ ∪ Q = U ⇔ P ∩ Qᶜ = ∅(드모르간) ⇔ P ⊂ Q예요.'),
  (text: '명제 p → q의 역이 참이면 명제 p → q의 이도 참이다.', truth: true, why: '이 ~p → ~q는 역 q → p의 대우라서 참 · 거짓이 같아요.'),
  (text: '조건 「p 또는 q」의 부정은 「~p 그리고 ~q」이다.', truth: true, why: '(P ∪ Q)ᶜ = Pᶜ ∩ Qᶜ과 같은 드모르간의 법칙이에요.'),
  (text: '명제 p → q가 거짓이면 P ∩ Qᶜ ≠ ∅이다.', truth: true, why: '거짓이면 반례가 있고, 반례는 P ∩ Qᶜ의 원소예요.'),
];

const List<HapStmt> _lawFalse = [
  (text: '명제 p → q가 참이면 명제 q → p도 참이다.', truth: false, why: '역은 따로 판단해야 해요. 반례: P = {1}, Q = {1, 2}.'),
  (text: 'P ∪ Q = P이면 p는 q이기 위한 충분조건이다.', truth: false, why: 'P ∪ Q = P는 Q ⊂ P, 곧 q ⇒ p예요. 반례: P = {1, 2}, Q = {1}.'),
  (text: 'Qᶜ ⊂ Pᶜ이면 q는 p이기 위한 충분조건이다.', truth: false, why: 'Qᶜ ⊂ Pᶜ ⇔ P ⊂ Q라서 q는 필요조건이에요. 반례: P = {1}, Q = {1, 2}.'),
  (text: 'p가 q이기 위한 필요조건이고 r이 q이기 위한 필요조건이면 p는 r이기 위한 필요조건이다.', truth: false,
      why: 'Q ⊂ P, Q ⊂ R만으로는 P와 R의 관계를 알 수 없어요. 반례: Q = ∅, P = {1}, R = {2}.'),
  (text: '조건 「p 그리고 q」의 부정은 「~p 그리고 ~q」이다.', truth: false, why: '(P ∩ Q)ᶜ = Pᶜ ∪ Qᶜ이라서 부정은 「~p 또는 ~q」예요.'),
  (text: '명제 p → q가 거짓이면 명제 q → p는 참이다.', truth: false, why: '둘 다 거짓일 수 있어요. 반례: P = {1}, Q = {2}.'),
  (text: 'P ⊂ Q이면 명제 ~p → ~q는 참이다.', truth: false, why: '~p → ~q는 「이」라서 Q ⊂ P일 때 참이에요. 반례: P = {1}, Q = {1, 2}이면 2는 ~p를 만족시키지만 ~q는 아니에요.'),
];

ElemAdvancedItem _lv3Laws(Random r) {
  final want = _target(r);
  final ts = (_lawTrue.toList()..shuffle(r)).iterator;
  final fs = (_lawFalse.toList()..shuffle(r)).iterator;
  final stmts = [
    for (final w in want) w ? (ts..moveNext()).current : (fs..moveNext()).current,
  ];
  return _item(hapQ('전체집합 U에서 세 조건 p, q, r의 진리집합을 각각 P, Q, R이라 할 때,', stmts));
}

ElemAdvancedItem _lv3Amgm(Random r) {
  switch (rnd(r, 0, 2)) {
    case 0:
      final ab = pick(r, const [(1, 4), (1, 9), (4, 9), (1, 16), (4, 25), (9, 16), (1, 25), (9, 25)]);
      final a = ab.$1, b = ab.$2, sa = isqrt(a)!, sb = isqrt(b)!;
      final ans = (sa + sb) * (sa + sb);
      return _item(numQ(
        'x > 0일 때, (x + ${frac(a, 'x')})(x + ${frac(b, 'x')})의 최솟값은?',
        ans,
        '풀이 1(따로따로 · 틀린 풀이): x + ${frac(a, 'x')} ≥ ${2 * sa}, x + ${frac(b, 'x')} ≥ ${eul(2 * sb)} 곱해 ${ira(4 * sa * sb)} 하면 틀려요. 등호 조건이 x = $sa, x = ${eunNeun(sb)} 달라 동시에 성립하지 않아요.\n'
            '풀이 2(전개 후 한 번에): x² + ${frac(a * b, 'x²')} + ${a + b} ≥ 2√{${a * b}} + ${a + b} = ${yo(ans)}. 등호는 x² = ${sa * sb}일 때 성립해요.\n'
            '발상 트리거: 산술 · 기하평균을 두 번 쓰고 싶으면 먼저 전개해서 한 번만 쓰는 꼴로 바꿔요.',
      ));
    case 1:
      final c = rnd(r, 1, 9), m = rnd(r, 2, 6), a = rnd(r, 1, 3);
      // a(x − c) + m²a/(x − c)는 곱이 m²a²로 일정 → 최솟값 2ma, 전체 2ma + ac
      final k = m * m * a;
      return _item(numQ(
        'x > $c일 때, ${a == 1 ? 'x' : '${a}x'} + ${frac(k, xMinus(c))}의 최솟값은?',
        2 * m * a + a * c,
        '풀이 1(그대로): ${a == 1 ? 'x' : '${a}x'}와 ${frac(k, xMinus(c))}의 곱이 일정하지 않아 바로 쓸 수 없어요.\n'
            '풀이 2(모양 맞추기): ${a == 1 ? 'x' : '${a}x'} = ${a == 1 ? '' : '$a'}(${xMinus(c)}) + ${ro(a * c)} 바꾸면 ${a == 1 ? '' : '$a'}(${xMinus(c)}) + ${frac(k, xMinus(c))} ≥ 2√{${k * a}} = ${yo(2 * m * a)}. '
            '그래서 최솟값은 ${2 * m * a} + ${a * c} = ${yo(2 * m * a + a * c)}. 등호는 ${xMinus(c)} = $m일 때, 곧 x = ${c + m}일 때예요.\n'
            '발상 트리거: 분모에 x − c가 있으면 앞의 식도 x − c 덩어리로 바꿔 곱을 일정하게 만들어요.',
      ));
    default:
      final k = rnd(r, 2, 8), j = rnd(r, 1, 4);
      if (j == k) return _lv3Amgm(r);
      final ans = (j + k) * (j + k);
      return _item(numQ(
        '양수 a, b에 대하여 (a + b)(${frac(j * j, 'a')} + ${frac(k * k, 'b')})의 최솟값은?',
        ans,
        '전개하면 ${j * j} + ${k * k} + ${frac(ax(j * j, 'b'), 'a')} + ${frac('${k * k}a', 'b')}예요. 뒤의 두 항은 곱이 ${ro(j * j * k * k)} 일정하니 합은 2√{${j * j * k * k}} = ${2 * j * k} 이상이에요.\n'
            '그래서 ${j * j + k * k} + ${2 * j * k} = ${yo(ans)}. 등호는 ${ax(j, 'b')} = ${k}a일 때예요.\n'
            '발상 트리거: (합) × (역수의 합) 꼴은 전개하면 「곱이 일정한 두 항」이 생겨요. 코시-슈바르츠로 ($j + $k)²을 바로 얻을 수도 있어요.',
      ));
  }
}

/// s·k + t 글(예: 5k − 6, −k, 4).
String _linK(int s, int t) {
  if (s == 0) return numText(t);
  final head = s == 1 ? 'k' : (s == -1 ? '−k' : '${numText(s)}k');
  if (t == 0) return head;
  return t > 0 ? '$head + $t' : '$head − ${-t}';
}

/// 이차식 x² − 2kx + (s·k + t)의 글.
String _polyK(int s, int t) {
  final b = StringBuffer('x² − 2kx');
  if (s != 0) b.write(s > 0 ? ' + ${s == 1 ? '' : s}k' : ' − ${s == -1 ? '' : -s}k');
  if (t != 0) b.write(t > 0 ? ' + $t' : ' − ${-t}');
  return b.toString();
}

ElemAdvancedItem _lv3Quant(Random r) {
  // 판별식 D/4 = k² − (s·k + t) = (k − r1)(k − r2)
  final r1 = rnd(r, -3, 4), r2 = r1 + rnd(r, 1, 6);
  final s = r1 + r2, t = -r1 * r2;
  final e = _polyK(s, t);
  final ans = r2 - r1 + 1;
  String wrap(int v) => v == 0 ? 'k' : '(${xMinus(v, 'k')})';
  final why = '판별식으로 {D/4} = k² − (${_linK(s, t)}) = ${yo('${wrap(r1)}${wrap(r2)}')}(1학기 이차부등식). ';
  if (r.nextBool()) {
    return _item(numQ(
      '명제 「모든 실수 x에 대하여 $e ≥ 0이다.」가 참이 되도록 하는 정수 k의 개수는?',
      ans,
      '그래프가 x축 아래로 내려가지 않아야 하니 D ≤ 0이에요. $why'
          '곧 ${numText(r1)} ≤ k ≤ ${numText(r2)}이니 정수 k는 ${yo(ans)}.',
    ));
  }
  return _item(numQ(
    '명제 「어떤 실수 x에 대하여 $e < 0이다.」가 거짓이 되도록 하는 정수 k의 개수는?',
    ans,
    '풀이 1(그대로): 「어떤 x에서 음수」가 되는 k를 구한 뒤 나머지를 세면 두 번 일해요.\n'
        '풀이 2(부정): 거짓 ⇔ 부정 「모든 실수 x에 대하여 $e ≥ 0」이 참 ⇔ D ≤ 0이에요. $why'
        '곧 ${numText(r1)} ≤ k ≤ ${numText(r2)}이니 정수 k는 ${yo(ans)}.\n'
        '발상 트리거: 「어떤 ~이 거짓」은 「모든 ~의 부정이 참」으로 바꾸면 판별식 한 번으로 끝나요.',
  ));
}

ElemAdvancedItem h1PropLv3(Random r, int i) => switch (i % 7) {
      0 => _lv3Laws(r),
      1 => _lv3Amgm(r),
      2 => _lv3Quant(r),
      3 => h1PropHardGenLv3(r, 0),
      4 => h1PropHardGenLv3(r, 1),
      5 => h1PropHardGenLv3(r, 2),
      _ => h1PropHardGenLv3(r, 3),
    };

// ───────────────────────── Lv 4 ─────────────────────────

/// 세 조건의 관계 문장: (글, 참인지, 이유).
HapStmt _relStmt(Random r, Map<String, PCond> c, String x, String y) {
  final xy = implies(c[x]!, c[y]!), yx = implies(c[y]!, c[x]!);
  String ex(String a, String b) {
    final ce = counterOf(c[a]!, c[b]!);
    return ce == null ? '$a ⇒ $b' : '$a ⇒ $b 아님(반례 ${xIs(ce)})';
  }

  String eun(String n) => n == 'r' ? 'r은' : '$n는';
  switch (rnd(r, 0, 3)) {
    case 0:
      return (text: '${eun(x)} $y이기 위한 충분조건이다.', truth: xy, why: '충분조건 ⇔ $x ⇒ $y. ${ex(x, y)}.');
    case 1:
      return (text: '${eun(x)} $y이기 위한 필요조건이다.', truth: yx, why: '필요조건 ⇔ $y ⇒ $x. ${ex(y, x)}.');
    case 2:
      return (text: '명제 ~$y → ~$x${x == 'r' ? '은' : '는'} 참이다.', truth: xy, why: '$x → $y의 대우라서 $x ⇒ ${lwa(y)} 같아요. ${ex(x, y)}.');
    default:
      return (text: '명제 $x → $y의 역은 참이다.', truth: yx, why: '역은 $y → ${lyo(x)}. ${ex(y, x)}.');
  }
}

ElemAdvancedItem _lv4Hap(Random r) {
  final cc = rnd(r, -2, 4), d = rnd(r, 1, 3);
  final r1 = rnd(r, cc - d - 2, cc - d + 1), r2 = rnd(r, cc + d - 1, cc + d + 2);
  if (r1 >= r2) return _lv4Hap(r);
  final m = rnd(r, 2, 6);
  final cond = <String, PCond>{
    'p': condAbs(cc, d),
    'q': condQuadLe(r1, r2),
    'r': r.nextBool() ? condSqLe(m) : condGe(rnd(r, r1 - 2, cc)),
  };
  final pairs = [('p', 'q'), ('q', 'p'), ('p', 'r'), ('r', 'p'), ('q', 'r'), ('r', 'q')]..shuffle(r);
  final stmts = [for (final (x, y) in pairs.take(3)) _relStmt(r, cond, x, y)];
  if (!stmts.any((s) => s.truth)) return _lv4Hap(r);
  final lead = '실수 x에 대한 세 조건 p: ${cond['p']!.text}, q: ${cond['q']!.text}, r: ${cond['r']!.text}에 대하여';
  final p = hapQ(lead, stmts);
  final sets = '먼저 진리집합을 구해요. P: ${cond['p']!.solved}, Q: ${cond['q']!.solved}, R: ${cond['r']!.solved}\n';
  return _item(ElemProblem(prompt: p.prompt, answer: p.answer, explanation: '$sets${p.explanation}', choices: p.choices));
}

ElemAdvancedItem _lv4Opt(Random r) {
  if (r.nextBool()) {
    final ab = pick(r, const [(1, 4), (1, 9), (4, 9), (1, 16), (9, 16), (4, 25), (2, 8), (3, 12)]);
    final a = ab.$1, b = ab.$2;
    // (√a + √b)²: (2, 8) → 18, (3, 12) → 27
    final ans = a + b + 2 * isqrt(a * b)!;
    return _item(numQ(
      '양수 x, y에 대하여 ${frac(a, 'x')} + ${frac(b, 'y')} = 1일 때, x + y의 최솟값은?',
      ans,
      '함정: 주어진 식에 산술 · 기하평균을 써서 xy의 범위를 구한 뒤 x + y ≥ 2√{xy}를 또 쓰면 두 등호 조건이 어긋나 틀린 값이 나와요.\n'
          '풀이 1(1 곱하기): x + y = (x + y)(${frac(a, 'x')} + ${frac(b, 'y')}) = ${a + b} + ${frac(ax(a, 'y'), 'x')} + ${frac(ax(b), 'y')} ≥ ${a + b} + 2√{${a * b}} = ${yo(ans)}.\n'
          '풀이 2(코시-슈바르츠): (x + y)(${frac(a, 'x')} + ${frac(b, 'y')}) ≥ (√$a + √$b)² = ${yo(ans)}.\n'
          '발상 트리거: 「역수 꼴의 합 = 1」이 주어지면 구하는 식에 1을 곱해 전개하거나 코시-슈바르츠로 한 번에 묶어요.',
    ));
  }
  final t = pick(r, const [(3, 4, 5), (4, 3, 5), (6, 8, 10), (5, 12, 13), (8, 6, 10), (12, 5, 13)]);
  final rr = rnd(r, 1, 4);
  final mx = rr * t.$3;
  return _item(numQ(
    '실수 x, y에 대하여 x² + y² = ${rr * rr}일 때, ${t.$1}x + ${t.$2}y의 최댓값을 M, 최솟값을 m이라 하자. M − m의 값은?',
    2 * mx,
    '풀이 1(코시-슈바르츠): (${t.$1}² + ${t.$2}²)(x² + y²) ≥ (${t.$1}x + ${t.$2}y)²에서 (${t.$1}x + ${t.$2}y)² ≤ ${t.$3 * t.$3 * rr * rr}, 곧 −$mx ≤ ${t.$1}x + ${t.$2}y ≤ ${yo(mx)}.\n'
        '풀이 2(판별식): ${t.$1}x + ${t.$2}y = s로 놓고 y를 없애 x에 대한 이차방정식이 실근을 가질 조건(D ≥ 0)을 풀어도 같은 범위가 나와요. 계산은 풀이 1이 훨씬 짧아요.\n'
        'M − m = $mx − (−$mx) = ${yo(2 * mx)}.\n'
        '발상 트리거: 「제곱의 합이 일정 · 일차식의 최대 · 최소」면 코시-슈바르츠를 먼저 떠올려요.',
  ));
}

ElemAdvancedItem _lv4Contra(Random r) {
  final a = rnd(r, 1, 12), b = rnd(r, 1, 12);
  switch (rnd(r, 0, 2)) {
    case 0:
      return _item(numQ(
        '자연수 m, n에 대하여 명제 「m + n ≤ k이면 m ≤ $a 또는 n ≤ $b이다.」가 참이 되도록 하는 자연수 k의 최댓값은?',
        a + b + 1,
        '대우 「m > $a 그리고 n > $b이면 m + n > k이다」를 봐요. 자연수라서 m ≥ ${a + 1}, n ≥ ${b + 1}, 곧 m + n의 최솟값은 ${yo(a + b + 2)}. '
            '그래서 k < ${a + b + 2}, 곧 k ≤ ${a + b + 1}이면 참이에요. 최댓값은 ${yo(a + b + 1)}.\n'
            '비교: 실수 x, y였다면 x + y는 ${a + b}보다 큰 값을 얼마든지 가까이 가지니 최댓값이 ${a + b}였어요. 수의 범위가 답을 바꿔요.\n'
            '발상 트리거: 결론이 「또는」인 명제는 대우로 바꿔 「그리고」로 묶고, 변수의 범위(자연수 · 실수)로 경계를 정해요.',
      ));
    case 1:
      final cs = pickDistinct(r, 3, 1, 9);
      return _item(numQ(
        '명제 「(${xMinus(cs[0])})(${xMinus(cs[1])})(${xMinus(cs[2])}) ≠ 0이면 x ≠ k이다.」가 참이 되도록 하는 모든 실수 k의 값의 합은?',
        cs[0] + cs[1] + cs[2],
        '대우 「x = k이면 (${xMinus(cs[0])})(${xMinus(cs[1])})(${xMinus(cs[2])}) = 0이다」가 참이어야 해요. k가 ${cs.join(', ')} 중 하나이면 참이고 다른 수면 거짓이에요. '
            '합은 ${yo(cs[0] + cs[1] + cs[2])}.\n발상 트리거: ≠가 두 번 나오면 대우로 =를 만들어요.',
      ));
    default:
      return _item(numQ(
        '양수 x, y에 대하여 명제 「xy < k이면 x < $a 또는 y < $b이다.」가 참이 되도록 하는 실수 k의 최댓값은?',
        a * b,
        '대우 「x ≥ $a 그리고 y ≥ $b이면 xy ≥ k이다」에서 xy의 최솟값은 $a × $b = ${yo(a * b)}(등호가 있어 실제로 돼요). 그래서 k ≤ ${a * b}, 최댓값은 ${yo(a * b)}.\n'
            '발상 트리거: 대우의 가정에 등호(≥)가 있으면 경곗값이 실제로 나와 최댓값이 그대로 답이 돼요.',
      ));
  }
}

ElemAdvancedItem h1PropLv4(Random r, int i) => switch (i % 3) {
      0 => _lv4Hap(r),
      1 => _lv4Opt(r),
      _ => _lv4Contra(r),
    };

final ElemAdvancedLadder h1PropLadder = ElemAdvancedLadder(
  unitId: 'h1-prop',
  treeId: '고1-명제-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: 'ㄱ·ㄴ·ㄷ 조건 판단 · 대우로 범위 · 증명 비교',
      summary: '약수 조건의 명제를 ㄱ·ㄴ·ㄷ으로 판단하고, 충분조건이 되는 범위를 화살표 · 대우로 구하고, 두 증명을 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 약수 조건', '충분조건이 되는 범위', '풀이 1 vs 풀이 2 증명'],
      seconds: 80,
      gen: h1PropLv2,
      guideSource: h1PropGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '명제의 성질 · 등호 함정 · 모든과 어떤',
      summary: '명제 · 조건의 성질을 반례로 가리고, 산술 · 기하평균의 등호 함정을 피하고, 「모든 · 어떤」 명제를 판별식으로 풀어요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 명제의 성질', '산술 · 기하평균 등호 조건', '모든 · 어떤과 판별식', '세 모든·어떤 중 2개 참', '대우와 나머지 배수 명제', '절댓값·이차부등식 필요충분', '산술·기하·판별식 참 2개'],
      seconds: 100,
      gen: h1PropLv3,
      guideSource: h1PropGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '세 조건 ㄱ·ㄴ·ㄷ · 조건부 최대 최소 · 대우로 경계 찾기',
      summary: '세 조건의 진리집합을 비교하고, 산술 · 기하평균과 코시-슈바르츠를 비교하며 최대 · 최소를 구하고, 대우로 경곗값을 찾아요.',
      typeTitles: const ['세 조건 ㄱ·ㄴ·ㄷ', '조건부 최대 · 최소', '대우로 경곗값'],
      seconds: 120,
      gen: h1PropLv4,
      guideSource: h1PropGuideLv4,
    ),
  ],
);
