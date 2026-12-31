/// 고2 「삼각함수」 심화 사다리 Lv 2~5.
///
/// - Lv 2 응용: 삼각함수의 값 · 부호 · 각의 변환 ㄱ·ㄴ·ㄷ, sin θ + cos θ에서 sin⁴θ + cos⁴θ · |sin θ − cos θ|,
///   「풀이 1 vs 풀이 2」 사분면으로 정하는 부호.
/// - Lv 3 심화 Lv1: y = a sin bx + d · y = a cos bx + d의 성질 ㄱ·ㄴ·ㄷ, 치환한 이차함수의 최댓값과 최솟값의 합,
///   「풀이 1 vs 풀이 2」 sin bx = k를 풀 때 바뀌는 범위.
/// - Lv 4 심화 Lv2: 사인법칙 · 코사인법칙 ㄱ·ㄴ·ㄷ(세 변이 정수인 삼각형), sin²x + p cos x + k = 0의 실근의 개수,
///   「풀이 1 vs 풀이 2」 치환한 부등식의 부등호 방향.
/// - Lv 5 최상위(모의 21 · 22 · 30번): 대칭성을 이용한 근의 합, 곡선 y = sin πx와 직선의 교점의 개수,
///   외접원과 삼각형 ㄱ·ㄴ·ㄷ(도형 복합), 「풀이 1 vs 풀이 2」 사인법칙(두 삼각형) vs 코사인법칙(근과 계수의 관계).
///
/// 풀이 비교 문항은 두 풀이를 나란히 보여 주고, 왜 한 풀이가 더 빠르거나 안전한지 「발상 트리거」 한 줄로 정리한다.
library;

import 'dart:math';

import 'h2_trig_hard_addon.dart';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_trig_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_trig_kit.dart';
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

/// 합답형 문항에 발상 트리거를 붙인다.
ElemAdvancedItem _hap(String lead, List<HapStmt> stmts, String trigger, {ElemFigure? figure}) {
  final p = hapQ(lead, stmts, figure: figure);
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

/// 사분면에서의 부호.
int _signIn(String f, int q) => switch (f) {
      'sin' => q <= 2 ? 1 : -1,
      'cos' => (q == 1 || q == 4) ? 1 : -1,
      _ => (q == 1 || q == 3) ? 1 : -1,
    };

const List<(int, int, int)> _triples = [(3, 4, 5), (5, 12, 13), (8, 15, 17), (7, 24, 25), (20, 21, 29)];

/// 세 변이 정수이고 한 각이 60° 또는 120°인 삼각형: (b, c, a, A).
final List<(int, int, int, int)> _intTri = () {
  final out = <(int, int, int, int)>[];
  for (var b = 1; b <= 16; b++) {
    for (var c = 1; c <= 16; c++) {
      for (final ang in const [60, 120]) {
        final a2 = ang == 60 ? b * b + c * c - b * c : b * b + c * c + b * c;
        final a = sqrt(a2).round();
        if (a * a == a2 && !(b == c && ang == 60)) out.add((b, c, a, ang));
      }
    }
  }
  return out;
}();

/// 일차식 글: (2t − 1).
String _fac(Fr t) => '(${t.d == 1 ? '' : '${t.d}'}t ${t.n >= 0 ? '−' : '+'} ${t.n.abs()})';

// ───────────────────────── Lv 2 ─────────────────────────

const List<(String, String, String, int)> _transforms = [
  ('sin', '−θ', 'sin', -1),
  ('sin', 'π − θ', 'sin', 1),
  ('sin', 'π + θ', 'sin', -1),
  ('sin', '{π/2} + θ', 'cos', 1),
  ('sin', '{3π/2} − θ', 'cos', -1),
  ('cos', '−θ', 'cos', 1),
  ('cos', 'π − θ', 'cos', -1),
  ('cos', '{π/2} + θ', 'sin', -1),
  ('cos', '{3π/2} + θ', 'sin', 1),
  ('tan', 'π + θ', 'tan', 1),
  ('tan', 'π − θ', 'tan', -1),
];

/// 값 · 부호 · 각의 변환 ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv2Hap(Random r) {
  while (true) {
    final want = _target(r);
    final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
    HapStmt make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final q = rnd(r, 1, 4);
          const pairs = [('sin', 'cos'), ('sin', 'tan'), ('cos', 'tan')];
          final (f, g) = pick(r, pairs);
          final s = _signIn(f, q) * _signIn(g, q);
          final shown = truth ? s : -s;
          return (text: 'θ가 ${quadName(q)}의 각이면 $f θ $g θ ${shown > 0 ? '>' : '<'} 0이다.', truth: truth,
              why: '${quadName(q)}에서 $f θ ${_signIn(f, q) > 0 ? '> 0' : '< 0'}, $g θ ${_signIn(g, q) > 0 ? '> 0' : '< 0'}이라 곱은 ${s > 0 ? '양수' : '음수'}예요');
        case 1:
          while (true) {
            final k = pick(r, kSpecialRad);
            final f = pick(r, kTrigNames);
            final big = k + fi(pick<int>(r, const [2, -2, 4]));
            final v = trigRad(f, k);
            if (v == null || k.isZero) continue;
            final shown = truth ? v : -v;
            if (shown == v && !truth) continue;
            return (text: '${fnOf(f, piText(big))} = ${shown.text}이다.', truth: truth,
                why: '${piText(big)}의 동경은 ${piText(k)}의 동경과 같아서 ${fnOf(f, piText(big))} = ${fnOf(f, piText(k))} = ${eyo(v.text)}');
          }
        case 2:
          final (f, arg, g, s) = pick(r, _transforms);
          final shown = truth ? s : -s;
          return (text: '$f($arg) = ${shown < 0 ? '−' : ''}$g θ이다.', truth: truth, why: '$f($arg) = ${eyo('${s < 0 ? '−' : ''}$g θ')}');
        default:
          final (a, b, c) = pick(r, _triples);
          final p = Fr(a * b, c * c);
          final s = Fr(a + b, c);
          final shown = truth ? p : p * fi(2);
          return (text: 'sin θ + cos θ = ${s.text}이면 sin θ cos θ = ${shown.text}이다.', truth: truth,
              why: '제곱하면 1 + 2sin θ cos θ = ${eira((s * s).text)} sin θ cos θ = ${eyo(p.text)}');
      }
    }

    final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
    return _hap('삼각함수에 대하여', stmts, '삼각함수의 값은 단위원 위의 점의 좌표로, 부호는 사분면으로, 각의 변환은 「이름은 {π/2}의 홀수배에서만 바뀌고 부호는 사분면으로」 정해요.');
  }
}

