/// 중2 「유리수와 순환소수」(대단원 `m2-rational`, 저장 기준 `중2-순환-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 유한소수가 되는 조건, 순환소수를 분수로, 먼 자리의 숫자, 〈보기〉(유리수와 소수), 풀이 비교(순환소수 → 분수).
/// - Lv 3 심화: 유한소수가 되는 분자의 개수, 곱해서 자연수가 되는 수, 자리 숫자의 합, 〈보기〉(순환마디 · 분수), 풀이 비교(자리 숫자의 합).
/// - Lv 4 최상위: 두 분수가 동시에 유한소수, 순환소수의 합 · 차, 분수의 먼 자리 숫자, 〈보기〉(배수 조건), 풀이 비교(최소공배수).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_rational_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

const List<int> _odd = [3, 7, 9, 11, 13, 21, 33];
const List<int> _repDen = [3, 6, 7, 9, 11, 12, 15, 18, 22, 24, 27, 30, 33, 36, 37, 44, 45, 55, 60, 66, 74, 75, 90, 99, 111, 135, 148, 165, 180, 198, 222, 270, 333, 370, 495];

/// 2와 5만으로 된 수 × 홀수 인수.
int _den(Random r, int m) => m * pick<int>(r, const [2, 4, 5, 8, 10, 20, 25, 40, 50]);

/// 순환소수 하나: (분자, 분모, 정수 부분, 앞부분, 마디). 마디 3자리 이하, 앞부분 2자리 이하.
(int, int, int, String, String) _rep(Random r, {bool needHead = false, bool proper = true}) {
  return retry(() {
    final d = pick(r, _repDen);
    final n = proper ? rnd(r, 1, d - 1) : rnd(r, d + 1, 3 * d);
    final p = m2RepParts(n, d);
    if (p == null) return (0, 0, 0, '', '');
    return (n, d, p.$1, p.$2, p.$3);
  }, ((int, int, int, String, String) v) => v.$2 > 0 && v.$5.length <= 3 && v.$4.length <= 2 && (!needHead || v.$4.isNotEmpty));
}

String _repWhy(int whole, String head, String block) {
  final h = head.length, b = block.length;
  final all = int.parse('$whole$head$block'), front = int.parse('$whole$head');
  final den = '${'9' * b}${'0' * h}';
  final v = m2RepValue(whole, head, block);
  return '분모는 순환마디 숫자 수만큼 9, 순환하지 않는 소수 부분 숫자 수만큼 0을 써서 ${yo(den)}. 분자는 $all − $front = ${yo(all - front)}. 그래서 ${all - front} ÷ $den = ${yo(qs(v))}.';
}

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Finite(Random r) {
  final m = pick(r, _odd), d = _den(r, m);
  if (r.nextBool()) {
    final n = retry(() => rnd(r, 1, d - 1), (int v) => gcd(v, d) == 1);
    return m1Num('${fr(n, d)} × A가 유한소수가 되도록 하는 가장 작은 자연수 A의 값은?', m,
        trig('${fr(n, d)}의 분모 ${m1Eul(d)} 소인수분해하면 2와 5 말고 ${m1I(m)} 남아요. 이 인수를 없애려면 A는 $m의 배수여야 해서 가장 작은 값은 ${yo(m)}.',
            '기약분수의 분모에서 2와 5가 아닌 인수를 찾아 지워요.', '유한소수는 분모가 10의 거듭제곱인 분수로 바꿀 수 있는 수라서, 기약분수의 분모에 2와 5만 남아야 해요.'));
  }
  final ans = ((10 + m - 1) ~/ m) * m;
  return m1Num('{A/$d}를 유한소수로 나타낼 수 있도록 하는 두 자리 자연수 A 중 가장 작은 수는?', ans,
      trig('$d = (2와 5만의 곱) × ${m2Raseo(m)} A는 $m의 배수여야 해요. 두 자리 수 중 가장 작은 $m의 배수는 ${yo(ans)}.', '분자가 분모의 「2와 5가 아닌 인수」를 지워 줘야 유한소수가 돼요.', '분모에 2와 5가 아닌 인수가 있으면 분자가 그 인수의 배수여야 약분으로 사라져요.'));
}

