/// 고1 「집합」 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 구체적인 집합의 ㄱ·ㄴ·ㄷ 판단, 조건 붙은 부분집합 세기, 「풀이 1 vs 풀이 2」 비교.
/// - Lv 3 심화: 집합의 법칙 ㄱ·ㄴ·ㄷ, n(A ∩ B)의 최댓값 · 최솟값, 세 집합의 원소의 개수.
/// - Lv 4 최상위: 배수 집합 Aₖ의 ㄱ·ㄴ·ㄷ, 「적어도 하나」 부분집합(여사건), 조건으로 영역 추론.
///
/// 풀이 비교 문항은 두 풀이를 나란히 보여 주고, 언제 어느 풀이가 좋은지 「발상 트리거」 한 줄로 정리한다.
/// 문제 그림에는 정답이 되는 색칠 · 원소를 넣지 않는다(정답 그림은 채점 뒤 풀이 그림에만).
library;

import 'dart:math';

import 'h1_set_hard_addon.dart';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_set_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart' show eunNeun, eulReul, yeyo;
import 'package:morpheusmath/features/math_training/elementary/data/high1_set_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_fn_kit.dart' show fga, fgo;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

ElemAdvancedItem _item(ElemProblem p, [List<String> facts = const []]) => ElemAdvancedItem(p, facts: facts);

/// 목표 참 · 거짓 조합.
List<bool> _target(Random r) => pick(r, kHapTargets);

// ───────────────────────── Lv 2 ─────────────────────────

/// U = {1, …, 12}, A = {x | x는 a의 배수}, B = {x | x는 m의 약수}의 ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv2Hap(Random r) {
  const n = 12;
  final u = {for (var k = 1; k <= n; k++) k};
  final am = pick(r, const [2, 3, 4]);
  final bm = pick(r, const [6, 8, 10, 12]);
  final a = multiplesUpTo(am, n).toSet();
  final b = divisorsOf(bm).toSet();
  final it = a.intersection(b), un = a.union(b), diff = a.difference(b), out = u.difference(un);
  final want = _target(r);
  final kinds = ([0, 1, 2, 3, 4]..shuffle(r)).take(3).toList();
  HapStmt make(int kind, bool truth) {
    switch (kind) {
      case 0:
        // x ∈ A ∩ B
        final pool = truth ? it.toList() : [...diff, ...b.difference(a)];
        if (pool.isEmpty) return make(1, truth);
        final x = pick(r, pool);
        return (
          text: '$x ∈ A ∩ B',
          truth: it.contains(x),
          why: 'A ∩ B = ${setText(it)}이므로 ${eunNeun(x)} ${it.contains(x) ? '원소예요' : '원소가 아니에요'}.',
        );
      case 1:
        // A − B = …
        final shown = truth ? diff : (diff.length > 1 ? diff.skip(1).toSet() : diff.union({it.isEmpty ? 1 : it.first}));
        return (text: 'A − B = ${setText(shown)}', truth: setText(shown) == setText(diff), why: 'A − B = ${yeyo(setText(diff))}.');
      case 2:
        final shown = truth ? un.length : un.length + pick(r, const [-1, 1]);
        return (text: 'n(A ∪ B) = $shown', truth: shown == un.length, why: 'A ∪ B = ${setText(un)}, n(A ∪ B) = ${yo(un.length)}.');
      case 3:
        final shown = truth ? out : out.union({pick(r, it.isEmpty ? a.toList() : it.toList())});
        return (text: '(A ∪ B)ᶜ = ${setText(shown)}', truth: setText(shown) == setText(out), why: '(A ∪ B)ᶜ = Aᶜ ∩ Bᶜ = ${yeyo(setText(out))}.');
      default:
        // B ⊂ A ∪ X 꼴 대신 n(A ∩ B) 비교
        final shown = truth ? it.length : it.length + 1;
        return (text: 'n(A ∩ B) = $shown', truth: shown == it.length, why: 'A ∩ B = ${setText(it)}, n(A ∩ B) = ${yo(it.length)}.');
    }
  }

  final stmts = [for (var k = 0; k < 3; k++) make(kinds[k], want[k])];
  // 만든 문장이 모두 거짓이 되는 드문 경우(보기에 없는 조합)는 다시 뽑는다.
  if (!stmts.any((s) => s.truth)) return _lv2Hap(r);
  return _item(hapQ('전체집합 U = {1, 2, 3, …, 12}의 두 부분집합 A = {x | x는 $am의 배수}, B = {x | x는 $bm의 약수}에 대하여', stmts,
      figure: venn2()));
}

