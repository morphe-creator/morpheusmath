/// 고3 「경우의 수」 심화 사다리 Lv 2~5.
///
/// - Lv 2 응용: 원순열 · 중복순열 · 같은 것이 있는 순열 ㄱ·ㄴ·ㄷ, 조건 있는 원순열(부부 교대 · 사이에 한 명),
///   「풀이 1 vs 풀이 2」 편지와 우체통(고르는 쪽과 고를 대상) · 원순열의 나눗셈.
/// - Lv 3 심화 Lv1: 중복조합 · 최단 경로 ㄱ·ㄴ·ㄷ, 조건 있는 정수해(하한 · 짝수 조건), 「풀이 1 vs 풀이 2」 양의 정수해.
/// - Lv 4 심화 Lv2: 이항정리 · 파스칼의 삼각형 ㄱ·ㄴ·ㄷ, 곱의 전개식의 계수, 「풀이 1 vs 풀이 2」 상수항.
/// - Lv 5 최상위(수능 · 모의 28 · 29 · 30번): 조건 (가) · (나)를 만족시키는 함수의 개수(f(1) ≤ … ≤ f(m)이고 f(k)가 정해진 함수 · 양 끝의 합이 정해진 함수),
///   중복조합 + 여사건 · 포함배제(상한이 있는 정수해), 조건이 있는 최단 경로(지나는 점 + 막힌 도로 · 두 점 중 적어도 하나),
///   「풀이 1 vs 풀이 2」 f(1) ≤ … ≤ f(m)인 함수의 개수(중복조합 vs 같은 것이 있는 순열) · 지나지 않는 경로(빼기 vs 더해 적기).
///
/// 풀이 비교 문항은 두 풀이를 나란히 보여 주고, 왜 한 풀이가 더 빠르거나 안전한지 「발상 트리거」 한 줄로 정리한다.
/// 틀린 풀이는 늘 참값과 다른 값을 내도록 만든다(두 풀이의 답이 같아 보이는 모호한 보기를 막는다).
library;

import 'h3_comb_hard_addon.dart';

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_comb_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_comb_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

ElemAdvancedItem _item(ElemProblem p) => ElemAdvancedItem(p);

/// 목표 참 · 거짓 조합.
List<bool> _target(Random r) => pick(r, kHapTargets);

const List<String> _cmpChoices = [
  '풀이 1만 옳다.',
  '풀이 2만 옳다.',
  '두 풀이 모두 옳다.',
  '두 풀이 모두 옳지 않다.',
];

/// 발상 트리거를 붙인 문항.
ElemAdvancedItem _trig(ElemProblem p, String trigger, {ElemFigure? figure}) => _item(ElemProblem(
    prompt: p.prompt, answer: p.answer, choices: p.choices, figure: figure ?? p.figure, explanation: '${p.explanation}\n발상 트리거: $trigger'));

/// 합답형 문항에 발상 트리거를 붙인다.
ElemAdvancedItem _hap(String lead, List<HapStmt> stmts, String trigger, {ElemFigure? figure}) => _trig(hapQ(lead, stmts, figure: figure), trigger);

/// 풀이 비교 문항: variant 0 둘 다 옳음, 1 풀이 1만, 2 풀이 2만, 3 둘 다 틀림.
ElemAdvancedItem _compare(String lead, int variant, (String, String) good, (String, String) bad, List<String> whys, String trigger, {ElemFigure? figure}) {
  final (g1, g2) = good;
  final (b1, b2) = bad;
  final (s1, s2) = switch (variant) { 0 => (g1, g2), 1 => (g1, b2), 2 => (b1, g2), _ => (b1, b2) };
  final answer = switch (variant) { 0 => _cmpChoices[2], 1 => _cmpChoices[0], 2 => _cmpChoices[1], _ => _cmpChoices[3] };
  return _item(h1Fixed('$lead 두 학생이 다음과 같이 구하였다.\n$s1\n$s2\n두 풀이에 대한 설명으로 옳은 것은?', answer, _cmpChoices, '${whys[variant]}\n발상 트리거: $trigger',
      figure: figure));
}

// ───────────────────────── Lv 2 ─────────────────────────

