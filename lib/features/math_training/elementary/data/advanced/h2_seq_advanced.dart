/// 고2 「수열」 심화 사다리 Lv 2~5.
///
/// - Lv 2 응용: 등차수열 · 등비수열 ㄱ·ㄴ·ㄷ, 세 수가 등차 · 등비수열을 이룰 조건, 「풀이 1 vs 풀이 2」 Sₙ에서 a₁을 따로 구하기.
/// - Lv 3 심화 Lv1: ∑ 계산 ㄱ·ㄴ·ㄷ, Sₙ에서 구한 등차수열의 부분분수 합, 「풀이 1 vs 풀이 2」 아래끝이 1이 아닌 ∑.
/// - Lv 4 심화 Lv2: 주기가 있는 관계식 ㄱ·ㄴ·ㄷ, 크기에 따라 나뉜 관계식의 합, 「풀이 1 vs 풀이 2」 차가 주어진 관계식의 위끝.
/// - Lv 5 최상위(모의 15 · 21 · 22번): 조건에 따라 나뉜 관계식 거꾸로 따라가기(가능한 a₁의 합), 절댓값이 같은 두 항이 있는 등차수열의 Sₙ · |aₙ|,
///   크기에 따라 나뉜 관계식 ㄱ·ㄴ·ㄷ, 「풀이 1 vs 풀이 2」 절댓값의 합(부호가 바뀌는 곳에서 나누기).
///
/// 풀이 비교 문항은 두 풀이를 나란히 보여 주고, 왜 한 풀이가 더 빠르거나 안전한지 「발상 트리거」 한 줄로 정리한다.
library;

import 'dart:math';

import 'h2_seq_hard_addon.dart';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_seq_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_seq_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

ElemAdvancedItem _item(ElemProblem p) => ElemAdvancedItem(p);

/// 목표 참 · 거짓 조합.
List<bool> _target(Random r) => pick(r, kHapTargets);

const List<String> _cmpChoices = [
  '풀이 1만 옳다.',
  '풀이 2만 옳다.',
  '두 풀이 모두 옳다.',
  '두 풀이 모두 옳지 않다.',
];

/// 합답형 문항에 발상 트리거를 붙인다.
ElemAdvancedItem _hap(String lead, List<HapStmt> stmts, String trigger) {
  final p = hapQ(lead, stmts);
  return _item(ElemProblem(prompt: p.prompt, answer: p.answer, choices: p.choices, figure: p.figure, explanation: '${p.explanation}\n발상 트리거: $trigger'));
}

/// 풀이 비교 문항: variant 0 둘 다 옳음, 1 풀이 1만, 2 풀이 2만, 3 둘 다 틀림.
ElemAdvancedItem _compare(String lead, int variant, (String, String) good, (String, String) bad, List<String> whys, String trigger) {
  final (g1, g2) = good;
  final (b1, b2) = bad;
  final (s1, s2) = switch (variant) { 0 => (g1, g2), 1 => (g1, b2), 2 => (b1, g2), _ => (b1, b2) };
  final answer = switch (variant) { 0 => _cmpChoices[2], 1 => _cmpChoices[0], 2 => _cmpChoices[1], _ => _cmpChoices[3] };
  return _item(h1Fixed('$lead 두 학생이 다음과 같이 구하였다.\n$s1\n$s2\n두 풀이에 대한 설명으로 옳은 것은?', answer, _cmpChoices, '${whys[variant]}\n발상 트리거: $trigger'));
}

String _plus(int v) => v < 0 ? ' − ${-v}' : ' + $v';

int _sumOf(Iterable<int> xs) => xs.fold(0, (a, b) => a + b);

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Hap(Random r) {
  while (true) {
    final want = _target(r);
    final kinds = ([0, 1, 2, 3, 4]..shuffle(r)).take(3).toList();
    HapStmt make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final a = rnd(r, -8, 12), d = nz(r, -4, 5);
          final m = rnd(r, 4, 8), off = rnd(r, 1, 3);
          final v = 2 * arTerm(a, d, m);
          final shown = truth ? v : v + d;
          return (text: '첫째항이 ${numText(a)}, 공차가 ${numText(d)}인 등차수열 {aₙ}에서 ${tm(m - off)} + ${tm(m + off)} = ${numText(shown)}이다.', truth: truth,
              why: '${tm(m - off)} + ${tm(m + off)} = 2${tm(m)} = 2 × ${par(arTerm(a, d, m))} = ${qyo(numText(v))}');
        case 1:
          final a = pick(r, const [1, 2, 3]), q = pick(r, const [2, -2, 3]);
          final p = rnd(r, 1, 3), s = rnd(r, 2, 4);
          final v = geTerm(a, q, p) * geTerm(a, q, s);
          final shown = truth ? v : geTerm(a, q, p + s);
          if (!truth && shown == v) return make(kind, truth);
          return (text: '첫째항이 $a, 공비가 ${numText(q)}인 등비수열 {aₙ}에서 ${tm(p)} × ${tm(s)} = ${numText(shown)}이다.', truth: truth,
              why: '${tm(p)} = ${numText(geTerm(a, q, p))}, ${tm(s)} = ${qira(numText(geTerm(a, q, s)))} 곱은 ${qyo(numText(v))}. 곱은 첨자를 더한 항이 아니에요');
        case 2:
          final p = nz(r, -3, 3), q = rnd(r, -4, 4), c = truth ? 0 : nz(r, -4, 4);
          return (text: '첫째항부터 제n항까지의 합이 Sₙ = ${pn([p, q, c])}인 수열 {aₙ}은 첫째항부터 등차수열이다.', truth: truth,
              why: truth ? '상수항이 0이라 a₁ = S₁도 aₙ = ${ln(2 * p, q - p)}에 맞아요' : '상수항이 ${qira(numText(c))} a₁ = S₁ = ${qga(numText(p + q + c))} aₙ = ${ln(2 * p, q - p)} (n ≥ 2)에 맞지 않아요');
        case 3:
          final t = rnd(r, 1, 4), q = rnd(r, 2, 4);
          final x = t, y = t * q, z = t * q * q;
          final shownZ = truth ? z : z + pick(r, const [1, 2, -1]);
          return (text: '세 수 $x, $y, $shownZ는 이 순서대로 등비수열을 이룬다.'.replaceFirst('$shownZ는', qeun('$shownZ')), truth: truth,
              why: '$y² = ${qgo('${y * y}')} $x × $shownZ = ${qira('${x * shownZ}')} ${truth ? '같아요' : '달라요'}');
        default:
          final a = pick(r, const [1, 2, 3, 5]), k = rnd(r, 3, 7);
          final v = a * (powInt(2, k) - 1);
          final shown = truth ? v : a * (powInt(2, k + 1) - 1);
          return (text: '첫째항이 $a, 공비가 2인 등비수열의 첫째항부터 제$k항까지의 합은 ${numText(shown)}이다.', truth: truth,
              why: '{$a(2${sup(k)} − 1)/2 − 1} = ${qyo('$v')}');
      }
    }

    final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
    return _hap('등차수열과 등비수열에 대하여', stmts,
        '등차수열은 「첨자의 합이 같으면 항의 합이 같다」, 등비수열은 「첨자의 합이 같으면 항의 곱이 같다」로 짝지어 기억해요. Sₙ으로 주어지면 상수항부터 확인해요.');
  }
}