ElemAdvancedItem _lv2ToFrac(Random r) {
  final (_, _, w, h, b) = _rep(r);
  final v = m2RepValue(w, h, b);
  final x = m2Dotted(w, h, b);
  return m1Num('순환소수 ${m1Eul(x)} 기약분수로 나타낼 때, 분모와 분자의 합은?', v.$1 + v.$2,
      trig('${_repWhy(w, h, b)} 분모와 분자의 합은 ${v.$2} + ${v.$1} = ${yo(v.$1 + v.$2)}.', '순환소수 → 분수는 「(전체 − 순환하지 않는 부분) ÷ (9…90…0)」이에요.', '순환소수를 x로 두고 10의 거듭제곱을 곱해 빼면 순환하는 꼬리가 지워져서, 분모가 9와 0으로 이루어진 분수가 나와요.'));
}

ElemAdvancedItem _lv2Digit(Random r) {
  final (_, _, w, h, b) = retry(() => _rep(r), ((int, int, int, String, String) v) => v.$5.length >= 2);
  final k = rnd(r, 20, 100);
  final ans = m2DigitAt(h, b, k);
  final x = m2Dotted(w, h, b);
  final pos = (k - h.length - 1) % b.length + 1;
  final rem = (k - h.length) % b.length;
  final skip = h.isEmpty ? '' : '순환하지 않는 앞의 ${h.length}자리를 빼면 ${k - h.length}번째 마디 숫자를 찾으면 돼요. ';
  return m1Num('순환소수 $x에서 소수점 아래 $k번째 자리의 숫자는?', ans,
      trig('$skip순환마디 ${m1Eun(b)} ${b.length}자리씩 되풀이돼요. ${k - h.length} ÷ ${b.length}의 나머지는 ${yo(rem)}. 그래서 마디의 $pos번째 숫자인 ${yo(ans)}.',
          '순환마디의 길이로 나눈 나머지가 몇 번째 숫자인지 알려 줘요. 나누어떨어지면 마디의 마지막 숫자예요.', '마디가 같은 순서로 반복되니 자리 번호를 마디 길이로 나눈 나머지가 마디 안의 위치예요.'));
}

const List<(String, String)> _rT = [
  ('모든 순환소수는 유리수이다.', '순환소수는 항상 분수로 나타낼 수 있어서 유리수예요.'),
  ('모든 유한소수는 유리수이다.', '유한소수는 분모가 10의 거듭제곱인 분수로 나타낼 수 있어요.'),
  ('0.\\dot{9}는 1과 같다.', '0.\\dot{9}를 분수로 고치면 9 ÷ 9 = 1이에요.'),
  ('기약분수의 분모의 소인수가 2나 5뿐이면 유한소수로 나타낼 수 있다.', '분모를 10의 거듭제곱으로 만들 수 있어서 유한소수가 돼요.'),
];
const List<(String, String)> _rF = [
  ('모든 무한소수는 유리수이다.', '순환하지 않는 무한소수는 유리수가 아니에요.'),
  ('정수가 아닌 유리수는 모두 유한소수로 나타낼 수 있다.', '{1/3} = 0.\\dot{3}처럼 순환소수가 되는 유리수도 있어요.'),
  ('분모에 3이 있는 분수는 항상 순환소수가 된다.', '3 ÷ 6 = {1/2} = 0.5처럼 약분하면 3이 사라질 수 있어요.'),
  ('순환소수 중에는 유리수가 아닌 것도 있다.', '순환소수는 모두 분수로 나타낼 수 있어 유리수예요.'),
];