/// 원순열 · 중복순열 · 같은 것이 있는 순열 · 함수의 개수 ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv2Hap(Random r) {
  final want = _target(r);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  HapStmt make(int kind, bool truth) {
    switch (kind) {
      case 0:
        final n = rnd(r, 4, 7);
        final v = factorial(n - 1);
        final shown = truth ? v : factorial(n) ~/ 2;
        return (text: '서로 다른 $n명이 원탁에 둘러앉는 방법의 수는 $shown이다.', truth: truth, why: '원순열이라 ($n − 1)! = ${cyo('$v')}');
      case 1:
        while (true) {
          final n = rnd(r, 2, 5), k = rnd(r, 2, 5);
          if (n == k || powInt(n, k) == powInt(k, n)) continue;
          final v = powInt(n, k);
          final shown = truth ? v : powInt(k, n);
          return (text: '${piT(n, k)} = $shown이다.', truth: truth, why: '${piT(n, k)} = ${pwT(n, k)} = ${cyo('$v')}');
        }
      case 2:
        while (true) {
          final kinds = rnd(r, 2, 3);
          final cs = [for (var j = 0; j < kinds; j++) rnd(r, 1, 3)];
          final n = cs.fold(0, (a, b) => a + b);
          if (n < 4 || cs.where((c) => c >= 2).length < 2) continue;
          final txt = [for (var j = 0; j < kinds; j++) for (var q = 0; q < cs[j]; q++) 'abc'[j]].join(', ');
          final v = multi(cs);
          final shown = truth ? v : factorial(n) ~/ factorial(cs.reduce(max));
          return (text: '${ceul(txt)} 일렬로 나열하는 방법의 수는 $shown이다.', truth: truth, why: '같은 문자끼리 바꾸는 수로 모두 나눠 ${multiT(cs)} = ${cyo('$v')}');
        }
      default:
        while (true) {
          final m = rnd(r, 2, 4), n = rnd(r, 2, 4);
          if (m == n || powInt(n, m) == powInt(m, n)) continue;
          final v = powInt(n, m);
          final shown = truth ? v : powInt(m, n);
          return (text: '집합 X = ${upTo(m)}에서 집합 Y = ${upTo(n)}로의 함수의 개수는 $shown이다.', truth: truth,
              why: 'X의 원소 $m개가 각각 $n가지씩이라 ${pwT(n, m)} = ${cyo('$v')}');
        }
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
  return _hap('다음 경우의 수에 대하여', stmts,
      '「원형인가 → (n − 1)!」, 「중복을 허락하여 나열하는가 → nʳ(고르는 쪽이 지수)」, 「같은 것이 있는가 → 같은 것의 계승으로 나누기」를 문장마다 차례로 물어요.');
}

/// 조건 있는 원순열: 부부 교대 · A와 B 사이에 정확히 한 명 · 특정 두 명이 이웃하고 다른 한 명은 떨어지기.
ElemAdvancedItem _lv2Cond(Random r) {
  switch (r.nextInt(3)) {
    case 0:
      final m = rnd(r, 2, 4);
      final v = 2 * factorial(m - 1);
      return _trig(
          numQ('부부 $m쌍이 원탁에 둘러앉을 때, 부부끼리는 서로 이웃하고 남자와 여자가 교대로 앉는 방법의 수는?', v,
              '부부마다 한 묶음으로 보면 $m개의 원순열 (${m - 1})! = ${factorial(m - 1)}가지예요. 교대로 앉으려면 모든 묶음이 「남자 → 여자」 또는 모두 「여자 → 남자」로 같은 방향이어야 해서 2가지예요. ${factorial(m - 1)} × 2 = ${cyo('$v')}'),
          '두 조건이 겹치면 한 조건(이웃 → 묶기)으로 개수를 줄인 뒤, 남은 조건(교대)이 묶음 안의 순서를 얼마나 제한하는지 봐요.');
    case 1:
      final n = rnd(r, 5, 8);
      final v = 2 * (n - 2) * factorial(n - 3);
      return _trig(
          numQ('A, B를 포함한 $n명이 원탁에 둘러앉을 때, A와 B가 한 명을 사이에 두고 앉는 방법의 수는?', v,
              'A와 B 사이에 앉을 사람을 고르는 ${n - 2}가지, A ○ B를 한 묶음으로 보면 ${n - 2}개의 원순열 (${n - 3})! = ${factorial(n - 3)}가지, 묶음 안에서 A와 B를 바꾸는 2가지를 곱해 ${cyo('$v')}'),
          '「사이에 k명」은 사이에 앉을 사람을 먼저 골라 한 묶음으로 만들어요. 원순열은 묶은 뒤의 개수로 (개수 − 1)!이에요.');
    default:
      final n = rnd(r, 5, 8);
      // A, B는 이웃, C는 A와도 B와도 이웃하지 않음.
      final rest = n - 3;
      final v = factorial(rest) * 2 * (rest - 1);
      return _trig(
          numQ('A, B, C를 포함한 $n명이 원탁에 둘러앉을 때, A와 B는 이웃하고 C는 A와도 B와도 이웃하지 않게 앉는 방법의 수는?', v,
              'A, B와 C를 뺀 $rest명과 AB 묶음을 원형으로 놓는 (${rest + 1} − 1)! = ${factorial(rest)}가지, 묶음 안의 순서 2가지예요. '
              'C는 ${rest + 1}개의 틈 중 AB 묶음의 양옆 2곳을 뺀 ${rest - 1}곳에 앉아요. ${factorial(rest)} × 2 × ${rest - 1} = ${cyo('$v')}'),
          '이웃하는 것은 먼저 묶고, 이웃하지 않는 것은 나중에 틈에 넣어요. 틈의 수를 셀 때 금지된 틈을 빼요.');
  }
}

/// 풀이 비교: 편지와 우체통(고르는 쪽) · 원순열의 나눗셈.
ElemAdvancedItem _lv2Compare(Random r) {
  final variant = rnd(r, 0, 3);
  if (r.nextBool()) {
    while (true) {
      final a = rnd(r, 2, 5), b = rnd(r, 2, 4);
      if (a == b || powInt(b, a) == powInt(a, b)) continue;
      final v = powInt(b, a);
      final wrong1 = powInt(a, b), wrong2 = hcomb(b, a);
      if (wrong2 == v) continue;
      final g1 = '풀이 1: 편지마다 우체통 $b개 중 하나를 고르므로 ${List.filled(a, '$b').join(' × ')} = ${pwT(b, a)} = $v이다.';
      final g2 = '풀이 2: 편지 $a통의 집합에서 우체통 $b개의 집합으로의 함수의 개수와 같으므로 ${piT(b, a)} = $v이다.';
      final b1 = '풀이 1: 우체통마다 편지 $a통 중 하나를 받으므로 ${pwT(a, b)} = $wrong1이다.';
      final b2 = '풀이 2: 우체통 $b개 중에서 중복을 허락하여 $a개를 고르면 되므로 ${hT(b, a)} = $wrong2이다.';
      return _compare('한 우체통에 여러 통을 넣을 수 있을 때, 서로 다른 편지 $a통을 서로 다른 우체통 $b개에 넣는 방법의 수를', variant, (g1, g2), (b1, b2), [
        '두 풀이 모두 편지를 「고르는 쪽」으로 보았어요. 답은 ${cyo('$v')}',
        '풀이 1은 옳아요. 풀이 2는 편지가 서로 다른데 중복조합으로 세서 어느 편지가 어디 갔는지를 놓쳤어요. 답은 ${cyo('$v')}',
        '풀이 1은 우체통이 편지를 하나씩 받는다고 보았는데, 우체통은 여러 통을 받거나 한 통도 받지 않을 수 있어요. 풀이 2가 옳고 답은 ${cyo('$v')}',
        '풀이 1은 고르는 쪽을 거꾸로 잡았고, 풀이 2는 서로 다른 편지를 같은 것처럼 셌어요. 답은 ${cyo('$v')}',
      ], '「정확히 하나를 고르는 쪽」이 지수예요. 편지는 반드시 한 우체통에 들어가지만 우체통은 몇 통을 받을지 모르니, 편지가 고르는 쪽이에요. 고르는 것이 서로 다르면 중복조합이 아니라 중복순열이에요.');
    }
  }
  final n = rnd(r, 5, 8);
  final v = factorial(n - 1);
  final g1 = '풀이 1: 일렬로 나열한 $n!가지 중 회전하여 같은 것이 $n개씩 있으므로 {$n!/$n} = $v이다.';
  final g2 = '풀이 2: 한 명을 기준으로 앉히면 나머지 ${n - 1}명은 기준에서부터 차례로 앉는 일렬 배열과 같으므로 ${n - 1}! = $v이다.';
  final b1 = '풀이 1: 원탁에서는 시계 방향과 시계 반대 방향이 같은 배열이므로 {$n!/2} = ${factorial(n) ~/ 2}이다.';
  final b2 = '풀이 2: 한 명을 기준으로 앉혀도 나머지 ${n - 1}명의 배열이 회전하면 같아지므로 {${n - 1}!/${n - 1}} = ${factorial(n - 2)}이다.';
  return _compare('서로 다른 $n명이 원탁에 둘러앉는 방법의 수를', variant, (g1, g2), (b1, b2), [
    '두 풀이 모두 회전하여 같은 것을 한 번만 나눴어요. 답은 ${cyo('$v')}',
    '풀이 1은 옳아요. 풀이 2는 기준을 정한 뒤에 다시 나눴어요. 기준이 생기면 더 이상 회전이 없어요. 답은 ${cyo('$v')}',
    '풀이 1은 「뒤집어서 같은 것」을 같다고 보았어요. 원순열은 회전만 같은 것으로 보고, 뒤집은 배열(시계 방향 ↔ 반대 방향)은 다른 배열이에요. 풀이 2가 옳고 답은 ${cyo('$v')}',
    '풀이 1은 뒤집기를 같게 보았고, 풀이 2는 기준을 정한 뒤 또 나눴어요. 답은 ${cyo('$v')}',
  ], '원순열의 「÷ n」은 회전 n가지를 한 번 나누는 것이에요. 한 사람을 기준으로 앉히는 순간 회전은 사라지므로 다시 나누지 않아요.');
}

ElemAdvancedItem h3CombLv2(Random r, int i) => switch (i % 3) {
      0 => _lv2Hap(r),
      1 => _lv2Cond(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

/// 중복조합 · 최단 경로 ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv3Hap(Random r) {
  final want = _target(r);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  HapStmt make(int kind, bool truth) {
    switch (kind) {
      case 0:
        final n = rnd(r, 2, 5), k = rnd(r, 2, 5);
        final v = hcomb(n, k);
        final shown = truth ? v : comb(n + k, k);
        return (text: '${hT(n, k)} = $shown이다.', truth: truth, why: '${hT(n, k)} = ${cT(n + k - 1, k)} = ${cyo('$v')}');
      case 1:
        final m = rnd(r, 5, 10);
        final v = hcomb(3, m - 3);
        final shown = truth ? v : hcomb(3, m);
        return (text: '방정식 x + y + z = $m의 양의 정수해의 개수는 $shown이다.', truth: truth,
            why: '1씩 먼저 주면 합이 ${m - 3}인 음이 아닌 정수해라서 ${hT(3, m - 3)} = ${cyo('$v')}');
      case 2:
        while (true) {
          final w = rnd(r, 2, 5), h = rnd(r, 2, 4);
          final v = comb(w + h, w);
          if (v == w * h) continue;
          final shown = truth ? v : w * h;
          return (text: '가로 $w칸, 세로 $h칸인 바둑판 모양의 도로망에서 한쪽 끝 교차점에서 대각선 반대쪽 끝 교차점까지 최단 거리로 가는 방법의 수는 $shown이다.', truth: truth,
              why: '→ $w개와 ↑ $h개의 나열이라 {${w + h}!/$w!$h!} = ${cyo('$v')}');
        }
      default:
        final n = rnd(r, 3, 6);
        final v = hcomb(n, 3);
        final shown = truth ? v : comb(n, 3);
        return (text: '집합 {1, 2, 3}에서 집합 ${upTo(n)}로의 함수 f 중 f(1) ≤ f(2) ≤ f(3)인 것의 개수는 $shown이다.', truth: truth,
            why: '등호가 있으니 중복을 허락하여 3개를 고르는 ${hT(n, 3)} = ${cyo('$v')}');
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
  return _hap('다음 경우의 수에 대하여', stmts, '「순서 없이 중복을 허락하여 고르기」면 ₙHᵣ = ₙ₊ᵣ₋₁Cᵣ, 「1 이상」 조건은 먼저 1씩 나눠 주고, 「등호 있는 크기 순서」는 중복조합, 「등호 없는 크기 순서」는 조합이에요.');
}

/// 조건 있는 정수해: 하한이 있는 네 문자 · 짝수 조건.
ElemAdvancedItem _lv3Int(Random r) {
  if (r.nextBool()) {
    final lows = [rnd(r, 0, 2), rnd(r, 1, 2), rnd(r, 0, 1), rnd(r, 1, 3)];
    final s = lows.fold(0, (a, b) => a + b);
    final m = rnd(r, s + 2, s + 8);
    final v = hcomb(4, m - s);
    final conds = [for (var j = 0; j < 4; j++) '${'xyzw'[j]} ≥ ${lows[j]}'].join(', ');
    return _trig(
        numQ('방정식 x + y + z + w = ${ceul('$m')} 만족시키는 정수 x, y, z, w의 순서쌍 (x, y, z, w) 중 $conds인 것의 개수는?', v,
            '각 문자에 하한만큼 먼저 주면 모두 ${cgo('$s')}, 남은 ${ceul('${m - s}')} 네 문자에 나눠요. ${hT(4, m - s)} = ${cT(m - s + 3, m - s)} = ${cyo('$v')}'),
        '하한이 있으면 「먼저 하한만큼 나눠 주고 남은 것을 자유롭게」로 바꿔요. 바꾼 뒤에는 모든 문자가 0 이상이라 ₙHᵣ 하나로 끝나요.');
  }
  final m = rnd(r, 4, 12);
  var v = 0;
  final parts = <String>[];
  for (var a = 0; 2 * a <= m; a++) {
    v += m - 2 * a + 1;
    parts.add('${m - 2 * a + 1}');
  }
  return _trig(
      numQ('방정식 x + y + z = ${ceul('$m')} 만족시키는 음이 아닌 정수 x, y, z의 순서쌍 (x, y, z) 중 x가 짝수인 것의 개수는?', v,
          'x = 2a (a = 0, 1, …, ${m ~/ 2})로 놓으면 y + z = $m − 2a의 음이 아닌 정수해는 $m − 2a + 1개예요. 모두 더하면 ${parts.join(' + ')} = ${cyo('$v')}'),
      '조건이 「짝수 · 홀수」처럼 한 문자에만 걸리면 그 문자의 값으로 경우를 나누고, 나머지 문자는 중복조합(두 문자면 합 + 1개)으로 세요.');
}

/// 풀이 비교: 양의 정수해.
ElemAdvancedItem _lv3Compare(Random r) {
  final m = rnd(r, 6, 12);
  final v = comb(m - 1, 2);
  final variant = rnd(r, 0, 3);
  final g1 = '풀이 1: x = x′ + 1, y = y′ + 1, z = z′ + 1로 놓으면 x′ + y′ + z′ = ${m - 3}의 음이 아닌 정수해이므로 ${hT(3, m - 3)} = $v이다.';
  final g2 = '풀이 2: ○를 $m개 일렬로 놓고 그 사이 ${m - 1}곳 중 2곳에 칸막이를 넣으면 되므로 ${cT(m - 1, 2)} = $v이다.';
  final b1 = '풀이 1: x, y, z 세 종류에서 중복을 허락하여 $m개를 고르면 되므로 ${hT(3, m)} = ${hcomb(3, m)}이다.';
  final b2 = '풀이 2: ○ $m개를 나열하고 칸막이 2개를 넣을 곳을 ○의 사이와 양 끝을 합한 ${m + 1}곳 중에서 고르면 되므로 ${cT(m + 1, 2)} = ${comb(m + 1, 2)}이다.';
  return _compare('방정식 x + y + z = $m의 양의 정수해의 개수를', variant, (g1, g2), (b1, b2), [
    '풀이 1은 1씩 먼저 나눠 주었고, 풀이 2는 칸막이가 양 끝이나 같은 곳에 오지 않게 ○ 사이에서만 골랐어요. 둘 다 옳고 답은 ${cyo('$v')}',
    '풀이 1은 옳아요. 풀이 2는 양 끝에도 칸막이를 허락해 0인 문자가 생기는 경우를 셌어요. 답은 ${cyo('$v')}',
    '풀이 1은 0을 허락하는 음이 아닌 정수해의 개수를 셌어요. 양의 정수해는 1씩 먼저 줘야 해요. 풀이 2가 옳고 답은 ${cyo('$v')}',
    '두 풀이 모두 0이 되는 경우를 함께 셌어요. 답은 ${cyo('$v')}',
  ], '「양의」를 보면 1씩 먼저 나눠 주거나, ○ 사이(양 끝 제외)에만 칸막이를 넣어요. 두 방법 모두 ₘ₋₁C₂로 같아요.');
}

ElemAdvancedItem h3CombLv3(Random r, int i) => switch (i % 3) {
      0 => _lv3Hap(r),
      1 => _lv3Int(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

String _xPlus(int a) => '(x ${a < 0 ? '−' : '+'} ${a.abs()})';
String _xp(int k) => k == 0 ? '' : (k == 1 ? 'x' : 'x${sup(k)}');
String _powT(int b, int e) => b < 0 ? '(${numText(b)})${sup(e)}' : (e == 1 ? '$b' : '$b${sup(e)}');

/// 이항정리 · 파스칼의 삼각형 ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv4Hap(Random r) {
  final want = _target(r);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  HapStmt make(int kind, bool truth) {
    switch (kind) {
      case 0:
        while (true) {
          final n = rnd(r, 4, 6), k = rnd(r, 1, n - 1), a = pick(r, const [2, 3, -2]);
          final v = comb(n, k) * powInt(a, n - k);
          final f = comb(n, k) * powInt(a, k);
          if (f == v) continue;
          final shown = truth ? v : f;
          return (text: '${_xPlus(a)}${sup(n)}의 전개식에서 ${_xp(k)}의 계수는 ${numText(shown)}이다.', truth: truth,
              why: 'x의 지수가 $k이면 r = ${n - k}라서 ${cT(n, n - k)} × ${_powT(a, n - k)} = ${cyo(numText(v))}');
        }
      case 1:
        final n = rnd(r, 5, 9);
        final shown = truth ? powInt(2, n) : n * n;
        return (text: '${cT(n, 0)} + ${cT(n, 1)} + ${cT(n, 2)} + … + ${cT(n, n)} = $shown이다.', truth: truth,
            why: '(1 + 1)${sup(n)} = ${pwT(2, n)} = ${cyo('${powInt(2, n)}')}');
      case 2:
        while (true) {
          final n = rnd(r, 4, 9), k = rnd(r, 1, n - 2);
          if (n + 1 == 2 * k + 1) continue;
          final rhs = truth ? cT(n + 1, k + 1) : cT(n + 1, k);
          return (text: '${cT(n, k)} + ${cT(n, k + 1)} = $rhs이다.', truth: truth,
              why: '이웃한 두 이항계수의 합은 아래 줄의 수라서 ${cT(n, k)} + ${cT(n, k + 1)} = ${cyo(cT(n + 1, k + 1))}');
        }
      default:
        final n = rnd(r, 5, 9);
        final ks = [for (var k = 1; k <= n; k += 2) k];
        final shown = truth ? powInt(2, n - 1) : powInt(2, n);
        return (text: '${[for (final k in ks) cT(n, k)].join(' + ')} = $shown이다.', truth: truth,
            why: 'r이 홀수인 이항계수의 합은 전체 ${pwT(2, n)}의 절반이라 ${pwT(2, n - 1)} = ${cyo('${powInt(2, n - 1)}')}');
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
  return _hap('이항정리와 이항계수에 대하여', stmts, '계수는 「일반항에서 지수가 맞는 r 찾기 → 상수의 거듭제곱까지 곱하기」, 합은 「x = 1, −1 넣기」, 이웃한 두 이항계수의 합은 「아래 줄로」예요.');
}

/// 곱의 전개식의 계수 · (x² + {a/x})ⁿ의 계수.
ElemAdvancedItem _lv4Prod(Random r) {
  if (r.nextBool()) {
    final m = rnd(r, 2, 5), n = rnd(r, 2, 5);
    final v = comb(m, 2) + 2 * m * n + 4 * comb(n, 2);
    return _trig(
        numQ('(1 + x)${sup(m)}(1 + 2x)${sup(n)}의 전개식에서 x²의 계수는?', v,
            'x²은 x² × 1, x × x, 1 × x²의 세 가지 짝으로 만들어져요. ${cT(m, 2)} × 1 + ${cT(m, 1)} × ${cT(n, 1)} × 2 + 1 × ${cT(n, 2)} × 2² = ${comb(m, 2)} + ${2 * m * n} + ${4 * comb(n, 2)} = ${cyo('$v')}'),
        '두 식의 곱에서 xᵏ의 계수는 「지수의 합이 k가 되는 짝」을 모두 찾아 곱해 더해요. 짝을 빠뜨리지 않게 한쪽 지수를 0부터 차례로 늘려요.');
  }
  while (true) {
    final n = rnd(r, 4, 7), a = rnd(r, 1, 3), rr = rnd(r, 1, n - 1);
    final k = 2 * n - 3 * rr;
    if (k < 0) continue;
    final v = comb(n, rr) * powInt(a, rr);
    return _trig(
        numQ('(x² + {$a/x})${sup(n)}의 전개식에서 ${_xp(k).isEmpty ? '상수항은' : '${_xp(k)}의 계수는'}?', v,
            '일반항 ${cT(n, 'r')}(x²)${sup(n)}⁻ʳ({$a/x})ʳ의 x의 지수는 ${2 * n} − 3r이에요. ${2 * n} − 3r = ${cira('$k')} r = ${cyo('$rr')}. ${cT(n, rr)} × ${_powT(a, rr)} = ${cyo('$v')}'),
        '분모에 x가 있으면 일반항의 x의 지수를 r의 일차식으로 먼저 정리해요. 그 일차식이 원하는 지수와 같아지는 r 하나만 찾으면 돼요.');
  }
}

/// 풀이 비교: (x + {a/x})ⁿ의 상수항.
ElemAdvancedItem _lv4Compare(Random r) {
  final n = pick(r, const [4, 6, 8]), a = rnd(r, 2, 3);
  final h = n ~/ 2;
  final v = comb(n, h) * powInt(a, h);
  final variant = rnd(r, 0, 3);
  final g1 = '풀이 1: 일반항 ${cT(n, 'r')}x${sup(n)}⁻ʳ({$a/x})ʳ = ${cT(n, 'r')}$aʳx${sup(n)}⁻²ʳ에서 $n − 2r = 0, r = $h이므로 ${cT(n, h)} × ${pwT(a, h)} = $v이다.';
  final g2 = '풀이 2: $n개의 괄호 중 x를 고를 $h곳과 {$a/x}${cb(a) ? '을' : '를'} 고를 $h곳을 정하는 방법이 ${cT(n, h)}가지이고, 그때마다 ${cga(pwT(a, h))} 곱해지므로 $v이다.';
  final b1 = '풀이 1: 일반항에서 $n − 2r = 0, r = $h이므로 상수항은 ${cT(n, h)} = ${comb(n, h)}이다.';
  final b2 = '풀이 2: 일반항 ${cT(n, 'r')}x${sup(n)}⁻ʳ({$a/x})ʳ에서 x의 지수를 $n − r로 보면 $n − r = 0, r = $n이므로 ${cT(n, n)} × ${pwT(a, n)} = ${powInt(a, n)}이다.';
  return _compare('(x + {$a/x})${sup(n)}의 전개식에서 상수항을', variant, (g1, g2), (b1, b2), [
    '두 풀이 모두 x와 {$a/x}${cb(a) ? '을' : '를'} 같은 횟수만큼 골랐어요. 답은 ${cyo('$v')}',
    '풀이 1은 옳아요. 풀이 2는 {$a/x}의 분모 x를 지수에 반영하지 않았어요. 답은 ${cyo('$v')}',
    '풀이 1은 상수 $a의 거듭제곱 ${ceul(pwT(a, h))} 빠뜨렸어요. 풀이 2가 옳고 답은 ${cyo('$v')}',
    '풀이 1은 상수의 거듭제곱을 빠뜨렸고, 풀이 2는 분모의 x를 지수에 넣지 않았어요. 답은 ${cyo('$v')}',
  ], '상수항은 「x의 지수 = 0」이에요. 분모의 x는 지수를 빼고, 상수는 r제곱으로 따라와요. 일반항을 한 줄로 정리하면 두 실수가 함께 사라져요.');
}

ElemAdvancedItem h3CombLv4(Random r, int i) => switch (i % 3) {
      0 => _lv4Hap(r),
      1 => _lv4Prod(r),
      _ => _lv4Compare(r),
    };

// ───────────────────────── Lv 5 ─────────────────────────

/// 조건을 만족시키는 함수의 개수(수능 28 · 29번형).
ElemAdvancedItem _lv5Func(Random r) {
  if (r.nextBool()) {
    final m = rnd(r, 4, 5), n = rnd(r, 4, 6), k = rnd(r, 2, m - 1), val = rnd(r, 2, n - 1);
    final left = hcomb(val, k - 1), right = hcomb(n - val + 1, m - k);
    final v = left * right;
    final chain = [for (var j = 1; j <= m; j++) 'f($j)'].join(' ≤ ');
    return _trig(
        numQ('집합 X = ${upTo(m)}에서 집합 Y = ${upTo(n)}로의 함수 f 중 다음 조건을 만족시키는 함수의 개수는?\n(가) $chain\n(나) f($k) = $val', v,
            'f($k) = ${ceul('$val')} 기준으로 나눠요. ${cen([for (var j = 1; j < k; j++) 'f($j)'].join(', '))} 1 이상 $val 이하에서 크기 순서대로 고르는 ${hT(val, k - 1)} = $left가지, '
            '${cen([for (var j = k + 1; j <= m; j++) 'f($j)'].join(', '))} $val 이상 $n 이하에서 고르는 ${hT(n - val + 1, m - k)} = $right가지라서 $left × $right = ${cyo('$v')}'),
        '정해진 함숫값이 있으면 그 값을 경계로 양쪽을 나눠, 각각 「범위 안에서 중복을 허락하여 크기 순서대로 고르기」(중복조합)로 세고 곱해요.');
  }
  final m = rnd(r, 3, 5), n = rnd(r, 4, 6);
  final s = rnd(r, 3, 2 * n - 1);
  var v = 0;
  final parts = <String>[];
  for (var a = 1; a <= n; a++) {
    final b = s - a;
    if (b < a || b > n) continue;
    final c = hcomb(b - a + 1, m - 2);
    v += c;
    parts.add('(f(1), f($m)) = ($a, $b) → ${hT(b - a + 1, m - 2)} = $c');
  }
  if (v == 0) return _lv5Func(r);
  final chain = [for (var j = 1; j <= m; j++) 'f($j)'].join(' ≤ ');
  return _trig(
      numQ('집합 X = ${upTo(m)}에서 집합 Y = ${upTo(n)}로의 함수 f 중 다음 조건을 만족시키는 함수의 개수는?\n(가) $chain\n(나) f(1) + f($m) = $s', v,
          '양 끝의 값 f(1), ${ceul('f($m)')} 먼저 정하면 가운데 ${m - 2}개는 f(1) 이상 f($m) 이하에서 중복을 허락하여 크기 순서대로 골라요. ${parts.join(', ')}. 모두 더하면 ${cyo('$v')}'),
      '양 끝의 값에 조건이 걸리면 양 끝을 순서쌍으로 먼저 나열하고, 그 사이를 중복조합으로 채워요. 가운데 범위의 원소 수가 경우마다 달라지는 데 주의해요.');
}

/// 중복조합 + 여사건 · 포함배제(상한이 있는 정수해).
ElemAdvancedItem _lv5Hie(Random r) {
  if (r.nextBool()) {
    while (true) {
      final k = rnd(r, 3, 6), n = rnd(r, k + 1, 2 * k + 2);
      if (n > 3 * k) continue;
      final a0 = hcomb(3, n), a1 = n - (k + 1) >= 0 ? hcomb(3, n - (k + 1)) : 0, a2 = n - 2 * (k + 1) >= 0 ? hcomb(3, n - 2 * (k + 1)) : 0;
      final v = a0 - 3 * a1 + 3 * a2;
      final tail = a2 == 0 ? '' : ' 두 문자가 동시에 ${k + 1} 이상인 경우(${hT(3, n - 2 * (k + 1))} = $a2가지씩 3쌍)는 두 번 빠졌으니 다시 더해요.';
      return _trig(
          numQ('방정식 x + y + z = ${ceul('$n')} 만족시키는 음이 아닌 정수 x, y, z의 순서쌍 (x, y, z) 중 x ≤ $k, y ≤ $k, z ≤ $k인 것의 개수는?', v,
              '전체 ${hT(3, n)} = $a0가지에서 한 문자가 ${k + 1} 이상인 경우를 빼요. x ≥ ${k + 1}이면 ${ceul('${k + 1}')} 먼저 주고 남은 ${ceul('${n - k - 1}')} 나누는 ${hT(3, n - k - 1)} = $a1가지, 문자가 3개라 3배예요.$tail '
                      '$a0 − 3 × $a1${a2 == 0 ? '' : ' + 3 × $a2'} = ${cyo('$v')}'),
          '「~ 이하」 조건은 직접 세기 어려우니 「~ 초과」인 경우를 빼요(포함배제). 하나가 넘치는 경우를 빼고, 둘이 동시에 넘치는 경우를 다시 더해요.');
    }
  }
  final k = rnd(r, 3, 4), n = rnd(r, k + 1, 10);
  final all = hcomb(k, n), pos = hcomb(k, n - k);
  final v = all - pos;
  final vars = ['x', 'y', 'z', 'w'].take(k).toList();
  return _trig(
      numQ('방정식 ${vars.join(' + ')} = ${ceul('$n')} 만족시키는 음이 아닌 정수 ${vars.join(', ')}의 순서쌍 (${vars.join(', ')}) 중 0이 적어도 하나 있는 것의 개수는?', v,
          '여사건은 「모두 1 이상」이에요. 전체 ${hT(k, n)} = $all가지에서 양의 정수해 ${hT(k, n - k)} = $pos가지를 빼면 ${cyo('$v')}'),
      '「적어도 하나」는 여사건 「하나도 없음」을 빼요. 정수해의 여사건은 「모두 1 이상」이라 하나씩 먼저 나눠 주는 중복조합 하나로 끝나요.');
}

/// 「A 지점에서 오른쪽으로 a칸, 위로 b칸 떨어진 지점 P」(0칸인 방향은 뺀다).
String _spot(String name, int a, int b) {
  final moves = [if (a > 0) '오른쪽으로 $a칸', if (b > 0) '위로 $b칸'].join(', ');
  return 'A 지점에서 $moves 떨어진 지점 $name';
}

/// 조건이 있는 최단 경로(같은 것이 있는 순열).
ElemAdvancedItem _lv5Path(Random r) {
  while (true) {
    final w = rnd(r, 4, 6), h = rnd(r, 3, 4);
    if (r.nextBool()) {
      final a = rnd(r, 1, w - 1), b = rnd(r, 1, h - 1);
      // 막힌 도로: P 뒤쪽(P → B 구간)의 가로 도로 하나.
      final bx = rnd(r, a, w - 1), by = rnd(r, b, h);
      if (bx == a && by == b) continue; // P와 Q 이름표가 겹치지 않게
      final blocked = [((bx, by), (bx + 1, by))];
      final toP = comb(a + b, a);
      final fromP = roadBetween(a, b, w, h, blocked: blocked);
      final fromPAll = comb(w - a + h - b, w - a);
      final via = roadBetween(a, b, bx, by) * roadBetween(bx + 1, by, w, h);
      if (via == 0 || fromP == 0) continue;
      final v = toP * fromP;
      return _trig(
          numQ('가로 $w칸, 세로 $h칸인 바둑판 모양의 도로망에서 ${_spot('Q', bx, by)}와 그 오른쪽에 이웃한 지점을 잇는 도로가 공사 중이라 지날 수 없다. '
                  'A 지점에서 출발하여 ${_spot('P', a, b)}를 거쳐 B 지점까지 최단 거리로 가는 방법의 수는?', v,
              'A → P는 ${cT(a + b, a)} = $toP가지예요. P → B는 전체 ${cT(w - a + h - b, w - a)} = $fromPAll가지에서 막힌 도로를 지나는 $via가지를 빼 $fromP가지예요. $toP × $fromP = ${cyo('$v')}'),
              '조건이 둘이면 「반드시 지나는 점」으로 길을 두 토막으로 자르고, 막힌 도로가 어느 토막에 있는지 확인해 그 토막에서만 빼요.',
          figure: roadFigure(w, h, marks: [('P', a, b), ('Q', bx, by)], blocked: blocked));
    }
    final a = rnd(r, 1, w - 1), b = rnd(r, 0, h - 1);
    final c = rnd(r, 1, w - 1), d = rnd(r, 1, h);
    if (a == c && b == d) continue;
    final all = comb(w + h, w);
    final p = comb(a + b, a) * comb(w - a + h - b, w - a);
    final q = comb(c + d, c) * comb(w - c + h - d, w - c);
    final (lo, hi) = (a <= c && b <= d) ? ((a, b), (c, d)) : ((c, d), (a, b));
    final both = (lo.$1 <= hi.$1 && lo.$2 <= hi.$2) ? comb(lo.$1 + lo.$2, lo.$1) * comb(hi.$1 - lo.$1 + hi.$2 - lo.$2, hi.$1 - lo.$1) * comb(w - hi.$1 + h - hi.$2, w - hi.$1) : 0;
    final v = p + q - both;
    if (v == all) continue;
    return _trig(
        numQ('가로 $w칸, 세로 $h칸인 바둑판 모양의 도로망에서 ${_spot('P', a, b)}와 ${_spot('Q', c, d)}가 있다. '
                'A 지점에서 B 지점까지 최단 거리로 가는 방법 중 P와 Q 중 적어도 한 곳을 지나는 방법의 수는?', v,
            'P를 지나는 $p가지와 Q를 지나는 $q가지를 더하고, 둘 다 지나는 ${both == 0 ? '경우는 없어요(한 최단 경로로 두 점을 모두 지날 수 없어요)' : '$both가지를 한 번 빼요'}. '
            '$p + $q${both == 0 ? '' : ' − $both'} = ${cyo('$v')}'),
        '「적어도 한 곳」은 합집합의 원소 수예요. n(P ∪ Q) = n(P) + n(Q) − n(P ∩ Q)에서 n(P ∩ Q)는 두 점이 한 최단 경로 위에 놓일 수 있는지(오른쪽 위 방향인지)부터 확인해요.',
        figure: roadFigure(w, h, marks: [('P', a, b), ('Q', c, d)]));
  }
}

/// 풀이 비교: f(1) ≤ … ≤ f(m)인 함수의 개수 · 지나지 않는 경로.
ElemAdvancedItem _lv5Compare(Random r) {
  final variant = rnd(r, 0, 3);
  if (r.nextBool()) {
    while (true) {
      final m = rnd(r, 3, 5), n = rnd(r, m, 6);
      final v = hcomb(n, m);
      final w1 = powInt(n, m), w2 = comb(n, m);
      if (w1 == v || w2 == v) continue;
      final chain = [for (var j = 1; j <= m; j++) 'f($j)'].join(' ≤ ');
      final g1 = '풀이 1: Y의 원소 $n개 중에서 중복을 허락하여 $m개를 고르면 크기 순서대로 f(1), f(2), …에 대응시키는 방법이 하나뿐이므로 ${hT(n, m)} = ${cT(n + m - 1, m)} = $v이다.';
      final g2 = '풀이 2: 함숫값을 ○ $m개로, 값이 1씩 커지는 경계를 | ${n - 1}개로 나타내면 ○ $m개와 | ${n - 1}개를 나열하는 방법의 수와 같으므로 {${n + m - 1}!/$m!${n - 1 == 1 ? '' : '${n - 1}!'}} = $v이다.';
      final b1 = '풀이 1: ${cga(m <= 3 ? [for (var j = 1; j <= m; j++) 'f($j)'].join(', ') : 'f(1), f(2), …, f($m)')} 각각 $n가지씩이므로 ${piT(n, m)} = $w1이다.';
      final b2 = '풀이 2: Y의 원소 $n개 중에서 서로 다른 $m개를 고르면 크기 순서대로 대응시키는 방법이 하나뿐이므로 ${cT(n, m)} = $w2이다.';
      return _compare('집합 X = ${upTo(m)}에서 집합 Y = ${upTo(n)}로의 함수 f 중 ${ceul(chain)} 만족시키는 함수의 개수를', variant, (g1, g2), (b1, b2), [
        '풀이 1은 중복조합, 풀이 2는 같은 것이 있는 순열(○와 |)로 셌고, 두 식은 같은 값이에요. 답은 ${cyo('$v')}',
        '풀이 1은 옳아요. 풀이 2는 등호(≤)가 있어 같은 값을 여러 번 쓸 수 있는데 서로 다른 값만 골랐어요. 답은 ${cyo('$v')}',
        '풀이 1은 크기 순서 조건을 쓰지 않고 모든 함수를 셌어요. 풀이 2가 옳고 답은 ${cyo('$v')}',
        '풀이 1은 순서 조건을 무시했고, 풀이 2는 같은 값을 허락하지 않았어요. 답은 ${cyo('$v')}',
      ], '「f(1) ≤ f(2) ≤ …」는 순서가 이미 정해진 선택이라 「고르기만」 하면 돼요. 등호가 있으면 중복조합 ₙHₘ(= ○와 |의 나열), 등호가 없으면 조합 ₙCₘ이에요.');
    }
  }
  while (true) {
    final w = rnd(r, 3, 5), h = rnd(r, 2, 4);
    final a = rnd(r, 1, w - 1), b = rnd(r, 1, h - 1);
    final all = comb(w + h, w), toP = comb(a + b, a), fromP = comb(w - a + h - b, w - a);
    final v = all - toP * fromP;
    final w1 = all - toP, w2 = all - toP - fromP;
    if (w1 == v || w2 == v || w2 <= 0) continue;
    final g1 = '풀이 1: 전체 ${cT(w + h, w)} = $all가지에서 P를 지나는 $toP × $fromP = ${toP * fromP}가지를 빼면 $v이다.';
    final g2 = '풀이 2: A에서부터 교차점마다 왼쪽 교차점과 아래쪽 교차점에 적힌 수를 더해 적고, P에는 0을 적어 B까지 계산하면 $v이다.';
    final b1 = '풀이 1: 전체 $all가지에서 A에서 P까지 가는 $toP가지를 빼면 $w1이다.';
    final b2 = '풀이 2: 전체 $all가지에서 A → P의 $toP가지와 P → B의 $fromP가지를 모두 빼면 $w2이다.';
    return _compare('가로 $w칸, 세로 $h칸인 바둑판 모양의 도로망에서 ${_spot('P', a, b)}를 지나지 않고 A 지점에서 B 지점까지 최단 거리로 가는 방법의 수를', variant,
        (g1, g2), (b1, b2), [
      '풀이 1은 여사건, 풀이 2는 교차점마다 더해 적는 방법으로 셌어요. 둘 다 옳고 답은 ${cyo('$v')}',
      '풀이 1은 옳아요. 풀이 2는 P를 지나는 경로의 수를 곱이 아니라 합으로 셌어요. 답은 ${cyo('$v')}',
      '풀이 1은 P를 지나는 경로를 A → P만으로 셌어요. P 다음에 B까지 가는 방법을 곱해야 해요. 풀이 2가 옳고 답은 ${cyo('$v')}',
      '풀이 1은 P → B를 곱하지 않았고, 풀이 2는 곱 대신 합을 뺐어요. 답은 ${cyo('$v')}',
    ], '「지나는 경로의 수」는 늘 (앞 토막) × (뒤 토막)이에요. 지나지 않는 경로는 전체에서 그 곱을 빼거나, 교차점마다 수를 더해 적으면서 P에 0을 적어요.',
        figure: roadFigure(w, h, marks: [('P', a, b)]));
  }
}

/// X에서 X로의 함수의 개수 ㄱ·ㄴ·ㄷ(최상위).
ElemAdvancedItem _lv5Hap(Random r) {
  final n = rnd(r, 3, 5);
  final want = _target(r);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  HapStmt make(int kind, bool truth) {
    switch (kind) {
      case 0:
        final v = hcomb(n, n);
        final shown = truth ? v : comb(2 * n, n);
        final chain = [for (var j = 1; j <= n; j++) 'f($j)'].join(' ≤ ');
        return (text: '$chain인 f의 개수는 $shown이다.', truth: truth, why: 'X의 원소 $n개 중에서 중복을 허락하여 $n개를 고르는 ${hT(n, n)} = ${cT(2 * n - 1, n)} = ${cyo('$v')}');
      case 1:
        final v = comb(n, 2) * powInt(n, n - 2);
        final shown = truth ? v : perm(n, 2) * powInt(n, n - 2);
        return (text: 'f(1) < f(2)인 f의 개수는 $shown이다.', truth: truth,
            why: 'f(1), f(2)는 서로 다른 두 수를 고르면 순서가 정해져 ${cT(n, 2)}가지, 나머지는 ${pwT(n, n - 2)}가지라서 ${cyo('$v')}');
      case 2:
        final v = factorial(n);
        final shown = truth ? v : powInt(n, n) - factorial(n);
        return (text: '치역이 X인 f의 개수는 $shown이다.', truth: truth, why: '정의역과 공역의 원소 수가 같아 치역이 X이면 일대일대응이라 $n! = ${cyo('$v')}');
      default:
        final v = hcomb(n, n - 1);
        final shown = truth ? v : hcomb(n - 1, n - 1);
        final chain = [for (var j = 1; j <= n; j++) 'f($j)'].join(' ≤ ');
        return (text: '$chain이고 f(1) = 1인 f의 개수는 $shown이다.', truth: truth,
            why: 'f(1) = 1로 정해지면 나머지 ${n - 1}개는 1 이상 $n 이하에서 고르는 ${hT(n, n - 1)} = ${cyo('$v')}');
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
  return _hap('집합 X = ${upTo(n)}에서 X로의 함수 f에 대하여', stmts,
      '함수의 개수는 조건을 「순서가 정해진 선택(중복조합 · 조합)」과 「자유로운 선택(중복순열)」으로 나눠 곱해요. 치역 조건은 원소 수를 비교해 일대일대응인지 먼저 봐요.');
}

ElemAdvancedItem h3CombLv5(Random r, int i) => switch (i % 5) {
      0 => _lv5Func(r),
      1 => _lv5Hie(r),
      2 => _lv5Path(r),
      3 => _lv5Compare(r),
      _ => _lv5Hap(r),
    };

final ElemAdvancedLadder h3CombBaselineLadder = ElemAdvancedLadder(
  unitId: 'h3-comb',
  treeId: '고3-경우-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '여러 순열 ㄱ·ㄴ·ㄷ · 조건 있는 원순열 · 풀이 비교(고르는 쪽 · 원순열의 나눗셈)',
      summary: '원순열 · 중복순열 · 같은 것이 있는 순열을 ㄱ·ㄴ·ㄷ으로 가리고, 이웃 · 교대 · 사이에 한 명 조건이 겹친 원순열을 세고, 편지와 우체통 · 원탁을 센 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 원순열 · 중복순열 · 같은 것이 있는 순열', '조건 있는 원순열', '풀이 1 vs 풀이 2 고르는 쪽 · 원순열의 나눗셈'],
      seconds: 80,
      gen: h3CombLv2,
      guideSource: h3CombGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '중복조합 · 최단 경로 ㄱ·ㄴ·ㄷ · 조건 있는 정수해 · 풀이 비교(양의 정수해)',
      summary: '중복조합과 최단 경로를 ㄱ·ㄴ·ㄷ으로 판단하고, 하한 · 짝수 조건이 있는 정수해를 세고, 양의 정수해를 센 두 풀이(1씩 나눠 주기 vs 칸막이)를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 중복조합 · 최단 경로', '조건 있는 정수해', '풀이 1 vs 풀이 2 양의 정수해'],
      seconds: 100,
      gen: h3CombLv3,
      guideSource: h3CombGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '이항정리 ㄱ·ㄴ·ㄷ · 곱의 전개식의 계수 · 풀이 비교(상수항)',
      summary: '계수 · 이항계수의 합 · 파스칼의 삼각형을 ㄱ·ㄴ·ㄷ으로 판단하고, 두 식의 곱과 분수가 든 식의 계수를 구하고, 상수항을 구한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 이항정리 · 파스칼의 삼각형', '곱의 전개식 · (x² + {a/x})ⁿ의 계수', '풀이 1 vs 풀이 2 상수항'],
      seconds: 120,
      gen: h3CombLv4,
      guideSource: h3CombGuideLv4,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.challenge,
      title: '조건을 만족시키는 함수 · 중복조합과 포함배제 · 조건이 있는 최단 경로 · 풀이 비교',
      summary: '수능 · 모의고사 28 · 29 · 30번 수준이에요. 조건 (가) · (나)를 만족시키는 함수의 개수, 상한이 있는 정수해(포함배제), 지나는 점과 막힌 도로가 함께 있는 최단 경로를 세고, '
          '같은 문제를 다른 방법으로 센 두 풀이를 비교해요.',
      typeTitles: const ['조건 (가) · (나)를 만족시키는 함수의 개수', '중복조합 + 여사건 · 포함배제', '조건이 있는 최단 경로', '풀이 1 vs 풀이 2 두 가지 방법으로 세기', 'ㄱ·ㄴ·ㄷ X에서 X로의 함수의 개수'],
      seconds: 150,
      gen: h3CombLv5,
      guideSource: h3CombGuideLv5,
    ),
  ],
);

ElemAdvancedStep _appendH3Hard(ElemAdvancedStep step, String title, ElemAdvancedItem Function(Random) extra) => ElemAdvancedStep(
  level: step.level, title: step.title, summary: step.summary,
  typeTitles: [...step.typeTitles, title], seconds: step.seconds,
  guideSource: step.guideSource, displayDifficulty: step.displayDifficulty,
  directTypeReview: step.directTypeReview,
  gen: (r, i) => i % 4 == 3 ? extra(r) : step.gen(r, i % 4),
);

// 02-13은 Lv 2 슬롯 4로 이동한다. 기존 Lv 2 슬롯 0~3의 생성 결과는 유지한다.
ElemAdvancedStep _appendH3Comb13(ElemAdvancedStep s) => ElemAdvancedStep(
  level: s.level, title: s.title, summary: s.summary,
  typeTitles: [...s.typeTitles, '같은 것이 있는 순열과 포함배제'],
  seconds: s.seconds, guideSource: s.guideSource,
  displayDifficulty: s.displayDifficulty, directTypeReview: s.directTypeReview,
  gen: (r, i) {
    final k = i % 5;
    return k == 4 ? h3CombHardGenLv3(r) : s.gen(r, k);
  },
);

final ElemAdvancedLadder h3CombLadder = ElemAdvancedLadder(
  unitId: h3CombBaselineLadder.unitId,
  treeId: h3CombBaselineLadder.treeId,
  branches: h3CombBaselineLadder.branches,
  steps: [
    _appendH3Comb13(_appendH3Hard(h3CombBaselineLadder.steps[0], '원순열 블록 묶기와 간격 삽입', h3CombHardGenLv2)),
    h3CombBaselineLadder.steps[1],
    ...h3CombBaselineLadder.steps.skip(2),
  ],
);