ElemAdvancedItem _lv2Three(Random r) {
  if (r.nextBool()) {
    final m = rnd(r, 2, 8), d = nz(r, -(m + 3), m + 3);
    final p = m * (m * m - d * d);
    final big = m + d.abs();
    return _item(signedQ(r, '세 수 a, b, c가 이 순서대로 등차수열을 이루고 a + b + c = ${3 * m}, abc = ${numText(p)}일 때, 세 수 중 가장 큰 수는?', big,
        '세 수를 $m − d, $m, $m + d로 놓아요(등차중항 b = {${3 * m}/3} = $m). abc = $m($m² − d²) = ${qira(numText(p))} d² = ${qgo('${d * d}')} 가장 큰 수는 $m + ${d.abs()} = ${qyo(numText(big))}.\n'
        '발상 트리거: 등차수열을 이루는 세 수는 가운데를 기준으로 b − d, b, b + d로 놓으면 합에서 b가 바로 나와요.'));
  }
  final t = rnd(r, 1, 4), q = rnd(r, 2, 4);
  final a = t, b = t * q, c = t * q * q;
  return _item(numQ('세 양수 a, b, c가 이 순서대로 등비수열을 이루고 a + b + c = ${a + b + c}, abc = ${b * b * b}일 때, 세 수 중 가장 큰 수는?', c,
      'b² = ac라서 abc = b³ = ${qyo('${b * b * b}')}. b = ${qgo('$b')} a + c = ${qgo('${a + c}')} ac = ${qyo('${b * b}')}. a, c는 x² − ${a + c}x + ${b * b} = 0의 두 근 $a, ${qira('$c')} 가장 큰 수는 ${qyo('$c')}.\n'
      '발상 트리거: 등비수열을 이루는 세 수의 곱은 (등비중항)³이에요. 곱이 주어지면 가운데 수부터 구해요.'));
}

ElemAdvancedItem _lv2Compare(Random r) {
  while (true) {
    final p = nz(r, -3, 4), q = rnd(r, -5, 5), c = nz(r, -6, 6);
    final k = rnd(r, 3, 8);
    int s(int n) => p * n * n + q * n + c;
    final a1 = s(1), ak = s(k) - s(k - 1), a1w = 2 * p + q - p;
    final good = a1 + ak;
    final sk = s(k);
    if (a1w + ak == good || a1 + sk == good || a1w + sk == good) continue;
    final g1 = '풀이 1: a₁ = S₁ = ${numText(a1)}이고, n ≥ 2이면 aₙ = Sₙ − Sₙ₋₁ = ${ln(2 * p, q - p)}이므로 ${tm(k)} = ${numText(ak)}이다. 답은 ${numText(good)}이다.';
    final b1 = '풀이 1: aₙ = Sₙ − Sₙ₋₁ = ${qeul(ln(2 * p, q - p))} 모든 자연수 n에 쓰면 a₁ = ${numText(a1w)}, ${tm(k)} = ${numText(ak)}이므로 답은 ${numText(a1w + ak)}이다.';
    final g2 = '풀이 2: a₁ = S₁ = ${numText(a1)}이고 ${tm(k)} = ${sn(k)} − ${sn(k - 1)} = ${numText(sk)} − ${par(s(k - 1))} = ${numText(ak)}이므로 답은 ${numText(good)}이다.';
    final b2 = '풀이 2: ${tm(k)} = ${sn(k)} = ${qgo(numText(sk))} a₁ = S₁ = ${numText(a1)}이므로 답은 ${numText(a1 + sk)}이다.';
    final variant = rnd(r, 0, 3);
    return _compare('첫째항부터 제n항까지의 합이 Sₙ = ${pn([p, q, c])}인 수열 {aₙ}에 대하여 a₁ + ${tm(k)}의 값을', variant, (g1, g2), (b1, b2), [
      '두 풀이 모두 a₁ = S₁을 따로 구했어요. 답은 ${qyo(numText(good))}.',
      '풀이 1은 옳아요. 풀이 2는 ${qwa(tm(k))} ${qeul(sn(k))} 헷갈렸어요. ${sn(k)}는 첫째항부터 제$k항까지의 합이에요. 답은 ${qyo(numText(good))}.'.replaceFirst('${sn(k)}는', qeun(sn(k))),
      '풀이 1은 n ≥ 2에서만 성립하는 식을 n = 1에도 썼어요. 상수항 ${numText(c)} 때문에 a₁이 달라요. 풀이 2가 옳고 답은 ${qyo(numText(good))}.',
      '풀이 1은 a₁을 따로 구하지 않았고, 풀이 2는 ${qwa(tm(k))} ${qeul(sn(k))} 헷갈렸어요. 답은 ${qyo(numText(good))}.',
    ], 'Sₙ에 상수항이 있으면 a₁ = S₁만 따로, n ≥ 2부터는 aₙ = Sₙ − Sₙ₋₁이에요. 「n ≥ 2」를 적는 순간 a₁을 떠올려요.');
  }
}