ElemAdvancedItem _lv2Subsets(Random r) {
  final n = rnd(r, 5, 8);
  switch (rnd(r, 0, 2)) {
    case 0:
      final pick3 = pickDistinct(r, 3, 1, n)..shuffle(r);
      final inc = pick3.take(2).toList()..sort();
      final exc = pick3[2];
      return _item(numQ(
        '집합 ${rangeText(n)}의 부분집합 중 ${eulReul(inc.join(', '))} 모두 원소로 갖고 ${eunNeun(exc)} 원소로 갖지 않는 것의 개수는?',
        pow2(n - 3),
        '${eunNeun(inc.join(', '))} 넣고 ${eunNeun(exc)} 빼기로 정했으니 이 세 원소는 고를 것이 없어요. 나머지 ${n - 3}개만 고르면 2${sup(n - 3)} = ${yo(pow2(n - 3))}.\n'
            '발상 트리거: 「반드시 포함 · 반드시 제외」 원소는 빼고 남은 원소로 2ⁿ을 계산해요.',
      ));
    case 1:
      final even = n ~/ 2, odd = n - even;
      final ans = pow2(n) - pow2(odd);
      return _item(numQ(
        '집합 ${rangeText(n)}의 부분집합 중 짝수를 적어도 하나 원소로 갖는 것의 개수는?',
        ans,
        '풀이 1(경우 나누기): 짝수 $even개 중 몇 개를 넣는지로 나누어 세면 길어요.\n'
            '풀이 2(여사건): 전체 2${sup(n)} = ${pow2(n)}개에서 짝수가 하나도 없는 것(홀수 $odd개로만 만든 2${sup(odd)} = ${pow2(odd)}개)을 빼면 ${yo(ans)}.\n'
            '발상 트리거: 「적어도 하나」가 보이면 「하나도 없는 경우」를 전체에서 빼요.',
      ));
    default:
      final k = rnd(r, 2, 3);
      final a = pickDistinct(r, k, 1, n);
      final ans = pow2(n - k) - 1;
      return _item(numQ(
        'A = ${setText(a)}, B = ${rangeText(n)}일 때, A ⊂ X ⊂ B이고 X ≠ B인 집합 X의 개수는?',
        ans,
        'A ⊂ X ⊂ B인 X는 A의 원소를 꼭 갖고 나머지 ${n - k}개를 고르니 2${sup(n - k)} = ${pow2(n - k)}개예요. 그중 X = B인 1개를 빼면 ${yo(ans)}.',
      ));
  }
}

/// 풀이 비교(보기 순서 고정).
ElemAdvancedItem _lv2Compare(Random r) {
  final n = rnd(r, 4, 7);
  final pq = pickDistinct(r, 2, 1, n);
  final p = pq[0], q = pq[1];
  final right = pow2(n) - pow2(n - 2); // 3 × 2ⁿ⁻²
  final sound = r.nextInt(3) != 0;
  final s1 = sound
      ? '풀이 1: $p만 갖는 것 2${sup(n - 2)}개, $q만 갖는 것 2${sup(n - 2)}개, 둘 다 갖는 것 2${sup(n - 2)}개이니 3 × ${pow2(n - 2)} = $right개'
      : '풀이 1: ${eulReul(p)} 갖는 것 2${sup(n - 1)}개, ${eulReul(q)} 갖는 것 2${sup(n - 1)}개이니 ${pow2(n - 1)} + ${pow2(n - 1)} = ${pow2(n)}개';
  final s2 = '풀이 2: 전체 2${sup(n)} = ${pow2(n)}개에서 $p, ${eulReul(q)} 모두 갖지 않는 2${sup(n - 2)} = ${pow2(n - 2)}개를 빼면 $right개';
  final choices = [
    '풀이 1만 옳다.',
    '풀이 2만 옳다.',
    '두 풀이 모두 옳고 답은 $right이다.',
    '두 풀이 모두 옳지만 답이 서로 다르다.',
    '두 풀이 모두 옳지 않다.',
  ];
  final answer = sound ? choices[2] : choices[1];
  return _item(h1Fixed(
    '집합 ${rangeText(n)}의 부분집합 중 $p 또는 ${eulReul(q)} 원소로 갖는 것의 개수를 두 학생이 다음과 같이 구하였다.\n$s1\n$s2\n두 풀이에 대한 설명으로 옳은 것은?',
    answer,
    choices,
    sound
        ? '두 풀이 모두 맞고 답은 ${yo(right)}. 풀이 1은 경우를 빠짐없이 나눴고, 풀이 2는 「하나도 없는 경우」를 뺐어요.\n'
            '발상 트리거: 「또는 · 적어도 하나」 조건이 붙을수록 풀이 2(전체 − 하나도 없음)가 짧고 실수가 적어요.'
        : '풀이 1은 $p, ${eulReul(q)} 모두 갖는 ${pow2(n - 2)}개를 두 번 셌어요. 바르게 하면 ${pow2(n - 1)} + ${pow2(n - 1)} − ${pow2(n - 2)} = ${yo(right)}. 풀이 2만 옳아요.\n'
            '발상 트리거: 「${eulReul(p)} 갖는 것 + ${eulReul(q)} 갖는 것」은 겹치는 부분을 한 번 빼야 해요. n(A ∪ B) 공식과 같은 생각이에요.',
  ));
}