ElemAdvancedItem _lv2Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) {
      final e = pick(r, t ? _rT : _rF);
      return (text: e.$1, truth: t, why: e.$2);
    },
    (t) {
      final (n, d) = retry(() {
        final d = rnd(r, 6, 120);
        return (retry(() => rnd(r, 1, d - 1), (int v) => gcd(v, d) == 1), d);
      }, ((int, int) v) => m2Finite(v.$1, v.$2) == t);
      return (text: '${m1Eun(fr(n, d))} 유한소수로 나타낼 수 있다.', truth: t,
          why: t ? '분모 ${m1I(d)} 2와 5만의 곱이라 유한소수가 돼요.' : '분모 $d에 2와 5가 아닌 인수 ${m1I(m2Non25(d))} 있어 순환소수가 돼요.');
    },
    (t) {
      final (_, _, w, h, b) = _rep(r);
      final v = m2RepValue(w, h, b);
      final shown = t ? v : retry(() => simp(v.$1 + pick<int>(r, const [-2, -1, 1, 2]), v.$2), (Q q) => q.$1 > 0 && !qeq(q, v));
      return (text: '${m2Dotted(w, h, b)} = ${qs(shown)}이다.', truth: t, why: '${m2Dotted(w, h, b)} = ${yo(qs(v))}.');
    },
  ];
  return m1Hap('유리수와 소수에 대하여', m1HapStmts(r, makers), '순환소수는 모두 유리수이고, 유한소수 판정은 반드시 기약분수로 고친 뒤에 해요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final (_, _, w, h, b) = retry(() => _rep(r, needHead: true), ((int, int, int, String, String) v) {
    final good = m2RepValue(v.$3, v.$4, v.$5);
    final badQ = simp(int.parse('${v.$3}${v.$4}${v.$5}') - int.parse('${v.$3}${v.$4}'), int.parse('9' * v.$5.length));
    return !qeq(good, badQ);
  });
  final x = m2Dotted(w, h, b);
  final v = m2RepValue(w, h, b);
  final all = int.parse('$w$h$b'), front = int.parse('$w$h');
  final den = int.parse('${'9' * b.length}${'0' * h.length}');
  final badQ = simp(all - front, int.parse('9' * b.length));
  final p1 = ipow(10, h.length + b.length), p2 = ipow(10, h.length);
  final good1 = 'x = ${m1Ro(x)} 놓으면 ${p1}x − ${p2}x = $all − $front이므로 ${den}x = ${all - front}, x = ${qs(v)}이다. 따라서 답은 ${qs(v)}이다.';
  final good2 = '(전체 숫자 − 순환하지 않는 부분) ÷ (9를 ${b.length}개, 0을 ${h.length}개 쓴 수)이므로 ($all − $front) ÷ $den = ${qs(v)}이다. 따라서 답은 ${qs(v)}이다.';
  final bad = '순환마디가 ${b.length}자리이므로 분모를 ${'9' * b.length}로 하여 ($all − $front) ÷ ${'9' * b.length} = ${qs(badQ)}이다. 따라서 답은 ${qs(badQ)}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('순환소수 ${m1Eul(x)} 기약분수로 나타내면?', sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, qs(v),
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(qs(v))}.' : '순환하지 않는 부분이 ${h.length}자리 있으면 분모 뒤에 0을 ${h.length}개 붙여야 해요. 바른 답은 ${yo(qs(v))}.',
          '분모의 9는 순환마디 숫자 수, 0은 순환하지 않는 소수 부분 숫자 수예요.', '마디 수만큼 곱해서 빼면 9가, 순환하지 않는 부분만큼 자리를 옮기면 0이 생겨서 분모가 그렇게 정해져요.'));
}