ElemAdvancedItem h2SeqLv2(Random r, int i) => switch (i % 7) {
      0 => _lv2Hap(r),
      1 => _lv2Three(r),
      2 => _lv2Compare(r),
      3 => h2SeqHardGenLv2(r, 0),
      4 => h2SeqHardGenLv2(r, 1),
      5 => h2SeqHardGenLv2(r, 2),
      _ => h2SeqHardGenLv2(r, 3),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Hap(Random r) {
  final want = _target(r);
  final kinds = ([0, 1, 2, 3, 4]..shuffle(r)).take(3).toList();
  HapStmt make(int kind, bool truth) {
    switch (kind) {
      case 0:
        final p = nz(r, -3, 4), q = rnd(r, -4, 4), n = rnd(r, 5, 15);
        var v = 0;
        for (var k = 1; k <= n; k++) {
          v += p * k + q;
        }
        final shown = truth ? v : v - q * n + q + (q == 0 ? p : 0);
        if (!truth && shown == v) return make(kind, truth);
        return (text: '${sigma(1, n, ln(p, q, 'k'))} = ${numText(shown)}이다.', truth: truth,
            why: '${numText(p)} × ${sum1(n)}${q == 0 ? '' : '${_plus(q)} × $n'} = ${qyo(numText(v))}. 상수도 $n번 더해요');
      case 1:
        final n = rnd(r, 4, 12);
        final shown = truth ? sum2(n) : sum1(n) * sum1(n);
        return (text: '${sigma(1, n, 'k²')} = ${numText(shown)}이다.', truth: truth, why: '{$n × ${n + 1} × ${2 * n + 1}/6} = ${qyo('${sum2(n)}')}');
      case 2:
        final n = rnd(r, 4, 30);
        final v = Fr(n, n + 1);
        final shown = truth ? v : Fr(1, n + 1);
        return (text: '${sigma(1, n, '{1/k(k + 1)}')} = ${shown.text}이다.', truth: truth, why: '이웃한 항끼리 지워져 1 − {1/${n + 1}} = ${qyo(v.text)}');
      case 3:
        final lo = rnd(r, 3, 8), hi = lo + rnd(r, 4, 10);
        final v = sum1(hi) - sum1(lo - 1);
        final shown = truth ? v : sum1(hi) - sum1(lo);
        return (text: '${sigma(lo, hi, 'k')} = ${numText(shown)}이다.', truth: truth, why: '${sum1(hi)} − ${sum1(lo - 1)} = ${qyo('$v')}. 빼는 쪽 위끝은 ${qyo('${lo - 1}')}');
      default:
        final n = rnd(r, 3, 8);
        final v = powInt(2, n + 1) - 2;
        final shown = truth ? v : powInt(2, n) - 1;
        return (text: '${sigma(1, n, '2ᵏ')} = ${numText(shown)}이다.', truth: truth, why: '첫째항 2, 공비 2인 등비수열 $n개의 합이라 2${sup(n + 1)} − 2 = ${qyo('$v')}');
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
  return _hap('합의 기호 ∑에 대한 다음 계산 중', stmts,
      '∑는 「항이 무엇이고 몇 개인가」부터 봐요. 상수는 개수만큼, 아래끝이 1이 아니면 1부터의 합끼리 빼고, 분수 꼴은 지우기를 써요.');
}

ElemAdvancedItem _lv3Calc(Random r) {
  final p = rnd(r, 0, 4), n = rnd(r, 3, 15);
  final a1 = p + 1;
  var v = fi(0);
  for (var k = 1; k <= n; k++) {
    v = v + Fr(1, (2 * k + p - 1) * (2 * k + p + 1));
  }
  final p0 = p == 0 ? 'n²' : 'n² + ${p == 1 ? '' : p}n';
  return _item(frOrSigned(r, '수열 {aₙ}의 첫째항부터 제n항까지의 합이 Sₙ = $p0일 때, ${sigma(1, n, '{1/aₖaₖ₊₁}')}의 값은?', v, [v * fi(2), Fr(1, a1), v + Fr(1, 2), v - Fr(1, 2 * a1)],
      'aₙ = Sₙ − Sₙ₋₁ = ${qgo(ln(2, p - 1))} a₁ = S₁ = ${numText(a1)}도 맞아서 공차 2인 등차수열이에요. {1/aₖaₖ₊₁} = {1/2}({1/aₖ} − {1/aₖ₊₁})이라 '
      '{1/2}({1/$a1} − {1/${2 * n + p + 1}}) = ${qyo(v.text)}.\n'
      '발상 트리거: Sₙ → aₙ → 부분분수, 세 단계예요. 등차수열 두 항의 곱이 분모이면 앞에 {1/공차}를 붙여 지워요.'.replaceAll('{1/1}', '1')));
}

ElemAdvancedItem _lv3Compare(Random r) {
  while (true) {
    final lo = rnd(r, 3, 7), hi = lo + rnd(r, 3, 7);
    final good = sum2(hi) - sum2(lo - 1);
    final w1 = sum2(hi) - sum2(lo);
    final m = hi - lo + 1, s0 = lo - 1;
    final w2 = sum2(m - 1) + 2 * s0 * sum1(m - 1) + s0 * s0 * (m - 1);
    if (w1 == good || w2 == good) continue;
    final g1 = '풀이 1: ${sigma(1, hi, 'k²')} − ${sigma(1, lo - 1, 'k²')} = ${sum2(hi)} − ${sum2(lo - 1)} = $good이다.';
    final b1 = '풀이 1: ${sigma(1, hi, 'k²')} − ${sigma(1, lo, 'k²')} = ${sum2(hi)} − ${sum2(lo)} = $w1이다.';
    final g2 = '풀이 2: k = j + $s0으로 놓으면 ${sigma(1, m, '(j + $s0)²', 'j')} = ${sum2(m)} + ${2 * s0} × ${sum1(m)} + ${s0 * s0} × $m = $good이다.'.replaceFirst('+ $s0으로', '+ ${qro('$s0')}');
    final b2 = '풀이 2: k = j + $s0으로 놓으면 ${sigma(1, m - 1, '(j + $s0)²', 'j')} = ${sum2(m - 1)} + ${2 * s0} × ${sum1(m - 1)} + ${s0 * s0} × ${m - 1} = $w2이다.'.replaceFirst('+ $s0으로', '+ ${qro('$s0')}');
    final variant = rnd(r, 0, 3);
    return _compare('${sigma(lo, hi, 'k²')}의 값을', variant, (g1, g2), (b1, b2), [
      '두 풀이 모두 옳아요. 항은 $hi − $lo + 1 = $m개예요. 답은 ${qyo('$good')}.',
      '풀이 1은 옳아요. 풀이 2는 j의 위끝을 ${m - 1}로 잡아 마지막 항 $hi²을 빠뜨렸어요. 항의 개수는 $m개예요. 답은 ${qyo('$good')}.',
      '풀이 1은 ${sigma(1, lo, 'k²')}를 빼서 $lo²까지 빼 버렸어요. 빼는 쪽의 위끝은 ${qyo('${lo - 1}')}. 풀이 2가 옳고 답은 ${qyo('$good')}.',
      '풀이 1은 $lo²까지 빼 버렸고, 풀이 2는 마지막 항을 빠뜨렸어요. 답은 ${qyo('$good')}.',
    ], '아래끝이 1이 아닌 ∑는 「1부터 위끝까지 − 1부터 (아래끝 − 1)까지」예요. 문자를 바꿔 아래끝을 1로 옮길 때는 항의 개수인 「위끝 − 아래끝 + 1」을 지켜요.');
  }
}

ElemAdvancedItem h2SeqLv3(Random r, int i) => switch (i % 6) {
      0 => _lv3Hap(r),
      1 => _lv3Calc(r),
      2 => _lv3Compare(r),
      3 => h2SeqHardGenLv3(r, 0),
      4 => h2SeqHardGenLv3(r, 1),
      _ => h2SeqHardGenLv3(r, 2),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Hap(Random r) {
  while (true) {
    final a = nz(r, -5, 6), b = nz(r, -5, 6);
    if (a == b) continue;
    final seq = [a, b, b - a, -a, -b, a - b];
    int at(int n) => seq[(n - 1) % 6];
    final want = _target(r);
    final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
    HapStmt make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final k = rnd(r, 20, 80);
          final v = at(k);
          final shown = truth ? v : at(k + 1) == v ? v + 1 : at(k + 1);
          return (text: '${tm(k)} = ${numText(shown)}이다.', truth: truth, why: '6개마다 되풀이되고 $k = 6 × ${(k - 1) ~/ 6} + ${qira('${(k - 1) % 6 + 1}')} ${tm(k)} = ${tm((k - 1) % 6 + 1)} = ${qyo(numText(v))}');
        case 1:
          final k = rnd(r, 10, 50);
          var s = 0;
          for (var n = 1; n <= k; n++) {
            s += at(n);
          }
          final shown = truth ? s : s + at(k + 1) == s ? s + 1 : s + at(k + 1);
          return (text: '${sigma(1, k, 'aₖ')} = ${numText(shown)}이다.', truth: truth, why: '한 주기 6개의 합은 0이라 남은 ${k % 6}개만 더하면 ${qyo(numText(s))}');
        case 2:
          return (text: truth ? '모든 자연수 n에 대하여 aₙ₊₃ = −aₙ이다.' : '모든 자연수 n에 대하여 aₙ₊₃ = aₙ이다.', truth: truth,
              why: 'aₙ₊₃ = aₙ₊₂ − aₙ₊₁ = (aₙ₊₁ − aₙ) − aₙ₊₁ = −aₙ이에요');
        default:
          return (text: truth ? '모든 자연수 n에 대하여 aₙ₊₆ = aₙ이다.' : '모든 자연수 n에 대하여 aₙ₊₂ = aₙ이다.', truth: truth,
              why: truth ? 'aₙ₊₆ = −aₙ₊₃ = aₙ이에요' : 'a₄ = −a₁ = ${qgo(numText(-a))} a₂ = ${qira(numText(b))} a₄ ≠ a₂예요. 주기는 6이에요');
      }
    }

    final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
    return _hap('a₁ = ${numText(a)}, a₂ = ${numText(b)}이고 모든 자연수 n에 대하여 aₙ₊₂ = aₙ₊₁ − aₙ인 수열 {aₙ}에 대하여', stmts,
        '관계식이 이웃한 두 항으로 다음 항을 정하면 처음 몇 항을 직접 써서 되풀이 마디를 찾아요. 한 주기의 합이 0이면 남는 항만 더해요.');
  }
}

ElemAdvancedItem _lv4Calc(Random r) {
  final t = rnd(r, 0, 3), d = rnd(r, 2, 5), e = rnd(r, 3, 7), a = rnd(r, -6, 12), k = rnd(r, 12, 30);
  final st = <int>[a];
  for (var n = 1; n < k; n++) {
    st.add(st.last > t ? st.last - d : st.last + e);
  }
  final s = _sumOf(st);
  return _item(signedQ(r, 'a₁ = ${numText(a)}이고 모든 자연수 n에 대하여 aₙ₊₁ = cases{aₙ − $d | aₙ > $t인 경우 ; aₙ + $e | aₙ ≤ $t인 경우}인 수열 {aₙ}에 대하여 ${sigma(1, k, 'aₖ')}의 값은?', s,
      '조건을 보며 차례로 ${k > 14 ? '${st.take(14).map(numText).join(', ')}, …이에요' : listYo(st.take(14))}. 되풀이되는 마디를 찾아 묶어 더하면 ${qyo(numText(s))}.\n'
      '발상 트리거: 크기에 따라 나뉜 관계식은 값이 경계 근처에서 맴돌아 곧 되풀이돼요. 마디의 길이와 마디 하나의 합을 먼저 구해요.'));
}

ElemAdvancedItem _lv4Compare(Random r) {
  while (true) {
    final p = rnd(r, 1, 3), q = rnd(r, -2, 3), a = rnd(r, -3, 5), k = rnd(r, 6, 12);
    var sk1 = 0, sk = 0;
    for (var j = 1; j <= k; j++) {
      if (j < k) sk1 += p * j + q;
      sk += p * j + q;
    }
    final good = a + sk1, w1 = a + sk, w2 = a + (k - 1) * (p + q);
    if (w1 == good || w2 == good) continue;
    final f = ln(p, q);
    final g1 = '풀이 1: ${tm(k)} = a₁ + ${sigma(1, k - 1, ln(p, q, 'k'))} = ${numText(a)} + $sk1 = ${numText(good)}이다.';
    final b1 = '풀이 1: ${tm(k)} = a₁ + ${sigma(1, k, ln(p, q, 'k'))} = ${numText(a)} + $sk = ${numText(w1)}이다.';
    final g2 = '풀이 2: a₂ − a₁, a₃ − a₂, …, ${tm(k)} − ${tm(k - 1)}의 ${k - 1}개의 식을 변끼리 더하면 ${tm(k)} − a₁ = ${qira('$sk1')} ${tm(k)} = ${numText(good)}이다.';
    final b2 = '풀이 2: 이웃한 두 항의 차가 a₂ − a₁ = ${qira(numText(p + q))} 공차가 ${numText(p + q)}인 등차수열로 보면 ${tm(k)} = ${numText(a)} + ${k - 1} × ${par(p + q)} = ${numText(w2)}이다.';
    final variant = rnd(r, 0, 3);
    return _compare('a₁ = ${numText(a)}이고 모든 자연수 n에 대하여 aₙ₊₁ − aₙ = $f인 수열 {aₙ}에서 ${tm(k)}의 값을', variant, (g1, g2), (b1, b2), [
      '두 풀이 모두 차 ${k - 1}개를 더했어요. 답은 ${qyo(numText(good))}.',
      '풀이 1은 옳아요. 풀이 2는 차가 n에 따라 바뀌는데 일정하다고 보았어요. 답은 ${qyo(numText(good))}.',
      '풀이 1은 차를 $k개 더했어요. ${tm(k)}까지는 차가 ${k - 1}개예요. 풀이 2가 옳고 답은 ${qyo(numText(good))}.',
      '풀이 1은 차를 하나 더 더했고, 풀이 2는 차가 일정하다고 보았어요. 답은 ${qyo(numText(good))}.',
    ], 'aₙ₊₁ − aₙ = f(n)이면 aₙ = a₁ + ∑_{k=1}{n − 1} f(k)예요. 위끝은 「구하는 항의 번호 − 1」이에요. 헷갈리면 a₂, a₃을 직접 구해 식에 넣어 확인해요.');
  }
}

ElemAdvancedItem h2SeqLv4(Random r, int i) => switch (i % 4) {
      0 => _lv4Hap(r),
      1 => _lv4Calc(r),
      2 => _lv4Compare(r),
      _ => h2SeqHardGenLv4(r, 0),
    };

// ───────────────────────── Lv 5 ─────────────────────────

/// 짝수이면 반으로, 홀수이면 c를 더하는 관계식 거꾸로: v의 앞 항 후보.
List<int> _prevHalf(int v, int c) => [2 * v, if (v - c >= 1 && (v - c).isOdd) v - c];

/// 크기로 나뉜 관계식(aₙ ≥ t이면 − d, 아니면 + e) 거꾸로.
List<int> _prevStep(int v, int t, int d, int e) => [if (v + d >= t) v + d, if (v - e < t) v - e];

ElemAdvancedItem _lv5Reverse(Random r) {
  while (true) {
    if (r.nextBool()) {
      final c = pick(r, const [1, 3, 5]), k = rnd(r, 4, 6), v = rnd(r, 1, 8);
      var cur = {v};
      for (var s = 1; s < k; s++) {
        cur = {for (final x in cur) ..._prevHalf(x, c)};
      }
      final ans = _sumOf(cur);
      if (cur.length < 2 || ans > 2000) continue;
      final list = (cur.toList()..sort());
      return _item(numQ('모든 항이 자연수인 수열 {aₙ}이 모든 자연수 n에 대하여 aₙ₊₁ = cases{{aₙ/2} | aₙ이 짝수인 경우 ; aₙ + $c | aₙ이 홀수인 경우}를 만족시킨다. ${tm(k)} = $v일 때, 가능한 모든 a₁의 값의 합은?', ans,
          '거꾸로 따라가요. aₙ₊₁ = m이면 aₙ = 2m(늘 가능) 또는 aₙ = m − $c(m − ${qga('$c')} 홀수인 자연수일 때)예요. ${tm(k)}부터 ${k - 1}번 거슬러 올라가면 a₁은 ${list.join(', ')}이고 합은 ${qyo('$ans')}.\n'
          '발상 트리거: 조건에 따라 나뉜 관계식을 거꾸로 따라갈 때는 「가지마다 그 조건이 맞는지」 확인하며 나무 모양으로 내려가요. 짝수로 나누는 가지는 늘 살아남아요.'));
    }
    final t = rnd(r, 0, 3), d = rnd(r, 2, 4), e = rnd(r, 3, 6), k = rnd(r, 4, 5), v = rnd(r, -2, 4);
    var cur = {v};
    for (var s = 1; s < k; s++) {
      cur = {for (final x in cur) ..._prevStep(x, t, d, e)};
    }
    if (cur.length < 2) continue;
    final ans = _sumOf(cur);
    final list = (cur.toList()..sort());
    return _item(signedQ(r, '모든 항이 정수인 수열 {aₙ}이 모든 자연수 n에 대하여 aₙ₊₁ = cases{aₙ − $d | aₙ ≥ $t인 경우 ; aₙ + $e | aₙ < $t인 경우}를 만족시킨다. ${tm(k)} = ${numText(v)}일 때, 가능한 모든 a₁의 값의 합은?', ans,
        '거꾸로 따라가요. aₙ₊₁ = m이면 aₙ = m + $d(이 값이 $t 이상일 때) 또는 aₙ = m − $e(이 값이 $t보다 작을 때)예요. ${k - 1}번 거슬러 올라가면 a₁은 ${list.map(numText).join(', ')}이고 합은 ${qyo(numText(ans))}.\n'
        '발상 트리거: 거꾸로 갈 때는 두 가지를 모두 만들어 보고, 그 값이 자기 조건(경계의 어느 쪽인지)에 맞는지로 가지를 쳐요.'));
  }
}

ElemAdvancedItem _lv5AbsSn(Random r) {
  final d = -rnd(r, 1, 4), m = rnd(r, 6, 12), off = rnd(r, 2, m - 2);
  final p = m - off, q = m + off;
  final a = -(m - 1) * d;
  final kind = r.nextInt(3);
  final lead = '공차가 ${numText(d)}인 등차수열 {aₙ}이 |${tm(p)}| = |${tm(q)}|를 만족시킨다. 첫째항부터 제n항까지의 합을 Sₙ이라 할 때,'.replaceFirst('|를', '|${sqBatchim(tm(q)) ? '을' : '를'}');
  final base = 'd ≠ 0이라 ${tm(p)} = −${tm(q)}, 곧 ${tm(p)} + ${tm(q)} = 2${tm(m)} = 0이에요. ${tm(m)} = 0이라 a₁ = ${qyo('$a')}';
  if (kind == 0) {
    final best = arSum(a, d, m);
    return _item(numQ('$lead Sₙ의 최댓값은?', best,
        '$base. 양수인 항은 제${m - 1}항까지이고 ${tm(m)} = 0이라 ${sn(m - 1)} = ${qga(sn(m))} 최대예요. ${sn(m)} = {$m × $a/2} = ${qyo('$best')}.\n'
        '발상 트리거: 두 항의 절댓값이 같고 공차가 0이 아니면 두 항은 부호만 달라요. 가운데 항이 0이라 그 앞까지가 양수예요.'.replaceAll('{$m($a + 0)/2}', '{$m × $a/2}')));
  }
  if (kind == 1) {
    final n = 2 * m - 2;
    return _item(numQ('$lead Sₙ > 0을 만족시키는 자연수 n의 최댓값은?', n,
        '$base. ${sn(2 * m - 1)} = ${2 * m - 1} × ${tm(m)} = 0이고, n < ${2 * m - 1}이면 Sₙ > 0, n > ${2 * m - 1}이면 Sₙ < 0이에요. 그래서 최댓값은 ${qyo('$n')}.\n'
        '발상 트리거: 항의 개수가 홀수인 등차수열의 합은 (개수) × (가운데 항)이에요. 가운데 항이 0인 곳이 합의 부호가 바뀌는 곳이에요.'));
  }
  final nn = 2 * m + rnd(r, 0, 6);
  var s = 0;
  for (var k = 1; k <= nn; k++) {
    s += arTerm(a, d, k).abs();
  }
  return _item(numQ('$lead ${sigma(1, nn, '|aₖ|')}의 값은?', s,
      '$base. 제${m - 1}항까지는 양수, 제${m + 1}항부터는 음수라 2${sn(m)} − ${sn(nn)} = 2 × ${arSum(a, d, m)} − ${par(arSum(a, d, nn))} = ${qyo('$s')}.\n'
      '발상 트리거: 절댓값의 합은 부호가 바뀌는 항에서 나눠요. 앞부분의 합에서 뒷부분의 합을 빼면 2Sₘ − Sₙ 꼴이 돼요.'));
}

ElemAdvancedItem _lv5Hap(Random r) {
  while (true) {
    final t = 0, d = rnd(r, 2, 5), e = rnd(r, 3, 7), a = rnd(r, -4, 15);
    final st = <int>[a];
    for (var n = 1; n < 120; n++) {
      st.add(st.last >= t ? st.last - d : st.last + e);
    }
    int at(int n) => st[n - 1];
    final want = _target(r);
    final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
    HapStmt make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final k = rnd(r, 15, 60);
          final v = at(k);
          final shown = truth ? v : v + 1;
          return (text: '${tm(k)} = ${numText(shown)}이다.', truth: truth, why: '차례로 따라가 되풀이 마디를 찾으면 ${tm(k)} = ${qyo(numText(v))}');
        case 1:
          final k = rnd(r, 10, 30);
          final s = _sumOf(st.take(k));
          final shown = truth ? s : s + d;
          return (text: '${sigma(1, k, 'aₖ')} = ${numText(shown)}이다.', truth: truth, why: '처음 $k개를 마디로 묶어 더하면 ${qyo(numText(s))}');
        case 2:
          final k = rnd(r, 10, 60);
          final neg = at(k) < 0;
          final text = neg == truth ? '${tm(k)} < 0이다.' : '${tm(k)} ≥ 0이다.';
          return (text: text, truth: truth, why: '${tm(k)} = ${qira(numText(at(k)))} ${neg ? '음수예요' : '0 이상이에요'}');
        default:
          final cnt = [for (var n = 1; n <= 30; n++) if (at(n) < 0) n].length;
          final shown = truth ? cnt : cnt + 1;
          return (text: 'a₁, a₂, …, a₃₀ 중 음수인 항의 개수는 $shown이다.', truth: truth, why: '음수인 항은 $cnt개예요');
      }
    }

    final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
    final truths = [for (final s in stmts) s.truth];
    if (!kHapTargets.any((tg) => tg[0] == truths[0] && tg[1] == truths[1] && tg[2] == truths[2])) continue;
    return _hap('a₁ = ${numText(a)}이고 모든 자연수 n에 대하여 aₙ₊₁ = cases{aₙ − $d | aₙ ≥ 0인 경우 ; aₙ + $e | aₙ < 0인 경우}인 수열 {aₙ}에 대하여', stmts,
        '크기에 따라 나뉜 관계식은 0 근처에서 「$d 빼기」와 「$e 더하기」를 되풀이해요. 한 마디 안에서 ${qeul('$d')} 몇 번 빼고 ${qeul('$e')} 몇 번 더하는지 세면 마디의 길이와 합이 바로 나와요.');
  }
}