ElemAdvancedItem h1SetLv2(Random r, int i) => switch (i % 6) {
      0 => _lv2Hap(r),
      1 => _lv2Subsets(r),
      2 => _lv2Compare(r),
      3 => h1SetHardGenLv2(r, 0),
      4 => h1SetHardGenLv2(r, 1),
      _ => h1SetHardGenLv2(r, 2),
    };

// ───────────────────────── Lv 3 ─────────────────────────

const List<HapStmt> _lawTrue = [
  (text: 'A ⊂ B이면 A ∩ B = A이다.', truth: true, why: 'A의 원소가 모두 B에 있으니 겹치는 부분은 A 전체예요.'),
  (text: 'A ⊂ B이면 A ∪ B = B이다.', truth: true, why: 'A가 B 안에 있으니 합쳐도 B예요.'),
  (text: 'A ∩ B = ∅이면 A − B = A이다.', truth: true, why: '겹치는 원소가 없으니 A에서 뺄 것이 없어요.'),
  (text: 'A − B = ∅이면 A ⊂ B이다.', truth: true, why: 'A에만 있는 원소가 없다는 뜻이니 A의 원소는 모두 B에 있어요.'),
  (text: '(A − B) ∪ (A ∩ B) = A이다.', truth: true, why: 'A를 B에 없는 부분과 B에도 있는 부분으로 나눠 다시 합쳤어요.'),
  (text: 'A ∪ B = A ∩ B이면 A = B이다.', truth: true, why: 'A ⊂ A ∪ B = A ∩ B ⊂ B이고, 같은 방법으로 B ⊂ A예요.'),
  (text: 'Aᶜ ⊂ Bᶜ이면 B ⊂ A이다.', truth: true, why: '여집합을 취하면 포함 관계가 뒤집혀요. B의 원소가 A에 없다면 Aᶜ에 있으니 Bᶜ에도 있어야 해서 모순이에요.'),
  (text: 'A ∪ B = B이면 Aᶜ ∪ B = U이다.', truth: true, why: 'A ∪ B = B이면 A ⊂ B예요. U의 원소는 A에 없으면 Aᶜ, A에 있으면 B에 있어요.'),
];

const List<HapStmt> _lawFalse = [
  (text: 'A − B = ∅이면 A = B이다.', truth: false, why: 'A ⊂ B라는 뜻일 뿐이에요. 반례: A = {1}, B = {1, 2}.'),
  (text: 'Aᶜ ⊂ Bᶜ이면 A ⊂ B이다.', truth: false, why: '포함 관계가 뒤집혀 B ⊂ A예요. 반례: A = {1, 2}, B = {1}.'),
  (text: 'A ∩ B = A이면 B ⊂ A이다.', truth: false, why: 'A ∩ B = A는 A ⊂ B라는 뜻이에요. 반례: A = {1}, B = {1, 2}.'),
  (text: 'A ∪ B = A이면 A ⊂ B이다.', truth: false, why: 'A ∪ B = A는 B ⊂ A라는 뜻이에요. 반례: A = {1, 2}, B = {1}.'),
  (text: 'A ∩ B = ∅이면 A = ∅ 또는 B = ∅이다.', truth: false, why: '반례: A = {1}, B = {2}는 서로소지만 둘 다 공집합이 아니에요.'),
  (text: '(A ∪ B)ᶜ = Aᶜ ∪ Bᶜ이다.', truth: false, why: '드모르간의 법칙은 (A ∪ B)ᶜ = Aᶜ ∩ Bᶜ이에요.'),
  (text: 'A − B = B − A이면 A = ∅이다.', truth: false, why: 'A − B와 B − A는 겹칠 수 없으니 둘 다 ∅, 곧 A = B라는 뜻이에요. 반례: A = B = {1}.'),
];