ElemAdvancedItem m2RationalLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Finite(r),
      1 => _lv2ToFrac(r),
      2 => _lv2Digit(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Count(Random r) {
  final m = pick(r, _odd), d = _den(r, m), n = pick<int>(r, const [50, 60, 80, 100, 150, 200]);
  final ans = n ~/ m;
  return m1Num('1부터 $n까지의 자연수 A 중 {A/$d}를 유한소수로 나타낼 수 있는 A의 개수는?', ans,
      trig('$d = (2와 5만의 곱) × ${m2Raseo(m)} A가 $m의 배수일 때만 유한소수가 돼요. 1부터 $n까지 $m의 배수는 $n ÷ $m의 몫인 $ans개예요.', '분자가 「2와 5가 아닌 인수」의 배수인지 세면 돼요.', '분자가 방해 인수의 배수일 때만 약분되어 분모에 2와 5만 남으니, 그 배수의 개수를 세면 돼요.'));
}

ElemAdvancedItem _lv3Natural(Random r) {
  final (_, _, w, h, b) = retry(() => _rep(r), ((int, int, int, String, String) v) => m2RepValue(v.$3, v.$4, v.$5).$2 > 2);
  final v = m2RepValue(w, h, b);
  final x = m2Dotted(w, h, b);
  return m1Num('순환소수 $x에 자연수 N을 곱한 값이 자연수가 되도록 하는 가장 작은 N의 값은?', v.$2,
      trig('$x = ${yo(qs(v))}. 기약분수에 곱해 자연수가 되려면 N은 분모 ${v.$2}의 배수여야 해서 가장 작은 N은 ${yo(v.$2)}.', '먼저 기약분수로 고치면 분모가 답이에요.', '기약분수 {b/a}에 곱해서 자연수가 되려면 분모 a를 지워야 해서 a의 배수를 곱해야 하고, 가장 작은 수는 a예요.'));
}

ElemAdvancedItem _lv3DigitSum(Random r) {
  final (_, _, w, h, b) = retry(() => _rep(r), ((int, int, int, String, String) v) => v.$5.length >= 2);
  final k = rnd(r, 15, 60);
  var s = 0;
  for (var j = 1; j <= k; j++) {
    s += m2DigitAt(h, b, j);
  }
  final x = m2Dotted(w, h, b);
  final rest = k - h.length, q = rest ~/ b.length, rr = rest % b.length;
  final bs = b.split('').fold<int>(0, (a, c) => a + int.parse(c));
  final hs = h.split('').fold<int>(0, (a, c) => a + int.parse(c));
  return m1Num('순환소수 $x의 소수점 아래 첫째 자리부터 $k번째 자리까지의 숫자를 모두 더한 값은?', s,
      trig('${h.isEmpty ? '' : '앞부분 숫자의 합은 ${yo(hs)}. 나머지 '}$rest자리에서는 숫자 합이 $bs인 순환마디 한 묶음이 $q번 되풀이되고 $rr자리가 남아요. 모두 더하면 ${yo(s)}.',
          '순환마디 한 묶음의 합을 먼저 구하고, 묶음 수와 남은 자리를 따로 더해요.', '마디가 반복되니 마디 하나의 합에 묶음 수를 곱하고 남는 자리를 더하면 다 쓰지 않아도 합이 나와요.'));
}

ElemAdvancedItem _lv3Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) {
      final (n, d, w, h, b) = _rep(r);
      final (sn, sd) = simp(n, d);
      final shownB = t ? b : retry(() => '${b.substring(1)}${b[0]}${b.length == 1 ? '${(int.parse(b) + 1) % 10}' : ''}', (String s) => s != b);
      return (text: '${m1Eul(fr(sn, sd))} 소수로 나타내면 순환마디는 $shownB이다.', truth: t,
          why: '${fr(sn, sd)} = ${m2Dotted(w, h, b)}이므로 순환마디는 ${yo(b)}.');
    },
    (t) {
      final (_, _, w, h, b) = retry(() => _rep(r), ((int, int, int, String, String) v) => v.$5.length >= 2);
      final k = rnd(r, 10, 50), v = m2DigitAt(h, b, k);
      final shown = t ? v : (v + rnd(r, 1, 9)) % 10;
      return (text: '${m2Dotted(w, h, b)}의 소수점 아래 $k번째 자리의 숫자는 $shown이다.', truth: t, why: '순환마디로 나눈 나머지를 보면 $k번째 숫자는 ${yo(v)}.');
    },
    (t) {
      final (_, _, w, h, b) = _rep(r, needHead: true);
      final v = m2RepValue(w, h, b);
      final shown = t ? v : retry(() => simp(v.$1 + pick<int>(r, const [-1, 1, 2]), v.$2), (Q q) => q.$1 > 0 && !qeq(q, v));
      return (text: '${m2Dotted(w, h, b)} = ${qs(shown)}이다.', truth: t, why: '${m2Dotted(w, h, b)} = ${yo(qs(v))}.');
    },
  ];
  return m1Hap('순환소수에 대하여', m1HapStmts(r, makers), '순환마디는 가장 짧게, 가장 앞에서부터 잡아요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final (_, _, w, h, b) = retry(() => _rep(r, needHead: true), ((int, int, int, String, String) v) => v.$5.length >= 2 && v.$4.length == 1);
  final k = rnd(r, 15, 40);
  var s = 0, bad = 0;
  for (var j = 1; j <= k; j++) {
    s += m2DigitAt(h, b, j);
    bad += int.parse(b[(j - 1) % b.length]);
  }
  if (s == bad) return _lv3Compare(r);
  final x = m2Dotted(w, h, b);
  final good1 = '첫째 자리 ${m1Eul(h)} 따로 두고, 둘째 자리부터 ${k - 1}자리에 순환마디 ${m1Eul(b)} 되풀이해 더하면 $s이다. 따라서 답은 $s이다.';
  final good2 = '소수점 아래 숫자를 차례로 $h, ${[for (var j = 2; j <= 2 + b.length; j++) m2DigitAt(h, b, j)].join(', ')}, …로 늘어놓고 $k번째까지 더하면 $s이다. 따라서 답은 $s이다.';
  final badS = '순환마디 ${m1Eul(b)} 첫째 자리부터 되풀이한다고 보고 $k자리까지 더하면 $bad이다. 따라서 답은 $bad이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('순환소수 $x의 소수점 아래 첫째 자리부터 $k번째 자리까지의 숫자를 모두 더한 값은?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, '$s',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(s)}.' : '순환마디는 둘째 자리부터 시작해요. 첫째 자리 ${m1Eun(h)} 한 번만 나와요. 바른 답은 ${yo(s)}.', '점이 찍힌 곳부터가 순환마디예요.', '순환마디는 반복되는 부분이라, 점이 찍히지 않은 앞부분은 한 번만 나와요.'));
}