ElemAdvancedItem _lv5Compare(Random r) {
  while (true) {
    final d = -rnd(r, 2, 5), a = rnd(r, 10, 40), n = rnd(r, 12, 25);
    var m = 0;
    while (arTerm(a, d, m + 1) >= 0) {
      m++;
    }
    if (m < 2 || m >= n - 1) continue;
    var good = 0;
    for (var k = 1; k <= n; k++) {
      good += arTerm(a, d, k).abs();
    }
    final sm = arSum(a, d, m), sn0 = arSum(a, d, n), sm1 = arSum(a, d, m + 1);
    final w1 = 2 * sm1 - sn0, w2 = sn0.abs();
    if (w1 == good || w2 == good) continue;
    final pos = sm, negS = sn0 - sm;
    final g1 = '풀이 1: aₙ ≥ 0인 항은 제$m항까지이므로 2${sn(m)} − ${sn(n)} = 2 × $sm − ${par(sn0)} = $good이다.';
    final b1 = '풀이 1: aₙ ≥ 0인 항은 제${m + 1}항까지이므로 2${sn(m + 1)} − ${sn(n)} = 2 × ${par(sm1)} − ${par(sn0)} = ${numText(w1)}이다.';
    final g2 = '풀이 2: 0 이상인 항의 합 $pos와 음수인 항의 합 ${numText(negS)}을 구해 $pos − ${par(negS)} = $good이다.'.replaceFirst('합 $pos와', '합 ${qwa('$pos')}').replaceFirst('${numText(negS)}을', qeul(numText(negS)));
    final b2 = '풀이 2: ${sigma(1, n, '|aₖ|')} = |${sigma(1, n, 'aₖ')}| = |${sn(n)}| = $w2이다.';
    final variant = rnd(r, 0, 3);
    return _compare('첫째항이 $a, 공차가 ${numText(d)}인 등차수열 {aₙ}의 첫째항부터 제n항까지의 합을 Sₙ이라 할 때, ${sigma(1, n, '|aₖ|')}의 값을', variant, (g1, g2), (b1, b2), [
      '두 풀이 모두 부호가 바뀌는 곳(제$m항과 제${m + 1}항 사이)에서 나눴어요. 답은 ${qyo('$good')}.',
      '풀이 1은 옳아요. 풀이 2는 절댓값을 ∑ 밖으로 꺼냈어요. |a + b| = |a| + |b|는 부호가 같을 때만 성립해요. 답은 ${qyo('$good')}.',
      '풀이 1은 ${tm(m + 1)} = ${qeul(numText(arTerm(a, d, m + 1)))} 0 이상으로 보았어요. 부호가 바뀌는 곳을 한 칸 잘못 잡았어요. 풀이 2가 옳고 답은 ${qyo('$good')}.',
      '풀이 1은 부호가 바뀌는 곳을 잘못 잡았고, 풀이 2는 절댓값을 ∑ 밖으로 꺼냈어요. 답은 ${qyo('$good')}.',
    ], '|aₙ|의 합은 「aₙ = 0이 되는 n」부터 찾아요. aₙ ≥ 0인 마지막 항이 제m항이면 답은 2Sₘ − Sₙ이에요. 경계 항의 부호는 직접 넣어 확인해요.');
  }
}