ElemAdvancedItem _lv3Laws(Random r) {
  final want = _target(r);
  final ts = (_lawTrue.toList()..shuffle(r)).iterator;
  final fs = (_lawFalse.toList()..shuffle(r)).iterator;
  final stmts = [
    for (final w in want) w ? (ts..moveNext()).current : (fs..moveNext()).current,
  ];
  return _item(hapQ('전체집합 U의 두 부분집합 A, B에 대하여', stmts));
}

ElemAdvancedItem _lv3MaxMin(Random r) {
  final u = rnd(r, 20, 40);
  final a = rnd(r, 8, u - 4), b = rnd(r, 8, u - 4);
  final mx = min(a, b), mn = max(0, a + b - u);
  final askSum = r.nextBool();
  final ans = askSum ? mx + mn : mx - mn;
  return _item(numQ(
    'n(U) = $u인 전체집합 U의 두 부분집합 A, B에 대하여 n(A) = $a, n(B) = $b일 때, n(A ∩ B)의 최댓값을 M, 최솟값을 m이라 하자. ${askSum ? 'M + m' : 'M − m'}의 값은?',
    ans,
    '풀이 1(벤 다이어그램): n(A ∩ B) = x로 놓으면 A만 $a − x, B만 $b − x, 바깥 $u − ($a + $b − x)이고 모두 0 이상이어야 해요. '
        '그래서 ${max(0, a + b - u)} ≤ x ≤ ${yo(min(a, b))}.\n'
        '풀이 2(합집합 범위): n(A ∩ B) = $a + $b − n(A ∪ B)이고 ${max(a, b)} ≤ n(A ∪ B) ≤ ${yo(min(u, a + b))}. '
        'n(A ∪ B)가 클수록 n(A ∩ B)가 작아요.\n'
        'M = $mx, m = ${yo(mn)}. ${askSum ? 'M + m' : 'M − m'} = ${yo(ans)}.\n'
        '발상 트리거: 최대는 작은 집합이 큰 집합에 쏙 들어갈 때, 최소는 두 집합이 U 안에서 최대한 떨어질 때예요.',
    // 풀이 그림은 x로 둔 두 집합 벤 다이어그램(정답 수치는 넣지 않는다)
  ));
}

ElemAdvancedItem _lv3Three(Random r) {
  final x = [for (var t = 0; t < 7; t++) rnd(r, 1, 8)];
  final na = x[0] + x[3] + x[4] + x[6], nb = x[1] + x[3] + x[5] + x[6], nc = x[2] + x[4] + x[5] + x[6];
  final nab = x[3] + x[6], nbc = x[5] + x[6], nca = x[4] + x[6], nabc = x[6];
  final total = x.reduce((p, q) => p + q);
  if (r.nextBool()) {
    final exactlyOne = x[0] + x[1] + x[2];
    return _item(numQ(
      '세 집합 A, B, C에 대하여 n(A) = $na, n(B) = $nb, n(C) = $nc, n(A ∩ B) = $nab, n(B ∩ C) = $nbc, n(C ∩ A) = $nca, n(A ∩ B ∩ C) = $nabc일 때, '
          '세 집합 중 한 집합에만 속하는 원소의 개수는?',
      exactlyOne,
      '안쪽부터 채워요. 셋 다 $nabc → 둘만 겹친 칸 A ∩ B만 ${x[3]}, B ∩ C만 ${x[5]}, C ∩ A만 ${x[4]} → '
          'A만 $na − ${x[3]} − ${x[4]} − $nabc = ${x[0]}, B만 ${x[1]}, C만 ${x[2]}. 합은 ${yo(exactlyOne)}.\n'
          '발상 트리거: 「~에만」을 물으면 공식보다 벤 다이어그램을 가운데부터 채우는 풀이가 빨라요.',
      figure: venn3(),
    ));
  }
  return _item(numQ(
    '세 집합 A, B, C에 대하여 n(A) = $na, n(B) = $nb, n(C) = $nc, n(A ∩ B) = $nab, n(B ∩ C) = $nbc, n(C ∩ A) = $nca, n(A ∩ B ∩ C) = $nabc일 때, '
        'n(A ∪ B ∪ C)의 값은?',
    total,
    'n(A ∪ B ∪ C) = ${na + nb + nc} − ${nab + nbc + nca} + $nabc = ${yo(total)}. '
        '세 번 더해진 가운데 칸을 두 번 겹친 칸에서 세 번 빼니 마지막에 한 번 다시 더해요.',
    figure: venn3(),
  ));
}