/// sin θ + cos θ에서 sin⁴θ + cos⁴θ 또는 |sin θ − cos θ|.
ElemAdvancedItem _lv2Sum(Random r) {
  final (a, b, c) = pick(r, _triples);
  final signA = r.nextBool() ? 1 : -1;
  final sn = Fr(a * signA, c), cs = Fr(b, c);
  final s = sn + cs, p = sn * cs;
  if (r.nextBool()) {
    final v = fi(1) - fi(2) * p * p;
    return _item(frOrSigned(r, 'sin θ + cos θ = ${s.text}일 때, sin⁴θ + cos⁴θ의 값은?', v, [fi(1) - p * p, fi(1) - fi(2) * p, v * fi(2), -v],
        '(sin θ + cos θ)² = 1 + 2sin θ cos θ에서 sin θ cos θ = ${eyo(p.text)}. sin⁴θ + cos⁴θ = (sin²θ + cos²θ)² − 2sin²θ cos²θ = 1 − 2 × (${p.text})² = ${eyo(v.text)}.\n'
        '발상 트리거: 네제곱의 합은 (제곱의 합)² − 2 × (곱)²으로 바꿔 sin²θ + cos²θ = 1을 쓰게 만들어요.'));
  }
  final d = sn - cs;
  final v = d.n < 0 ? -d : d;
  return _item(frOrSigned(r, 'sin θ + cos θ = ${s.text}일 때, |sin θ − cos θ|의 값은?', v, [s, v * fi(2), fi(1) - p, p.n < 0 ? -p : p],
      '(sin θ + cos θ)² = 1 + 2sin θ cos θ에서 sin θ cos θ = ${eyo(p.text)}. (sin θ − cos θ)² = 1 − 2sin θ cos θ = ${eira((v * v).text)} |sin θ − cos θ| = ${eyo(v.text)}.\n'
      '발상 트리거: 합을 알면 곱을, 곱을 알면 차의 제곱을 알 수 있어요. 차의 부호는 사분면이 없으면 정할 수 없어서 절댓값으로 물어요.'));
}

/// 풀이 비교: 사분면으로 정하는 부호(cos θ < 0인 사분면).
ElemAdvancedItem _lv2Compare(Random r) {
  final (a, b, c) = pick(r, _triples);
  final q = pick(r, const [2, 3]);
  final sv = Fr(_signIn('sin', q) * a, c);
  final cv = Fr(-b, c);
  final g1 = '풀이 1: sin²θ + cos²θ = 1에서 cos²θ = 1 − (${sv.text})² = ${(cv * cv).text}이고, ${quadName(q)}에서 cos θ < 0이라 cos θ = ${cv.text}이다.';
  final b1 = '풀이 1: sin²θ + cos²θ = 1에서 cos²θ = ${(cv * cv).text}이고, 제곱근을 구하면 cos θ = ${(-cv).text}이다.';
  final g2 = '풀이 2: 빗변 $c, 높이 $a인 직각삼각형에서 밑변은 $b이고, ${quadName(q)}에서 x좌표가 음수라 cos θ = ${cv.text}이다.';
  // 틀린 풀이 2는 사분면과 상관없이 양수인 함수(제2사분면 sin θ, 제3사분면 tan θ)의 부호를 따라가 cos θ > 0으로 답한다.
  final follow = q == 2 ? 'sin θ' : 'tan θ';
  final b2 = '풀이 2: 빗변 $c, 높이 $a인 직각삼각형에서 밑변은 $b이고, ${ewa(follow)} 부호가 같다고 보아 cos θ = ${(-cv).text}이다.';
  final variant = rnd(r, 0, 3);
  return _compare('θ가 ${quadName(q)}의 각이고 sin θ = ${sv.text}일 때, cos θ의 값을', variant, (g1, g2), (b1, b2), [
    '두 풀이 모두 크기를 구한 뒤 ${quadName(q)}에서 cos θ < 0이라 음의 부호를 붙였어요. 답은 ${eyo(cv.text)}.',
    '풀이 1은 옳아요. 풀이 2는 cos θ의 부호를 $follow의 부호로 정했어요. ${quadName(q)}에서 cos θ < 0이라 답은 ${eyo(cv.text)}.',
    '풀이 1은 제곱근을 구할 때 양수만 택해 사분면의 부호를 놓쳤어요. 풀이 2가 옳고 답은 ${eyo(cv.text)}.',
    '풀이 1은 양수만 택했고 풀이 2는 $follow의 부호를 따라갔어요. 둘 다 사분면의 부호를 보지 않았어요. 답은 ${eyo(cv.text)}.',
  ], '한 삼각함수 값에서 다른 값을 구할 때는 「크기는 sin²θ + cos²θ = 1이나 직각삼각형으로, 부호는 사분면으로」 두 단계로 나눠요.');
}