ElemAdvancedItem h2SeqLv5(Random r, int i) => switch (i % 6) {
      0 => _lv5Reverse(r),
      1 => _lv5AbsSn(r),
      2 => _lv5Hap(r),
      3 => _lv5Compare(r),
      4 => h2SeqHardGenLv5(r, 0),
      _ => h2SeqHardGenLv5(r, 1),
    };

final ElemAdvancedLadder h2SeqLadder = ElemAdvancedLadder(
  unitId: 'h2-seq',
  treeId: '고2-수열-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '등차 · 등비수열 ㄱ·ㄴ·ㄷ · 세 수의 조건 · 풀이 비교(a₁ = S₁)',
      summary: '등차수열과 등비수열의 성질을 ㄱ·ㄴ·ㄷ으로 판단하고, 세 수가 등차 · 등비수열을 이룰 때 가운데 수부터 구하고, Sₙ에서 a₁을 따로 구한 풀이와 놓친 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 등차수열과 등비수열', '등차 · 등비수열을 이루는 세 수', '풀이 1 vs 풀이 2 Sₙ과 aₙ', '유리화와 부분분수로 구하는 합', '부분합의 대칭축과 최댓값', '공차의 두 부호와 절댓값 합', '최댓값과 합이 0인 위치의 절댓값 합'],
      seconds: 80,
      gen: h2SeqLv2,
      guideSource: h2SeqGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '∑ 계산 ㄱ·ㄴ·ㄷ · Sₙ과 부분분수 · 풀이 비교(아래끝이 1이 아닌 ∑)',
      summary: '∑의 성질과 거듭제곱의 합을 ㄱ·ㄴ·ㄷ으로 확인하고, Sₙ에서 구한 등차수열로 부분분수 합을 구하고, 아래끝이 1이 아닌 합의 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 합의 기호 ∑', 'Sₙ → aₙ → 부분분수', '풀이 1 vs 풀이 2 아래끝이 1이 아닌 ∑', '부분합의 비로 구하는 등비수열의 합', '음수 공비의 두 경우와 절댓값 합', '군수열의 경계와 부분 군의 합'],
      seconds: 100,
      gen: h2SeqLv3,
      guideSource: h2SeqGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '주기가 있는 관계식 ㄱ·ㄴ·ㄷ · 크기로 나뉜 관계식의 합 · 풀이 비교(차의 개수)',
      summary: '이웃한 두 항으로 정해지는 관계식의 주기를 ㄱ·ㄴ·ㄷ으로 판단하고, 크기에 따라 나뉜 관계식의 합을 마디로 묶어 구하고, aₙ₊₁ − aₙ = f(n)에서 더하는 차의 개수를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 주기가 있는 관계식', '크기로 나뉜 관계식의 합', '풀이 1 vs 풀이 2 차의 개수', '등차수열 안의 등비 조건과 부등식의 최대 n'],
      seconds: 120,
      gen: h2SeqLv4,
      guideSource: h2SeqGuideLv4,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.challenge,
      title: '나뉜 관계식 거꾸로 따라가기 · 절댓값이 같은 두 항과 Sₙ · 나뉜 관계식 ㄱ·ㄴ·ㄷ · 풀이 비교(절댓값의 합)',
      summary: '모의고사 15 · 21 · 22번 수준이에요. 조건에 따라 나뉜 관계식을 거꾸로 따라가 가능한 첫째항을 모두 찾고, 부호가 바뀌는 등차수열의 Sₙ · |aₙ|을 다루고, 절댓값의 합을 구하는 두 풀이를 비교해요.',
      typeTitles: const ['나뉜 관계식 거꾸로 따라가기', '절댓값이 같은 두 항이 있는 등차수열의 Sₙ', 'ㄱ·ㄴ·ㄷ 크기로 나뉜 관계식', '풀이 1 vs 풀이 2 절댓값의 합', '부분합의 대칭과 뒤쪽 절댓값의 합', '홀짝으로 나뉜 관계식의 주기와 합'],
      seconds: 150,
      gen: h2SeqLv5,
      guideSource: h2SeqGuideLv5,
    ),
  ],
);