ElemAdvancedItem h1SetLv3(Random r, int i) => switch (i % 6) {
      0 => _lv3Laws(r),
      1 => _lv3MaxMin(r),
      2 => _lv3Three(r),
      3 => h1SetHardGenLv3(r, 0),
      4 => h1SetHardGenLv3(r, 1),
      _ => h1SetHardGenLv3(r, 2),
    };

// ───────────────────────── Lv 4 ─────────────────────────

/// Aₖ = {x | x는 k의 배수인 자연수}의 문장 하나를 원하는 참 · 거짓으로 만든다.
HapStmt _multStmt(Random r, bool want) {
  while (true) {
    switch (rnd(r, 0, 2)) {
      case 0:
        final m = rnd(r, 2, 24), k = rnd(r, 2, 12);
        if (m == k) continue;
        final t = m % k == 0;
        if (t != want) continue;
        return (
          text: 'A${sub(m)} ⊂ A${sub(k)}',
          truth: t,
          why: t ? '$m의 배수는 모두 $k의 배수예요($m = $k × ${m ~/ k}).' : '${eunNeun(m)} $k의 배수가 아니라서 $m ∈ A${sub(m)}이지만 $m ∉ ${yo('A${sub(k)}')}.',
        );
      case 1:
        final p = rnd(r, 2, 9), q = rnd(r, 2, 9);
        if (p == q) continue;
        final l = lcm(p, q);
        final shown = want ? l : (gcd(p, q) > 1 ? p * q : l * 2);
        if ((shown == l) != want) continue;
        return (
          text: 'A${sub(p)} ∩ A${sub(q)} = A${sub(shown)}',
          truth: shown == l,
          why: '두 배수 집합의 교집합은 공배수, 곧 최소공배수 $l의 배수 집합이에요.',
        );
      default:
        final p = rnd(r, 2, 6), q = p * rnd(r, 2, 4);
        final g = rnd(r, 2, 9), h = rnd(r, 2, 9);
        if (want) {
          return (
            text: 'A${sub(p)} ∪ A${sub(q)} = A${sub(p)}',
            truth: true,
            why: '${eunNeun(q)} $p의 배수라서 A${sub(q)} ⊂ ${yo('A${sub(p)}')}. 합쳐도 ${yo('A${sub(p)}')}.',
          );
        }
        if (g == h || g % h == 0 || h % g == 0) continue;
        final d = gcd(g, h);
        return (
          text: 'A${sub(g)} ∪ A${sub(h)} = A${sub(d)}',
          truth: false,
          why: '${eunNeun(d)} A${sub(d)}의 원소지만 $g의 배수도 $h의 배수도 아니에요. 그래서 A${sub(g)} ∪ A${sub(h)} ≠ ${yo('A${sub(d)}')}.',
        );
    }
  }
}

ElemAdvancedItem _lv4Mult(Random r) {
  final want = _target(r);
  final stmts = <HapStmt>[];
  final seen = <String>{};
  for (final w in want) {
    while (true) {
      final s = _multStmt(r, w);
      if (seen.add(s.text)) {
        stmts.add(s);
        break;
      }
    }
  }
  return _item(hapQ('자연수 k에 대하여 집합 Aₖ = {x | x는 k의 배수인 자연수}라 할 때,', stmts));
}