ElemAdvancedItem m2RationalLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Count(r),
      1 => _lv3Natural(r),
      2 => _lv3DigitSum(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Both(Random r) {
  final m1 = pick(r, _odd), m2 = retry(() => pick(r, _odd), (int v) => v != m1);
  final d1 = _den(r, m1), d2 = retry(() => _den(r, m2), (int v) => v != d1);
  final ans = lcm(m1, m2);
  return m1Num('두 분수 {A/$d1}, {A/$d2}를 모두 유한소수로 나타낼 수 있게 하는 가장 작은 자연수 A의 값은?', ans,
      trig('$d1에서는 A가 ${m1Eul(m1)} 지우고, $d2에서는 ${m1Eul(m2)} 지워야 해요. 그래서 A는 ${m1Wa(m1)} $m2의 공배수이고 가장 작은 값은 최소공배수 ${yo(ans)}.',
          '두 분모의 「2와 5가 아닌 인수」를 모두 지우려면 최소공배수가 필요해요.', '두 분모의 방해 인수를 동시에 지워야 하니 두 배수 조건을 모두 만족하는 공배수, 그중 가장 작은 최소공배수가 필요해요.'));
}

ElemAdvancedItem _lv4SumDiff(Random r) {
  final (a, b) = retry(() => (rnd(r, 1, 9), rnd(r, 0, 9)), ((int, int) v) => v.$1 != v.$2 && v.$2 != 0 && (v.$1 + v.$2) % 9 != 0);
  final x = m2Dotted(0, '', '$a$b'), y = m2Dotted(0, '', '$b$a');
  if (r.nextBool()) {
    final v = simp(a + b, 9);
    return m2QChoice(r, '$x + $y의 값은?', v, [simp(a + b, 99), simp(11 * (a + b), 90), simp(a + b + 1, 9)],
        trig('$x = ${qs(simp(10 * a + b, 99))}, $y = ${qs(simp(10 * b + a, 99))}이므로 합은 (${10 * a + b} + ${10 * b + a}) ÷ 99 = ${11 * (a + b)} ÷ 99 = ${yo(qs(v))}.',
            '두 자리 마디를 뒤집어 더하면 11(a + b) ÷ 99 = (a + b) ÷ 9가 돼요.', '0.\\dot{ab} = {(10a + b)/99}라서 뒤집은 두 수를 더하면 분자가 11(a + b)가 되어 99와 11로 약분돼요.'));
  }
  final (p, q) = a > b ? (a, b) : (b, a);
  final xx = m2Dotted(0, '', '$p$q'), yy = m2Dotted(0, '', '$q$p');
  final v = simp(p - q, 11);
  return m2QChoice(r, '$xx − $yy의 값은?', v, [simp(p - q, 9), simp(p - q, 99), simp(9 * (p - q), 90), simp(p - q + 1, 11)],
      trig('$xx − $yy = (${10 * p + q} − ${10 * q + p}) ÷ 99 = ${9 * (p - q)} ÷ 99 = ${yo(qs(v))}.', '두 자리 마디를 뒤집어 빼면 9(a − b) ÷ 99 = (a − b) ÷ 11이 돼요.', '뒤집은 두 두 자리 수의 차는 9(a − b)라서 분모 99와 9로 약분되어 (a − b) ÷ 11이 돼요.'));
}

ElemAdvancedItem _lv4FarDigit(Random r) {
  final (n, d, w, h, b) = retry(() => _rep(r, needHead: true), ((int, int, int, String, String) v) => v.$5.length >= 2 && gcd(v.$1, v.$2) == 1);
  final k = rnd(r, 50, 200);
  final ans = m2DigitAt(h, b, k);
  final pos = (k - h.length - 1) % b.length + 1;
  return m1Num('${m1Eul(fr(n, d))} 소수로 나타낼 때, 소수점 아래 $k번째 자리의 숫자는?', ans,
      trig('${fr(n, d)} = ${yo(m2Dotted(w, h, b))}. 앞의 ${h.length}자리를 빼면 ${k - h.length}번째 마디 숫자를 찾으면 되고, ${k - h.length} ÷ ${b.length}의 나머지로 보면 마디의 $pos번째 숫자인 ${yo(ans)}.',
          '분수는 먼저 나누어 순환마디와 앞부분을 확인한 뒤, 앞부분 길이를 빼고 마디 길이로 나눠요.', '분모에 2나 5가 섞이면 순환하지 않는 앞부분이 생겨서, 그 자리 수를 먼저 빼고 마디 길이로 나눠야 위치가 맞아요.'));
}

ElemAdvancedItem _lv4Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) {
      final m = pick(r, const [3, 7, 9, 21, 33, 63]), dd = _den(r, m);
      final k = t ? m * pick<int>(r, const [1, 2, 3]) : retry(() => rnd(r, 2, 40), (int v) => v % m != 0);
      return (text: '자연수 A가 $k의 배수이면 {A/$dd}는 항상 유한소수로 나타낼 수 있다.', truth: t,
          why: t ? '$dd = (2와 5만의 곱) × $m이고 $k의 배수는 모두 $m의 배수이므로 늘 유한소수예요.' : 'A = $k도 $k의 배수지만 $m의 배수가 아니어서 분모에 2와 5가 아닌 인수가 남아요.');
    },
    (t) {
      final m = pick(r, _odd), dd = _den(r, m);
      final n = retry(() => rnd(r, 1, 3 * dd), (int v) => gcd(v, dd) == 1 || v % m == 0);
      final real = m2Finite(n, dd);
      if (real != t) return (text: '', truth: !t, why: '');
      final (sn, sd) = simp(n, dd);
      return (text: '${m1Eun(fr(sn, sd))} 유한소수로 나타낼 수 있다.', truth: t,
          why: t ? '기약분수의 분모 ${m1I(sd)} 2와 5만의 곱이에요.' : '기약분수의 분모 $sd에 ${m1I(m2Non25(sd))} 남아요.');
    },
    (t) {
      final (a, b) = retry(() => (rnd(r, 1, 9), rnd(r, 1, 9)), ((int, int) v) => v.$1 != v.$2 && (v.$1 + v.$2) % 9 != 0);
      final v = simp(a + b, 9);
      final shown = t ? v : simp(a + b, 99);
      return (text: '${m2Dotted(0, '', '$a$b')} + ${m2Dotted(0, '', '$b$a')} = ${qs(shown)}이다.', truth: t, why: '두 수의 합은 ${11 * (a + b)} ÷ 99 = ${yo(qs(v))}.');
    },
  ];
  HapStmt safe(HapStmt Function(bool) f, bool t) => retry(() => f(t), (HapStmt s) => s.text.isNotEmpty && s.truth == t);
  return m1Hap('유리수와 소수에 대하여', m1HapStmts(r, [for (final f in makers) (bool t) => safe(f, t)]), '분모의 「2와 5가 아닌 인수」가 남는지 끝까지 확인해요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final (m1, m2) = pick(r, const [(9, 21), (21, 33), (9, 33), (21, 63), (33, 99), (3, 9), (7, 21), (11, 33), (63, 9)]);
  final d1 = _den(r, m1), d2 = retry(() => _den(r, m2), (int v) => v != d1);
  final ans = lcm(m1, m2), bad = m1 * m2;
  final good1 = '$d1의 2와 5가 아닌 인수는 $m1, $d2의 2와 5가 아닌 인수는 $m2이므로 A는 두 수의 최소공배수인 $ans의 배수이다. 따라서 답은 $ans이다.';
  final good2 = 'A는 $m1의 배수이면서 $m2의 배수여야 하므로 공배수 중 가장 작은 ${m1Eul(ans)} 찾는다. 따라서 답은 $ans이다.';
  final badS = 'A는 ${m1Wa(m1)} ${m1Eul(m2)} 모두 지워야 하므로 $m1 × $m2 = ${m1Eul(bad)} 곱한다. 따라서 답은 $bad이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('두 분수 {A/$d1}, {A/$d2}를 모두 유한소수로 나타낼 수 있게 하는 가장 작은 자연수 A의 값은?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, '$ans',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(ans)}.' : '${m1Wa(m1)} $m2에 공통인 인수가 있어서 곱이 아니라 최소공배수면 충분해요. 바른 답은 ${yo(ans)}.',
          '「모두 ~의 배수」는 최소공배수예요.', '두 조건을 모두 만족하는 수는 공배수이고, 가장 작은 것은 최소공배수예요.'));
}