ElemAdvancedItem h2TrigLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Hap(r),
      1 => _lv2Sum(r),
      2 => _lv2Compare(r),
      3 => h2TrigHardGenLv2(r, 0),
      _ => h2TrigHardGenLv2(r, 1),
    };

// ───────────────────────── Lv 3 ─────────────────────────

/// y = a f(bx) + d의 성질 ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv3Hap(Random r) {
  final fn = r.nextInt(2);
  final f = fn == 0 ? 'sin' : 'cos';
  final a = nz(r, -3, 3), b = rnd(r, 1, 4), d = rnd(r, -2, 2);
  final fx = coefFn(a, f, b == 1 ? 'x' : '${b}x', d);
  final want = _target(r);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  HapStmt make(int kind, bool truth) {
    switch (kind) {
      case 0:
        final p = Fr(2, b);
        final shown = truth ? p : p * fi(2);
        return (text: '함수 f(x)의 주기는 ${piText(shown)}이다.', truth: truth, why: '주기는 {2π/$b} = ${eyo(piText(p))}');
      case 1:
        final m = a.abs() + d, n = d - a.abs();
        final shown = truth ? m - n : m + n == m - n ? m - n + 1 : m + n;
        return (text: '함수 f(x)의 최댓값과 최솟값의 차는 ${numText(shown)}이다.', truth: truth, why: '최댓값 ${numText(m)}, 최솟값 ${eira(numText(n))} 차는 2|${numText(a)}| = ${eyo('${m - n}')}');
      case 2:
        // 대칭: cos는 y축에 대하여 대칭, sin은 d = 0일 때만 원점에 대하여 대칭.
        final ySym = fn == 1;
        final oSym = fn == 0 && d == 0;
        final opts = [if (ySym == truth) true, if (oSym == truth) false]..shuffle(r);
        if (opts.isEmpty) return make(3, truth);
        final useY = opts.first;
        final why = fn == 1
            ? 'f(−x) = f(x)라서 y축에 대하여 대칭이고, 원점에 대하여 대칭은 아니에요'
            : (d == 0 ? 'f(−x) = −f(x)라서 원점에 대하여 대칭이고, y축에 대하여 대칭은 아니에요' : 'f(−x) = −f(x) ${d > 0 ? '+' : '−'} ${(2 * d).abs()}라서 원점에도 y축에도 대하여 대칭이 아니에요');
        return (text: '함수 y = f(x)의 그래프는 ${useY ? 'y축' : '원점'}에 대하여 대칭이다.', truth: truth, why: why);
      default:
        while (true) {
          final k = pick(r, kSpecialRad);
          if (k.isZero) continue;
          final x = k / fi(b);
          final base = trigRad(f, k)!;
          final v = Sv(fi(a)) * base;
          final val = v.plus(Sv.i(d));
          if (val == null) continue;
          final shown = truth ? val : (Sv(fi(a)) * -base).plus(Sv.i(d))!;
          if (!truth && shown == val) continue;
          return (text: 'f(${piText(x)}) = ${shown.text}이다.', truth: truth, why: 'f(${piText(x)}) = ${numText(a)} × ${fnOf(f, piText(k))}${d == 0 ? '' : (d > 0 ? ' + $d' : ' − ${-d}')} = ${eyo(val.text)}');
        }
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
  if (stmts.map((s) => s.text).toSet().length != stmts.length) return _lv3Hap(r);
  return _hap('함수 f(x) = $fx에 대하여', stmts, 'y = a sin bx + d는 「|a|는 높이, b는 주기 {2π/b}, d는 위아래 이동」으로 나눠 읽어요. 대칭은 f(−x)를 계산해 f(x) · −f(x)와 비교해요.');
}

/// y = a cos²x + b sin x + c의 최댓값 M과 최솟값 m의 합.
ElemAdvancedItem _lv3MaxMin(Random r) {
  final a = pick(r, const [1, 2, -1, -2]);
  final b = nz(r, -4, 4), c = rnd(r, -3, 3);
  // y = a(1 − t²) + bt + c = −at² + bt + (a + c), −1 ≤ t ≤ 1.
  Fr y(Fr t) => fi(a) * (fi(1) - t * t) + fi(b) * t + fi(c);
  final vt = Fr(b, 2 * a);
  final cands = [fi(-1), fi(1), if (vt >= fi(-1) && vt <= fi(1)) vt];
  var mx = y(cands.first), mn = mx;
  for (final t in cands) {
    final v = y(t);
    if (v > mx) mx = v;
    if (v < mn) mn = v;
  }
  final s = mx + mn;
  final at = a == 1 ? '' : (a == -1 ? '−' : numText(a));
  final bt = b == 1 ? ' + sin x' : (b == -1 ? ' − sin x' : (b > 0 ? ' + ${b}sin x' : ' − ${-b}sin x'));
  final ct = c == 0 ? '' : (c > 0 ? ' + $c' : ' − ${-c}');
  return _item(frOrSigned(r, '함수 y = ${at}cos²x$bt$ct의 최댓값을 M, 최솟값을 m이라 할 때, M + m의 값은?', s, [mx, mn, s + fi(1), mx - mn],
      'sin x = t (−1 ≤ t ≤ 1)로 놓으면 cos²x = 1 − t²이에요. y는 t에 대한 이차함수이고 꼭짓점의 t좌표는 ${eyo(vt.text)}. '
      '${vt >= fi(-1) && vt <= fi(1) ? '꼭짓점이 범위 안에 있어 꼭짓점과 양 끝을 비교해요' : '꼭짓점이 범위 밖이라 양 끝만 비교해요'}. M = ${mx.text}, m = ${eira(mn.text)} M + m = ${eyo(s.text)}.\n'
      '발상 트리거: sin과 cos가 섞이면 제곱 쪽을 바꿔 한 종류로 만들고, 치환한 t의 범위(−1 ≤ t ≤ 1)에서 꼭짓점의 위치를 먼저 봐요.'));
}

/// 풀이 비교: sin bx = k를 풀 때 바뀌는 범위.
ElemAdvancedItem _lv3Compare(Random r) {
  while (true) {
    final f = pick(r, const ['sin', 'cos']);
    final d = pick(r, const [30, 45, 60, 120, 135, 150, 210, 225, 240, 300, 315, 330]);
    final v = trigDeg(f, d)!;
    final per = [for (var e = 0; e < 360; e += 15) if (isSpecialDeg(e) && trigDeg(f, e) == v) e].length;
    final b = rnd(r, 2, 4);
    final n = per * b;
    final fx = '$f ${b}x';
    final g1 = '풀이 1: ${b}x = t로 놓으면 0 ≤ t < ${piText(fi(2 * b))}이고, $f t = ${v.text}인 t는 길이 2π마다 $per개라 $n개이다.';
    final b1 = '풀이 1: ${b}x = t로 놓고 0 ≤ t < 2π에서 $f t = ${v.text}인 t를 세어 $per개이다.';
    final g2 = '풀이 2: y = $fx의 주기는 ${eira(piText(Fr(2, b)))} 0 ≤ x < 2π에 주기가 $b번 들어가고, 한 주기마다 $per개씩 만나 $n개이다.';
    // 주기를 2π × b로 잘못 보면 0 ≤ x < 2π에서 t = {x/b}의 범위 0 ≤ t < {2π/b}만 센 셈이 된다.
    final wrongN = [for (var e = 0; e < 360 ~/ b; e += 15) if (isSpecialDeg(e) && trigDeg(f, e) == v) e].length;
    final b2 = '풀이 2: y = $fx의 주기를 ${piText(fi(2 * b))}로 보아 0 ≤ x < 2π에는 한 주기의 {1/$b}만 들어간다고 하고 $wrongN개라 하였다.';
    if (wrongN == n || per == n) continue;
    final variant = rnd(r, 0, 3);
    return _compare('0 ≤ x < 2π에서 방정식 $fx = ${v.text}의 실근의 개수를', variant, (g1, g2), (b1, b2), [
      '풀이 1은 치환한 t의 범위를 $b배로 넓혔고, 풀이 2는 주기 ${piText(Fr(2, b))}로 셌어요. 둘 다 옳고 $n개예요.',
      '풀이 1은 옳아요. 풀이 2는 주기를 ${ega(piText(Fr(2, b)))} 아니라 ${ero('2π × $b')} 잘못 보았어요. 답은 $n개예요.',
      '풀이 1은 t의 범위를 0 ≤ t < 2π로 그대로 두어 근을 덜 셌어요. 풀이 2가 옳고 답은 $n개예요.',
      '풀이 1은 범위를 바꾸지 않았고 풀이 2는 주기를 잘못 보았어요. 답은 $n개예요.',
    ], 'bx = t로 치환하면 「x의 범위에 b를 곱한 것」이 t의 범위예요. 같은 말로, y = f(bx)의 주기는 {2π/b}라 같은 구간에 그래프가 b배 촘촘해져요.');
  }
}

ElemAdvancedItem h2TrigLv3(Random r, int i) => switch (i % 7) {
      0 => _lv3Hap(r),
      1 => _lv3MaxMin(r),
      2 => _lv3Compare(r),
      3 => h2TrigHardGenLv3(r, 0),
      4 => h2TrigHardGenLv3(r, 1),
      5 => h2TrigHardGenLv3(r, 2),
      _ => h2TrigHardGenLv3(r, 3),
    };

// ───────────────────────── Lv 4 ─────────────────────────

/// 사인법칙 · 코사인법칙 ㄱ·ㄴ·ㄷ(세 변이 정수인 삼각형).
ElemAdvancedItem _lv4Hap(Random r) {
  final (b, c, a, ang) = pick(r, _intTri);
  final want = _target(r);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  HapStmt make(int kind, bool truth) {
    switch (kind) {
      case 0:
        final shown = truth ? ang : 180 - ang;
        return (text: 'A = $shown°이다.', truth: truth, why: 'cos A = {${b * b} + ${c * c} − ${a * a}/${2 * b * c}} = ${eira(cosDeg(ang).text)} A = ${eyo('$ang°')}');
      case 1:
        final rr = Sv(Fr(a, 3), 3);
        final shown = truth ? rr : Sv(Fr(a, 2), 3);
        return (text: '삼각형 ABC의 외접원의 반지름의 길이는 ${shown.text}이다.', truth: truth,
            why: '2R = {a/sin A} = $a ÷ {√{3}/2}라서 R = {$a/√{3}} = ${eyo(rr.text)}');
      case 2:
        final s = Sv(Fr(b * c, 4), 3);
        final shown = truth ? s : Sv(Fr(b * c, 2), 3);
        return (text: '삼각형 ABC의 넓이는 ${shown.text}이다.', truth: truth, why: '넓이는 {1/2}bc sin A = {1/2} × $b × $c × {√{3}/2} = ${eyo(s.text)}');
      default:
        final big = [a, b, c].reduce(max);
        final x = big == a ? b : a, y = big == c ? b : c;
        final cosBig = Fr(x * x + y * y - big * big, 2 * x * y);
        final obtuse = cosBig.n < 0;
        final shownObtuse = truth ? obtuse : !obtuse;
        return (text: '삼각형 ABC는 ${shownObtuse ? '둔각삼각형' : '예각삼각형'}이다.', truth: truth,
            why: '가장 긴 변 $big의 대각의 코사인값은 {${x * x} + ${y * y} − ${big * big}/${2 * x * y}} = ${eira(cosBig.text)} ${obtuse ? '둔각삼각형' : (cosBig.isZero ? '직각삼각형' : '예각삼각형')}이에요');
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
  final cosBigCheck = () {
    final big = [a, b, c].reduce(max);
    final x = big == a ? b : a, y = big == c ? b : c;
    return x * x + y * y - big * big;
  }();
  if (cosBigCheck == 0) return _lv4Hap(r);
  return _hap('세 변의 길이가 a = $a, b = $b, c = $c인 삼각형 ABC에 대하여', stmts,
      '세 변이 주어지면 코사인법칙으로 각부터 구해요. 각을 알면 외접원은 사인법칙({a/sin A} = 2R), 넓이는 {1/2}bc sin A로 이어져요. 둔각인지는 가장 긴 변의 대각만 보면 돼요.');
}

/// 0 ≤ x < 2π에서 sin²x + p cos x + k = 0의 서로 다른 실근의 개수.
ElemAdvancedItem _lv4Roots(Random r) {
  while (true) {
    final p = nz(r, -4, 4);
    final k = rnd(r, -5, 4);
    // cos x = t: 1 − t² + pt + k = 0 → t² − pt − (1 + k) = 0.
    final disc = p * p + 4 * (1 + k);
    if (disc < 0) continue;
    final sq = sqrt(disc);
    final roots = <double>{(p + sq) / 2, (p - sq) / 2};
    var cnt = 0, inner = 0, edge = 0;
    var exact = true;
    for (final t in roots) {
      if ((t.abs() - 1).abs() < 1e-9) {
        cnt += 1;
        edge++;
      } else if (t.abs() < 1) {
        cnt += 2;
        inner++;
      }
      if ((t.abs() - 1).abs() < 1e-6 && (t.abs() - 1).abs() > 1e-12) exact = false;
    }
    if (!exact) continue;
    final pt = p == 1 ? ' + cos x' : (p == -1 ? ' − cos x' : (p > 0 ? ' + ${p}cos x' : ' − ${-p}cos x'));
    final kt = k == 0 ? '' : (k > 0 ? ' + $k' : ' − ${-k}');
    final eqT = 't² ${p > 0 ? '−' : '+'} ${p.abs() == 1 ? '' : '${p.abs()}'}t${(1 + k) == 0 ? '' : ((1 + k) > 0 ? ' − ${1 + k}' : ' + ${-(1 + k)}')} = 0';
    return _item(numQ('0 ≤ x < 2π에서 x에 대한 방정식 sin²x$pt$kt = 0의 서로 다른 실근의 개수는?', cnt,
        'cos x = t (−1 ≤ t ≤ 1)로 놓으면 sin²x = 1 − t²이라 ${eyo(eqT)}. −1 < t < 1인 근 하나마다 x는 2개, t = ±1이면 x는 1개예요. '
        '${disc == 0 ? '이 방정식은 중근을 가져요. ' : ''}−1 < t < 1인 근은 $inner개, t = ±1인 근은 $edge개라서 x는 모두 $cnt개예요.\n'
        '발상 트리거: 치환한 t의 근 하나가 x의 근 몇 개에 해당하는지 그래프 y = cos x와 직선 y = t의 교점으로 세요. 양 끝 t = ±1은 1개뿐이에요.'));
  }
}

/// 풀이 비교: 치환한 부등식의 방향.
ElemAdvancedItem _lv4Compare(Random r) {
  final useCos = r.nextBool();
  final f = useCos ? 'cos' : 'sin', g = useCos ? 'sin' : 'cos';
  final v = Fr(pick<int>(r, const [1, -1]), 2);
  // 해가 한 구간인 방향: sin ≥ 1/2, sin ≤ −1/2, cos ≤ ±1/2.
  final greater = useCos ? false : v.n > 0;
  final t2 = greater ? fi(2) : fi(-2);
  final (qa, qb, qc) = (v.d * t2.d, -(v.d * t2.n + t2.d * v.n), v.n * t2.n);
  String poly(int a2, int b1, int c0, String s2, String s1) {
    final parts = <String>[];
    void add(int k, String body) {
      if (k == 0) return;
      final m = k.abs();
      final t = body.isEmpty ? '$m' : '${m == 1 ? '' : '$m'}$body';
      parts.add(parts.isEmpty ? (k < 0 ? '−$t' : t) : (k < 0 ? '− $t' : '+ $t'));
    }

    add(a2, s2);
    add(b1, s1);
    add(c0, '');
    return parts.join(' ');
  }

  final ineq = '${poly(-qa, qb, qa + qc, '$g²x', '$f x')} ≤ 0';
  // 정답 구간.
  final xs = [for (var d = 0; d < 360; d += 30) if (trigDeg(f, d) == Sv(v)) toRad(d)];
  final lo = xs.first, hi = xs.last;
  final len = hi - lo;
  final wrong = fi(2) - len;
  final g1 = '풀이 1: $f x = t로 놓으면 ${_fac(v)}${_fac(t2)} ≤ 0이고 −1 ≤ t ≤ 1에서 ${_fac(t2)}${greater ? ' < 0' : ' > 0'}이라 t ${greater ? '≥' : '≤'} ${v.text}, β − α = ${piText(len)}이다.';
  final b1 = '풀이 1: $f x = t로 놓으면 ${_fac(v)}${_fac(t2)} ≤ 0이고 ${_fac(t2)}로 나누어 t ${greater ? '≤' : '≥'} ${v.text}, β − α = ${piText(wrong)}이다.';
  final g2 = '풀이 2: 이차함수 y = ${_fac(v)}${_fac(t2)}의 그래프가 −1 ≤ t ≤ 1에서 t축 아래에 있는 부분은 t ${greater ? '≥' : '≤'} ${v.text}이라 β − α = ${piText(len)}이다.';
  final b2 = '풀이 2: 두 근 ${v.text}, ${t2.text} 사이에서 ≤ 0이라 t ${greater ? '≥' : '≤'} ${v.text}이고, 해를 ${piText(lo)} ≤ x ≤ ${piText(lo + len / fi(2))}로 보아 β − α = ${piText(len / fi(2))}이다.';
  final variant = rnd(r, 0, 3);
  final bad1Why = greater
      ? '풀이 1은 음수인 ${_fac(t2)}로 나누면서 부등호 방향을 바꾸지 않았어요'
      : '풀이 1은 양수인 ${_fac(t2)}로 나누었는데 부등호 방향을 바꾸었어요';
  return _compare('0 ≤ x < 2π에서 부등식 $ineq의 해가 α ≤ x ≤ β일 때, β − α의 값을', variant, (g1, g2), (b1, b2), [
    '두 풀이 모두 t의 범위를 지키며 부호를 바르게 판단했어요. 해는 ${piText(lo)} ≤ x ≤ ${eira(piText(hi))} β − α = ${eyo(piText(len))}',
    '풀이 1은 옳아요. 풀이 2는 t의 범위는 맞게 구했지만 x의 범위로 옮길 때 끝점을 잘못 읽었어요. 답은 ${eyo(piText(len))}',
    '$bad1Why. 풀이 2가 옳고 답은 ${eyo(piText(len))}',
    '$bad1Why. 풀이 2는 끝점을 잘못 읽었어요. 답은 ${eyo(piText(len))}',
  ], '치환한 부등식은 「t의 범위(−1 ≤ t ≤ 1)에서 늘 양수 · 음수인 인수」를 먼저 찾아 지워요. 음수로 나누면 부등호 방향이 바뀌어요.');
}

ElemAdvancedItem h2TrigLv4(Random r, int i) => switch (i % 8) {
      0 => _lv4Hap(r),
      1 => _lv4Roots(r),
      2 => _lv4Compare(r),
      3 => h2TrigHardGenLv4(r, 0),
      4 => h2TrigHardGenLv4(r, 1),
      5 => h2TrigHardGenLv4(r, 2),
      6 => h2TrigHardGenLv4(r, 3),
      _ => h2TrigHardGenLv4(r, 4),
    };

// ───────────────────────── Lv 5 ─────────────────────────

/// 대칭성을 이용한 근의 합: 0 ≤ x < 2nK에서 sin({πx/n}) = c (또는 cos).
ElemAdvancedItem _lv5Sym(Random r) {
  final n = rnd(r, 2, 6), kk = rnd(r, 1, 3);
  final useSin = r.nextBool();
  final c = pick(r, [Fr(1, 3), Fr(2, 5), Fr(3, 4), Fr(1, 4), Fr(-1, 3), Fr(-2, 5), Fr(-3, 4), Fr(-1, 4)]);
  final int s;
  final String axis;
  if (useSin) {
    s = c.n > 0 ? n * kk + 2 * n * kk * (kk - 1) : 3 * n * kk + 2 * n * kk * (kk - 1);
    axis = c.n > 0 ? 'x = ${Fr(n, 2).text} + ${2 * n}m' : 'x = ${Fr(3 * n, 2).text} + ${2 * n}m';
  } else {
    s = 2 * n * kk * kk;
    axis = 'x = $n + ${2 * n}m';
  }
  final f = useSin ? 'sin' : 'cos';
  final top = 2 * n * kk;
  return _item(numQ('0 ≤ x < $top에서 방정식 $f {πx/$n} = ${c.text}의 모든 실근의 합은?', s,
      '함수 y = $f {πx/$n}의 주기는 2π ÷ {π/$n} = ${eira('${2 * n}')} 0 ≤ x < $top에 주기가 $kk번 들어가요. 한 주기마다 실근이 2개씩이고, 두 근은 직선 $axis (m은 정수)에 대하여 대칭이에요. '
      '짝마다 합이 대칭축의 2배라서 모두 더하면 ${eyo('$s')}.\n'
      '발상 트리거: 근을 직접 구할 수 없는 값(특수각이 아닌 값)이 나오면 근 대신 「대칭축」을 구해요. 두 근의 평균이 대칭축이에요.'));
}

/// 곡선 y = sin πx (또는 cos πx)와 직선 y = {x/k}의 교점의 개수(수치 계산).
int _crossings(bool useSin, int k) {
  double h(double x) => (useSin ? sin(pi * x) : cos(pi * x)) - x / k;
  // 교점은 −k ≤ x ≤ k에만 있다(|y| ≤ 1).
  var cnt = 0;
  const steps = 200000;
  final lo = -k - 0.5, hi = k + 0.5;
  var prev = h(lo);
  for (var j = 1; j <= steps; j++) {
    final x = lo + (hi - lo) * j / steps;
    final v = h(x);
    if (v == 0) {
      cnt++;
    } else if (prev != 0 && (prev < 0) != (v < 0)) {
      cnt++;
    }
    prev = v;
  }
  return cnt;
}

ElemAdvancedItem _lv5Inter(Random r) {
  final useSin = r.nextBool();
  final k = rnd(r, 2, 9);
  final cnt = _crossings(useSin, k);
  final f = useSin ? 'sin' : 'cos';
  return _item(numQ('곡선 y = $f πx와 직선 y = {x/$k}의 교점의 개수는?', cnt,
      '−1 ≤ $f πx ≤ 1이라 교점은 −1 ≤ {x/$k} ≤ 1, 곧 −$k ≤ x ≤ $k에서만 생겨요. y = $f πx의 주기는 2라 이 구간에 주기가 $k번 들어가요. '
      '한 주기마다 직선이 곡선의 「언덕」과 「골짜기」를 지나가는 횟수를 세고 양 끝과 원점 근처를 따로 확인하면 $cnt개예요.\n'
      '발상 트리거: 곡선과 직선의 교점은 「직선이 −1 ≤ y ≤ 1 띠 안에 있는 구간」만 보면 돼요. 그 구간을 주기로 잘라 한 주기마다 몇 번 만나는지 세요.'));
}

/// 외접원과 삼각형 ㄱ·ㄴ·ㄷ(도형 복합): 세 변이 정수이고 A = 60° 또는 120°.
ElemAdvancedItem _lv5Hap(Random r) {
  final (b, c, a, ang) = pick(r, _intTri);
  final want = _target(r);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  final rr = Sv(Fr(a, 3), 3);
  HapStmt make(int kind, bool truth) {
    switch (kind) {
      case 0:
        final shown = truth ? Fr(a * a, 3) : Fr(a * a, 2);
        return (text: '외접원의 반지름의 길이를 R라 하면 R² = ${shown.text}이다.', truth: truth,
            why: 'cos A = {${b * b} + ${c * c} − ${a * a}/${2 * b * c}} = ${eira(cosDeg(ang).text)} A = ${eyo('$ang°')}. 2R = $a ÷ {√{3}/2}에서 R = ${ega(rr.text)} 되어 R² = ${eyo(Fr(a * a, 3).text)}');
      case 1:
        final v = Sv(Fr(b, 2 * a), 3);
        final shown = truth ? v : Sv(Fr(c == b ? b + 1 : c, 2 * a), 3);
        return (text: 'sin B = ${shown.text}이다.', truth: truth, why: '사인법칙에서 sin B = {b/2R} = {$b/2 × ${rr.text}} = ${eyo(v.text)}');
      case 2:
        final v = Sv(Fr(a * a, 12), 3);
        final shown = truth ? v : Sv(Fr(a * a, 6), 3);
        return (text: '외접원의 중심을 O라 할 때, 삼각형 OBC의 넓이는 ${shown.text}이다.', truth: truth,
            why: '${ang == 60 ? '중심각 ∠BOC = 2A = 120°' : 'A = 120°라 호 BC(점 A를 포함하지 않는 쪽)에 대한 중심각은 360° − 240° = 120°'}예요. 넓이는 {1/2}R² sin 120° = {1/2} × ${Fr(a * a, 3).text} × {√{3}/2} = ${eyo(v.text)}');
      default:
        final v = Sv(Fr(b * c, 4), 3);
        final shown = truth ? v : Sv(Fr(b * c, 4));
        return (text: '삼각형 ABC의 넓이는 ${shown.text}이다.', truth: truth, why: '넓이는 {1/2}bc sin A = {1/2} × $b × $c × {√{3}/2} = ${eyo(v.text)}');
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
  final angB = acos((a * a + c * c - b * b) / (2 * a * c)) * 180 / pi;
  return _hap('세 변의 길이가 a = $a, b = $b, c = $c인 삼각형 ABC와 그 외접원에 대하여', stmts,
      '도형 복합 문제는 「세 변 → 코사인법칙으로 각 → 사인법칙으로 R → 중심각과 넓이」처럼 한 고리씩 이어요. 원주각의 2배가 중심각이에요.',
      figure: triFigure(a.toDouble(), angB, c.toDouble(), sides: [('BC', 'a'), ('CA', 'b'), ('AB', 'c')], circum: true));
}

/// 풀이 비교: 사인법칙(두 삼각형) vs 코사인법칙(근과 계수의 관계)로 가능한 c의 값의 곱.
ElemAdvancedItem _lv5Compare(Random r) {
  final useTwo = r.nextBool();
  // s = 3, m = 1이면 틀린 풀이 1의 값(2m)이 참값(2m²)과 같아져 구별이 안 되므로 m ≥ 2.
  final m = rnd(r, useTwo ? 1 : 2, 5);
  final s = useTwo ? 2 : 3;
  final bAng = useTwo ? 45 : 60;
  final bText = Sv(fi(m), s).text;
  final prod = (s - 1) * m * m;
  final variant = rnd(r, 0, 3);
  final g1 = '풀이 1: 사인법칙에서 sin B = {b sin 30°/a} = ${eira(sinDeg(bAng).text)} B = $bAng° 또는 ${180 - bAng}°이다. 두 삼각형 각각에서 c를 구해 곱하면 $prod이다.';
  // B가 예각인 삼각형 하나만 보면 c는 큰 근 하나: s = 3이면 2m, s = 2이면 m(√6 + √2)/2.
  final String cBig;
  if (s == 3) {
    cBig = '${2 * m}';
  } else if (m.isEven) {
    final h = m ~/ 2;
    cBig = h == 1 ? '√{6} + √{2}' : '$h√{6} + $h√{2}';
  } else {
    final mm = m == 1 ? '' : '$m';
    cBig = '{$mm√{6} + $mm√{2}/2}';
  }
  final b1 = '풀이 1: 사인법칙에서 sin B = ${eira(sinDeg(bAng).text)} B = $bAng°뿐이다. 삼각형이 하나라 c도 하나이고, 곱은 그 값 자체인 $cBig이다.';
  final coef = s == 2 ? '${m == 1 ? '' : '$m'}√{6}c' : '${3 * m}c';
  final g2 = '풀이 2: 코사인법칙 a² = b² + c² − 2bc cos A에서 c² − $coef + ${(s - 1) * m * m} = 0이고, 두 근이 모두 양수라 곱은 근과 계수의 관계로 $prod이다.';
  final b2 = '풀이 2: 코사인법칙 a² = b² + c² − 2bc cos A에서 c에 대한 이차방정식을 세우고, 근과 계수의 관계에서 곱을 a² − b² = ${ero('−$prod')} 구하였다.';
  return _compare('삼각형 ABC에서 a = $m, b = $bText, A = 30°일 때, 가능한 모든 c의 값의 곱을', variant, (g1, g2), (b1, b2), [
    '풀이 1은 사인법칙으로 B의 두 값을 모두 찾았고, 풀이 2는 근과 계수의 관계로 곱을 바로 구했어요. 둘 다 옳고 답은 ${eyo('$prod')}.',
    '풀이 1은 옳아요. 풀이 2는 상수항을 b² − a²이 아니라 a² − b²으로 잘못 옮겼어요. 답은 ${eyo('$prod')}.',
    '풀이 1은 sin B = ${sinDeg(bAng).text}에서 둔각 ${180 - bAng}°를 빠뜨렸어요. A + B < 180°라 두 삼각형이 모두 가능해요. 풀이 2가 옳고 답은 ${eyo('$prod')}.',
    '풀이 1은 둔각인 B를 빠뜨렸고, 풀이 2는 상수항의 부호를 틀렸어요. 답은 ${eyo('$prod')}.',
  ], '두 변과 그 끼인각이 아닌 한 각이 주어지면(SSA) 삼각형이 둘일 수 있어요. 사인법칙이면 sin B = k에서 B와 180° − B를 모두 확인하고, 코사인법칙이면 c에 대한 이차방정식의 양수인 근을 세요.');
}

ElemAdvancedItem h2TrigLv5(Random r, int i) => switch (i % 7) {
      0 => _lv5Sym(r),
      1 => _lv5Inter(r),
      2 => _lv5Hap(r),
      3 => _lv5Compare(r),
      4 => h2TrigHardGenLv5(r, 0),
      5 => h2TrigHardGenLv5(r, 1),
      _ => h2TrigHardGenLv5(r, 2),
    };

final ElemAdvancedLadder h2TrigLadder = ElemAdvancedLadder(
  unitId: 'h2-trig',
  treeId: '고2-삼각-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '값 · 부호 · 각의 변환 ㄱ·ㄴ·ㄷ · sin θ + cos θ의 활용 · 풀이 비교(사분면의 부호)',
      summary: '삼각함수의 값과 부호, 각의 변환을 ㄱ·ㄴ·ㄷ으로 판단하고, sin θ + cos θ에서 곱과 네제곱의 합을 구하고, 사분면으로 부호를 정한 풀이와 놓친 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 삼각함수의 값 · 부호 · 각의 변환', 'sin⁴θ + cos⁴θ · |sin θ − cos θ|', '풀이 1 vs 풀이 2 사분면의 부호', '최댓값·주기·한 점으로 정하는 사인함수', '배각 방정식의 근의 합'],
      seconds: 80,
      gen: h2TrigLv2,
      guideSource: h2TrigGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '그래프의 성질 ㄱ·ㄴ·ㄷ · 치환한 최대 · 최소 · 풀이 비교(바뀌는 범위)',
      summary: 'y = a sin bx + d의 주기 · 최댓값 · 대칭을 ㄱ·ㄴ·ㄷ으로 가리고, cos²x와 sin x가 섞인 함수의 최댓값과 최솟값을 치환으로 구하고, sin bx = k의 근을 세는 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ y = a sin bx + d의 성질', '치환한 이차함수의 최댓값 + 최솟값', '풀이 1 vs 풀이 2 치환한 범위와 주기', '조건이 정하는 동경과 사분면의 개수', '함숫값과 최솟값 위치로 정하는 사인함수', '치환한 삼각방정식의 근의 합', '삼각부등식을 만족시키는 격자각의 개수'],
      seconds: 100,
      gen: h2TrigLv3,
      guideSource: h2TrigGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '사인법칙 · 코사인법칙 ㄱ·ㄴ·ㄷ · 실근의 개수 · 풀이 비교(부등호 방향)',
      summary: '세 변이 주어진 삼각형의 각 · 외접원 · 넓이를 ㄱ·ㄴ·ㄷ으로 판단하고, 치환한 t의 근으로 x의 실근을 세고, 치환한 부등식에서 인수의 부호를 다룬 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 사인법칙 · 코사인법칙', 'sin²x + p cos x + k = 0의 실근의 개수', '풀이 1 vs 풀이 2 치환한 부등식의 방향', '둘레가 정해진 부채꼴의 자연수 넓이', '단위원 직사각형의 둘레와 넓이', '절댓값 삼각방정식의 근의 합', '치환한 삼각방정식이 서로 다른 네 실근을 가질 조건', '각의 이등분선의 길이'],
      seconds: 120,
      gen: h2TrigLv4,
      guideSource: h2TrigGuideLv4,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.challenge,
      title: '대칭성과 근의 합 · 그래프의 교점 · 외접원 도형 복합 ㄱ·ㄴ·ㄷ · 풀이 비교(사인법칙 vs 코사인법칙)',
      summary: '모의고사 21 · 22 · 30번 수준이에요. 대칭축으로 근의 합을 구하고, 곡선 y = sin πx와 직선의 교점을 세고, 외접원과 삼각형을 ㄱ·ㄴ·ㄷ으로 판단하고, 두 삼각형이 생기는 경우를 사인법칙과 코사인법칙으로 비교해요.',
      typeTitles: const ['대칭성을 이용한 근의 합', '곡선 y = sin πx와 직선의 교점', 'ㄱ·ㄴ·ㄷ 외접원과 삼각형', '풀이 1 vs 풀이 2 사인법칙 vs 코사인법칙', '절댓값 사인과 코사인의 합의 교점', '외접원 위 삼각형 넓이의 최댓값', '원에 내접하는 사각형의 넓이'],
      seconds: 150,
      gen: h2TrigLv5,
      guideSource: h2TrigGuideLv5,
    ),
  ],
);