ElemAdvancedItem _lv4AtLeast(Random r) {
  if (r.nextBool()) {
    final n = rnd(r, 5, 8);
    final odd = (n + 1) ~/ 2, even = n ~/ 2;
    final ans = (pow2(odd) - 1) * (pow2(even) - 1);
    return _item(numQ(
      '집합 ${rangeText(n)}의 부분집합 중 홀수와 짝수를 각각 적어도 하나씩 원소로 갖는 것의 개수는?',
      ans,'학생: 홀수도 적어도 하나, 짝수도 적어도 하나씩 넣으라니 경우를 다 나눠야 하나요?\n'
'호롱: 홀수 묶음과 짝수 묶음은 겹치지 않으니까 따로 골라 곱하면 훨씬 깔끔해요. '
'홀수 $odd개로 만들 수 있는 부분집합은 2${sup(odd)} = ${pow2(odd)}개인데, 하나도 안 고르는 공집합 1개를 빼면 ${pow2(odd) - 1}가지예요. '
'짝수 $even개도 마찬가지로 공집합을 빼면 2${sup(even)} − 1 = ${pow2(even) - 1}가지예요.\n'
'호롱: 두 선택을 곱하면 ${pow2(odd) - 1} × ${pow2(even) - 1} = ${yo(ans)}. '
'(여사건으로 전체 ${pow2(n)}개에서 홀수 없음 ${pow2(even)}개와 짝수 없음 ${pow2(odd)}개를 빼고, 두 번 빠진 공집합 1개를 다시 더해도 같은 답이에요.)\n'
'기억: 겹치지 않는 묶음마다 「적어도 하나」가 걸리면 (2ᵃ − 1)(2ᵇ − 1)로 곱해요.',
    ));
  }
  final n = rnd(r, 6, 9), k = rnd(r, 2, 4);
  final a = pickDistinct(r, k, 1, n);
  final ans = pow2(n) - pow2(n - k);
  return _item(numQ(
    'U = ${rangeText(n)}, A = ${setText(a)}일 때, U의 부분집합 X 중 A ∩ X ≠ ∅인 것의 개수는?',
    ans,'학생: A ∩ X ≠ ∅이면 A의 원소를 1개, 2개, … 갖는 경우를 다 나눠서 더해야 하나요?\n'
'호롱: 그렇게 나눠도 되지만, 「적어도 하나 갖는다」는 반대 경우인 「하나도 안 갖는다(A ∩ X = ∅)」를 빼는 게 훨씬 빨라요. '
'전체 부분집합은 2${sup(n)} = ${pow2(n)}개이고, A의 원소 $k개를 모두 제외하고 나머지 ${n - k}개로만 만든 부분집합은 2${sup(n - k)} = ${pow2(n - k)}개예요.\n'
'호롱: 따라서 전체에서 반대 경우를 빼면 ${pow2(n)} − ${pow2(n - k)} = ${yo(ans)}.\n'
'기억: 「A ∩ X ≠ ∅」은 「적어도 하나 포함」이므로 전체 2ⁿ에서 제외 경우 2ⁿ⁻ᵏ를 빼요.',
  ));
}