ElemAdvancedItem m2RationalLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Both(r),
      1 => _lv4SumDiff(r),
      2 => _lv4FarDigit(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m2RationalLadder = ElemAdvancedLadder(
  unitId: 'm2-rational',
  treeId: '중2-순환-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '유한소수의 조건 · 순환소수를 분수로 · 먼 자리의 숫자',
      summary: '유한소수가 되는 분모의 조건을 쓰고, 순환소수를 기약분수로 고치고, 순환마디로 먼 자리의 숫자를 찾아요.',
      typeTitles: const ['유한소수가 되는 조건', '순환소수를 분수로', '먼 자리의 숫자', '〈보기〉 유리수와 소수', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m2RationalLv2,
      guideSource: m2RationalGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '유한소수가 되는 분자 · 곱해서 자연수 · 자리 숫자의 합',
      summary: '유한소수가 되는 분자의 개수를 세고, 순환소수에 곱해 자연수가 되는 수를 찾고, 여러 자리 숫자의 합을 묶음으로 구해요.',
      typeTitles: const ['유한소수가 되는 분자의 개수', '곱해서 자연수가 되는 수', '자리 숫자의 합', '〈보기〉 순환마디와 분수', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m2RationalLv3,
      guideSource: m2RationalGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '동시에 유한소수 · 순환소수의 합과 차 · 분수의 먼 자리',
      summary: '두 분수가 동시에 유한소수가 되는 조건을 최소공배수로 찾고, 순환소수의 합 · 차를 분수로 계산하고, 분수의 먼 자리 숫자를 구해요.',
      typeTitles: const ['동시에 유한소수', '순환소수의 합과 차', '분수의 먼 자리 숫자', '〈보기〉 배수 조건', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m2RationalLv4,
      guideSource: m2RationalGuideLv4,
    ),
  ],
);