ElemAdvancedItem _lv4Infer(Random r) {
  final onlyA = rnd(r, 2, 15), onlyB = rnd(r, 2, 15), both = rnd(r, 1, 12), out = rnd(r, 1, 12);
  final u = onlyA + onlyB + both + out, a = onlyA + both, b = onlyB + both;
  switch (rnd(r, 0, 2)) {
    case 0:
      return _item(numQ(
        'n(U) = $u, n(A) = $a, n(B) = $b, n(Aᶜ ∩ Bᶜ) = $out일 때, n(A ∩ B)의 값은?',
        both,'학생: n(Aᶜ ∩ Bᶜ) = ${fga(out)} 주어졌는데, 여집합끼리 교집합이라 벤 다이어그램에서 어디인지 헷갈려요.\n'
'호롱: 드모르간 법칙으로 묶으면 Aᶜ ∩ Bᶜ = (A ∪ B)ᶜ이에요. 즉 A ∪ B 바깥쪽의 원소가 $out개라는 뜻이죠. '
'전체 n(U) = $u에서 바깥 $out개를 빼면 n(A ∪ B) = $u − $out = ${yo(u - out)}.\n'
'호롱: 이제 합집합 공식 n(A ∪ B) = n(A) + n(B) − n(A ∩ B)에 넣으면 n(A ∩ B) = $a + $b − ${u - out} = ${yo(both)}.\n'
'기억: Aᶜ ∩ Bᶜ = (A ∪ B)ᶜ으로 먼저 바꾼 뒤 전체에서 빼서 합집합 개수를 구해요.',
      ));
    case 1:
      return _item(numQ(
        'n(U) = $u, n(Aᶜ) = ${u - a}, n(Bᶜ) = ${u - b}, n(Aᶜ ∪ Bᶜ) = ${u - both}일 때, n(A ∪ B)의 값은?',
        a + b - both,'학생: 여집합 개수가 세 개나 나와서 어디부터 정리해야 할지 모르겠어요.\n'
'호롱: 하나씩 전체 n(U) = $u에서 빼서 원래 집합 개수로 바꾸면 쉬워요! '
'먼저 n(A) = $u − ${u - a} = $a, n(B) = $u − ${u - b} = ${yo(b)}. '
'또 드모르간 법칙으로 Aᶜ ∪ Bᶜ = (A ∩ B)ᶜ이므로 n(A ∩ B) = $u − ${u - both} = ${yo(both)}.\n'
'호롱: 이제 n(A ∪ B) = n(A) + n(B) − n(A ∩ B) = $a + $b − $both = ${yo(a + b - both)}.\n'
'기억: 여집합 조건은 모두 n(U)에서 빼 원래 집합과 교집합 개수로 바꾼 뒤 공식에 넣어요.',
      ));
    default:
      return _item(numQ(
        'n(A ∪ B) = ${onlyA + onlyB + both}, n(A − B) = $onlyA, n(B − A) = $onlyB일 때, n(A) × n(B)의 값은?',
        a * b,'학생: n(A − B)랑 n(B − A)는 아는데 n(A)와 n(B)를 구하려면 교집합 개수가 필요하지 않나요?\n'
'호롱: 맞아요! 벤 다이어그램을 보면 A ∪ B는 서로 겹치지 않는 세 조각 (A − B), (A ∩ B), (B − A)로 딱 나뉘어요. '
'그래서 n(A ∩ B) = ${onlyA + onlyB + both} − $onlyA − $onlyB = ${yo(both)}.\n'
'호롱: 그러면 n(A) = $onlyA + $both = $a, n(B) = $onlyB + $both = ${fgo(b)}이고, 구하는 곱은 $a × $b = ${yo(a * b)}.\n'
'기억: A ∪ B를 세 겹치지 않는 영역으로 나누면 교집합 개수가 바로 나와요.',
        figure: venn2(),
      ));
  }
}

ElemAdvancedItem h1SetLv4(Random r, int i) => switch (i % 4) {
      0 => _lv4Mult(r),
      1 => _lv4AtLeast(r),
      2 => _lv4Infer(r),
      _ => h1SetHardGenLv4(r),
    };

final ElemAdvancedLadder h1SetLadder = ElemAdvancedLadder(
  unitId: 'h1-set',
  treeId: '고1-집합-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: 'ㄱ·ㄴ·ㄷ 판단 · 조건 붙은 부분집합 · 풀이 비교',
      summary: '구체적인 집합으로 ㄱ·ㄴ·ㄷ을 판단하고, 반드시 포함 · 제외 · 적어도 하나 조건의 부분집합을 세고, 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 집합 판단', '조건 붙은 부분집합 세기', '풀이 1 vs 풀이 2', '세 과목 정확히 둘 최대·최소', '대칭차집합과 포함·배제', 'B ∖ A 합 조건 순서쌍'],
      seconds: 70,
      gen: h1SetLv2,
      guideSource: h1SetGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '집합의 법칙 · 최댓값과 최솟값 · 세 집합',
      summary: '집합의 법칙을 반례로 판단하고, n(A ∩ B)의 범위를 두 가지 풀이로 구하고, 세 집합의 원소의 개수를 구해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 집합의 법칙', 'n(A ∩ B)의 최댓값 · 최솟값', '세 집합의 원소의 개수', '합·곱 배수 조건 부분집합', '배수 집합 삼중 대칭차집합', '조건제시법 U 경계 합집합'],
      seconds: 95,
      gen: h1SetLv3,
      guideSource: h1SetGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '배수 집합 Aₖ · 여사건으로 세기 · 영역 추론',
      summary: '배수 집합의 포함 관계와 연산을 판단하고, 「적어도 하나」 조건을 여사건으로 세고, 여집합 조건에서 영역을 거꾸로 추론해요.',
      typeTitles: const ['배수 집합 Aₖ ㄱ·ㄴ·ㄷ', '여사건으로 부분집합 세기', '조건으로 영역 추론', 'A∩B∩C=∅ 쌍별 교집합 최대·최소'],
      seconds: 120,
      gen: h1SetLv4,
      guideSource: h1SetGuideLv4,
    ),
  ],
);
