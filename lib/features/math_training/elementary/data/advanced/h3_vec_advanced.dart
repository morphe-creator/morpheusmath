/// 고3 「평면벡터」 심화 사다리 Lv 2~4(응용 · 심화 Lv1 · 심화 Lv2). 최상위(Lv 5)는 나중에 [ElemAdvancedLevel.challenge] 단계로 덧붙인다.
///
/// - Lv 2 응용: 성분 ㄱ·ㄴ·ㄷ, 평행사변형의 넷째 꼭짓점과 대각선, 「풀이 1 vs 풀이 2」 |a⃗ + b⃗|(성분 vs 내적 전개).
/// - Lv 3 심화 Lv1: 내적 ㄱ·ㄴ·ㄷ, 정삼각형 · 중점의 내적, 「풀이 1 vs 풀이 2」 직사각형의 내적(좌표 vs 분해).
/// - Lv 4 심화 Lv2: 직선과 원 ㄱ·ㄴ·ㄷ, |PA⃗ + PB⃗|가 일정한 점의 자취, 「풀이 1 vs 풀이 2」 두 직선이 이루는 각(방향벡터 vs 법선벡터).
///
/// 틀린 풀이는 늘 참값과 다른 값을 내도록 만든다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_vec_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_geo_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_vec.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

ElemAdvancedItem _item(ElemProblem p) => ElemAdvancedItem(p);

/// 풀이 줄 끝(문제 글은 「~이다.」).
String _ida(String x) => '$x이다.';

List<bool> _target(Random r) => pick(r, kHapTargets);

const List<String> _cmpChoices = [
  '풀이 1만 옳다.',
  '풀이 2만 옳다.',
  '두 풀이 모두 옳다.',
  '두 풀이 모두 옳지 않다.',
  '두 풀이의 답은 같지만 풀이 2는 성립하지 않는 성질을 썼다.',
];

ElemAdvancedItem _trig(ElemProblem p, String trigger) => _item(ElemProblem(
    prompt: p.prompt, answer: p.answer, choices: p.choices, figure: p.figure, solutionFigure: p.solutionFigure, explanation: '${p.explanation}\n발상 트리거: $trigger'));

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

List<String> _whys(String ans, String good, String bad1, String bad2) => [
      '두 풀이 모두 옳아요. 답은 ${jyo(ans)} $good',
      '풀이 1만 옳아요. 답은 ${jyo(ans)} 풀이 2는 $bad2',
      '풀이 2만 옳아요. 답은 ${jyo(ans)} 풀이 1은 $bad1',
      '두 풀이 모두 옳지 않아요. 답은 ${jyo(ans)} 풀이 1은 $bad1 풀이 2는 $bad2',
    ];

final String _a = vv('a'), _b = vv('b');

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Hap(Random r) {
  final want = _target(r);
  final a = vRand(r, 4), b = vRand(r, 4);
  final s = [a[0] + b[0], a[1] + b[1]];
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  HapStmt make(int k, bool t) {
    switch (k) {
      case 0:
        final shown = t ? rad(vN2(s)) : rad(vN2(s) + pick<int>(r, const [1, 2, 3]));
        return (text: '|$_a + $_b| = $shown이다.', truth: t, why: '$_a + $_b = ${jira(comp(s))} 크기는 ${jyo(rad(vN2(s)))}');
      case 1:
        final d = [b[0] - a[0], b[1] - a[1]];
        final shown = t ? comp(d) : comp([-d[0], -d[1]]) == comp(d) ? comp([d[0] + 1, d[1]]) : comp([-d[0], -d[1]]);
        return (text: '두 점 A, B의 위치벡터가 각각 $_a, $_b일 때, ${vv('AB')} = $shown이다.', truth: t, why: '${vv('AB')} = $_b − $_a = ${jyo(comp(d))}');
      case 2:
        final v = vDot(a, b);
        final shown = t ? v : v + pick<int>(r, const [1, -1, 2]);
        return (text: '${vdot('a', 'b')} = ${numText(shown)}이다.', truth: t, why: '${vPS(a[0], b[0], a[1], b[1])} = ${jyo(numText(v))}');
      default:
        final int k = pick(r, const [2, 3, -2]);
        final c = t ? [k * a[0], k * a[1]] : [k * a[0], k * a[1] + pick<int>(r, const [1, -1])];
        return (text: '벡터 ${jeun(comp(c))} $_a와 서로 평행하다.', truth: t,
            why: t ? '${comp(c)} = ${numText(k)}$_a라 평행해요.' : '${jeun(comp(c))} $_a의 실수배가 아니라 평행하지 않아요.');
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
  return _hap('두 벡터 ${vcT('a', a[0], a[1])}, ${vcT('b', b[0], b[1])}에 대하여', stmts,
      '성분이 주어지면 그림 없이 계산으로 끝나요. 합 · 차 · 실수배는 성분끼리, 크기는 제곱의 합, 평행은 실수배인지 확인해요.');
}

ElemAdvancedItem _lv2Solve(Random r) {
  final a = [rnd(r, -4, 4), rnd(r, -4, 4)];
  final ab = vRand(r, 4), ad = vRand(r, 4);
  if (ab[0] * ad[1] - ab[1] * ad[0] == 0) return _lv2Solve(r);
  final b = [a[0] + ab[0], a[1] + ab[1]], d = [a[0] + ad[0], a[1] + ad[1]];
  final ac = [ab[0] + ad[0], ab[1] + ad[1]];
  final c = [a[0] + ac[0], a[1] + ac[1]];
  final p = numQ('평행사변형 ABCD에서 A${comp(a)}, B${comp(b)}, D${comp(d)}일 때, |${vv('AC')}|²의 값은?', vN2(ac),
      '평행사변형법으로 ${vv('AC')} = ${vv('AB')} + ${vv('AD')} = ${comp(ab)} + ${comp(ad)} = ${jyo(comp(ac))} C${jira(comp(c))} 볼 수도 있어요. '
      '|${vv('AC')}|² = ${ac[0] * ac[0]} + ${ac[1] * ac[1]} = ${jyo('${vN2(ac)}')}',
      figure: vFig(kPgram));
  return _trig(p, '평행사변형의 대각선은 두 변 벡터의 합이에요. 넷째 꼭짓점을 따로 구하지 않아도 ${vv('AB')} + ${vv('AD')}로 바로 나와요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  while (true) {
    final a = vRand(r, 4), b = vRand(r, 4);
    final s = [a[0] + b[0], a[1] + b[1]], df = [a[0] - b[0], a[1] - b[1]];
    final d = vDot(a, b), na = vN2(a), nb = vN2(b);
    final good = na + 2 * d + nb, bad2 = na + d + nb;
    if (d == 0 || vN2(s) == 0 || bad2 <= 0 || vN2(df) == good) continue;
    final ans = rad(good);
    final variant = r.nextInt(4);
    final g1 = '풀이 1: $_a + $_b = ${jira(comp(s))} |$_a + $_b| = √{${s[0] * s[0]} + ${s[1] * s[1]}} = ${_ida(ans)}';
    final g2 = '풀이 2: |$_a + $_b|² = |$_a|² + 2${vdot('a', 'b')} + |$_b|² = $na + ${vTimes(2, d)} + $nb = ${jira('$good')} |$_a + $_b| = ${_ida(ans)}';
    final b1 = '풀이 1: $_a + $_b = ${jira(comp(df))} |$_a + $_b| = √{${df[0] * df[0]} + ${df[1] * df[1]}} = ${_ida(rad(vN2(df)))}';
    final b2 = '풀이 2: |$_a + $_b|² = |$_a|² + ${vdot('a', 'b')} + |$_b|² = $na + ${numText(d)} + $nb = ${jira('$bad2')} |$_a + $_b| = ${_ida(rad(bad2))}'.replaceAll('+ −', '− ');
    return _compare('두 벡터 ${vcT('a', a[0], a[1])}, ${vcT('b', b[0], b[1])}에 대하여 |$_a + $_b|의 값을', variant, (g1, g2), (b1, b2),
        _whys(ans, '성분으로 바로 더하든 내적으로 펼치든 같은 값이 나와요.', '두 벡터를 더해야 하는데 빼서 |$_a − $_b|를 구했어요.', '펼친 식의 가운데 항은 ${vdot('a', 'b')}가 아니라 2${vdot('a', 'b')}예요.'),
        '성분이 주어지면 풀이 1이 가장 짧아요. 크기와 내적만 주어지면 풀이 2처럼 제곱해서 펼쳐요. 가운데 항 2a⃗ · b⃗를 꼭 챙겨요.');
  }
}

ElemAdvancedItem h3VecLv2(Random r, int i) => switch (i % 3) { 0 => _lv2Hap(r), 1 => _lv2Solve(r), _ => _lv2Compare(r) };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Hap(Random r) {
  final want = _target(r);
  final p = rnd(r, 2, 5), q = rnd(r, 2, 5), d = sgnRnd(r, 1, p * q - 1);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  HapStmt make(int k, bool t) {
    switch (k) {
      case 0:
        final v = p * p + 2 * d + q * q;
        final shown = t ? v : p * p + q * q;
        return (text: '|$_a + $_b|² = $shown이다.', truth: t, why: '|$_a + $_b|² = ${p * p} + ${vTimes(2, d)} + ${q * q} = ${jyo('$v')}');
      case 1:
        final c = Fr(d, p * q);
        final shown = t ? c : (c == Fr(d, p + q) ? -c : Fr(d, p + q));
        return (text: '두 벡터 $_a, $_b가 이루는 각의 크기를 θ라 할 때, cos θ = ${shown.text}이다.', truth: t, why: 'cos θ = {${vdot('a', 'b')}/|$_a||$_b|} = ${jyo(c.text)}');
      case 2:
        final v = p * p - d;
        final shown = t ? v : p * p + d;
        return (text: '${vv('a')} · ($_a − $_b) = ${numText(shown)}이다.', truth: t, why: '|$_a|² − ${vdot('a', 'b')} = ${vFix('${p * p} − ${numText(d)}')} = ${jyo(numText(v))}');
      default:
        final obtuse = d < 0;
        return (text: '두 벡터 $_a, $_b가 이루는 각은 ${t == obtuse ? '둔각' : '예각'}이다.', truth: t,
            why: '내적이 ${numText(d)}로 ${obtuse ? '음수라 둔각' : '양수라 예각'}이에요.');
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
  return _hap('|$_a| = $p, |$_b| = $q, ${vdot('a', 'b')} = ${numText(d)}인 두 벡터 $_a, $_b에 대하여', stmts,
      '크기 두 개와 내적 하나가 주어지면 모든 것이 정해져요. 크기는 제곱해서 펼치고, 각은 cos θ로, 예각 · 둔각은 내적의 부호로 판단해요.');
}

ElemAdvancedItem _lv3Solve(Random r) {
  final k = 2 * rnd(r, 1, 5);
  final kind = r.nextInt(3);
  final g = vPolySk(kTri);
  dotPt(g, 'M', 1.6, 0);
  final (e, val, why) = switch (kind) {
    0 => (vdot('AM', 'AB'), 3 * k * k ~/ 4, '${vv('AM')} = {${vv('AB')} + ${vv('AC')}/2}라 {|${vv('AB')}|² + ${vdot('AB', 'AC')}/2} = {${k * k} + ${k * k ~/ 2}/2}'),
    1 => (vdot('AB', 'BC'), -k * k ~/ 2, '${vv('AB')}와 ${vv('BC')}는 시점을 맞추면 이루는 각이 {2π/3}이라 $k × $k × (−{1/2})'),
    _ => (vdot('AM', 'BC'), 0, '정삼각형에서 중선 AM은 BC와 수직이라 내적은 0'),
  };
  final p = kind == 0
      ? numQ('한 변의 길이가 $k인 정삼각형 ABC에서 변 BC의 중점을 M이라 할 때, $e의 값은?', val, '$why = ${jyo('$val')}', figure: g.build())
      : gInt(r, '한 변의 길이가 $k인 정삼각형 ABC에서 변 BC의 중점을 M이라 할 때, $e의 값은?', val, [-val, k * k ~/ 2 == val.abs() ? k * k : k * k ~/ 2, val + k, -k * k], '$why = ${jyo(numText(val))}', figure: g.build(), choice: true);
  return _trig(p, '두 벡터의 시점이 다르면 평행이동해 시점을 맞춘 뒤 각을 재요. 중점은 {합/2}로 분해하면 이미 아는 내적으로 바뀌어요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final w = 2 * rnd(r, 1, 3), h = 2 * rnd(r, 1, 3);
  final good = -w * w + h * h ~/ 2;
  final bad1 = -w * w ~/ 2 + h * h;
  final bad2 = -good;
  if (good == 0 || bad1 == good) return _lv3Compare(r);
  final variant = r.nextInt(4);
  final g1 = '풀이 1: A(0, 0), B($w, 0), C($w, $h), D(0, $h), M($w, ${jira('${h ~/ 2})')} ${vv('AM')} = ($w, ${h ~/ 2}), ${vv('BD')} = (−$w, $h), 내적은 −${w * w} + ${h * h ~/ 2} = ${_ida(numText(good))}';
  final g2 = '풀이 2: ${vv('AM')} = ${vv('AB')} + {1/2}${vv('AD')}, ${vv('BD')} = ${vv('AD')} − ${jira(vv('AB'))} ${vdot('AB', 'AD')} = 0을 쓰면 −${w * w} + {1/2} × ${h * h} = ${_ida(numText(good))}';
  final b1 = '풀이 1: A(0, 0), B($w, 0), C($w, $h), D(0, $h), M(${w ~/ 2}, ${jira('$h)')} ${vv('AM')} = (${w ~/ 2}, $h), ${vv('BD')} = (−$w, $h), 내적은 −${w * w ~/ 2} + ${h * h} = ${_ida(numText(bad1))}';
  final b2 = '풀이 2: ${vv('AM')} = ${vv('AB')} + {1/2}${vv('AD')}, ${vv('BD')} = ${vv('AB')} − ${jira(vv('AD'))} ${vdot('AB', 'AD')} = 0을 쓰면 ${w * w} − {1/2} × ${h * h} = ${_ida(numText(bad2))}';
  final rect = [('A', 0.0, 0.0), ('B', w * 1.0, 0.0), ('C', w * 1.0, h * 1.0), ('D', 0.0, h * 1.0)];
  final g = vPolySk(rect);
  dotPt(g, 'M', w * 1.0, h / 2);
  return _compare('직사각형 ABCD에서 AB = $w, AD = $h이고 변 BC의 중점을 M이라 할 때, ${vdot('AM', 'BD')}의 값을', variant, (g1, g2), (b1, b2),
      _whys(numText(good), '좌표로 성분을 쓰든, 수직인 두 변 벡터로 분해하든 같은 값이 나와요.', 'M은 변 BC의 중점이라 ($w, ${jyo('${h ~/ 2})')} 변 CD의 중점으로 잘못 잡았어요.',
          '${vv('BD')}는 종점 D에서 시점 B를 빼서 ${vv('AD')} − ${jyo(vv('AB'))} 방향을 거꾸로 썼어요.'),
      '직사각형 · 정사각형은 좌표를 놓으면 성분 계산으로 끝나요. 좌표가 번거로우면 서로 수직인 두 변 벡터로 분해해 내적이 0인 항을 지워요.',
      figure: g.build());
}

ElemAdvancedItem h3VecLv3(Random r, int i) => switch (i % 3) { 0 => _lv3Hap(r), 1 => _lv3Solve(r), _ => _lv3Compare(r) };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Hap(Random r) {
  final want = _target(r);
  final a = _nzA(r), b = _nzA(r), c = rnd(r, -6, 6);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  final line = lineEqT(a, b, c);
  HapStmt make(int k, bool t) {
    switch (k) {
      case 0:
        final shown = t ? comp([a, b]) : comp([b, -a]);
        return (text: '벡터 $shown은 직선 $line의 법선벡터이다.'.replaceAll(')은', ')${gb(shown) ? '은' : '는'}'), truth: t,
            why: '법선벡터는 x, y의 계수를 차례로 쓴 ${jyo(comp([a, b]))} ${jeun(comp([b, -a]))} 방향벡터예요.');
      case 1:
        final shown = t ? comp([b, -a]) : comp([a, b]);
        return (text: '벡터 $shown은 직선 $line의 방향벡터이다.'.replaceAll(')은', ')${gb(shown) ? '은' : '는'}'), truth: t,
            why: '방향벡터는 법선벡터 ${jwa(comp([a, b]))} 수직인 ${jyo(comp([b, -a]))}');
      case 2:
        final m = Fr(-a, b);
        final shown = t ? m : -m;
        return (text: '직선 $line의 기울기는 ${shown.text}이다.', truth: t, why: '방향벡터 ${comp([b, -a])}에서 기울기는 y성분 ÷ x성분, 곧 ${jyo(m.text)}');
      default:
        final x0 = rnd(r, -3, 3);
        final onY = Fr(-(c + a * x0), b);
        final shown = t ? onY : onY + fi(1);
        return (text: '점 (${numText(x0)}, ${shown.text})은 직선 $line 위에 있다.'.replaceAll(')은', ')${gb('(${numText(x0)}, ${shown.text})') ? '은' : '는'}'),
            truth: t, why: 'x = ${jro(numText(x0))} 두면 y = ${jyo(onY.text)}');
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
  return _hap('직선 $line에 대하여', stmts, '일반형 ax + by + c = 0을 보면 법선벡터 (a, b)가 바로 보여요. 방향벡터는 그와 수직인 (b, −a), 기울기는 방향벡터의 y성분 ÷ x성분이에요.');
}

int _nzA(Random r) => sgnRnd(r, 1, 4);

ElemAdvancedItem _lv4Solve(Random r) {
  final (x, y, z) = pick(r, kTriples);
  final m = [r.nextBool() ? x : -x, r.nextBool() ? y : -y];
  final h = vRand(r, 3);
  final a = [m[0] - h[0], m[1] - h[1]], b = [m[0] + h[0], m[1] + h[1]];
  final k = 2 * rnd(r, 1, 5);
  final ans = z + k ~/ 2;
  final p = numQ('두 점 A${comp(a)}, B${comp(b)}에 대하여 |${vv('PA')} + ${vv('PB')}| = $k를 만족시키는 점 P가 있다. 원점 O에 대하여 OP의 최댓값은?'.replaceAll(' = $k를', ' = ${jeul('$k')}'),
      ans,
      '선분 AB의 중점을 M${jira(comp(m))} ${vv('PA')} + ${vv('PB')} = 2${jyo(vv('PM'))} |2${vv('PM')}| = ${jira('$k')} P는 중심 M, 반지름 ${k ~/ 2}인 원 위에 있어요. '
      'OM = ${jira('$z')} 최댓값은 $z + ${k ~/ 2} = ${jyo('$ans')}');
  return _trig(p, '두 벡터의 합 ${vv('PA')} + ${vv('PB')}가 나오면 중점 M으로 묶어 2${vv('PM')}로 바꿔요. 크기가 일정하면 원, 원 위의 점까지의 최대 · 최소는 중심까지 거리 ± 반지름이에요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  while (true) {
    final a1 = _nzA(r), b1 = _nzA(r), a2 = _nzA(r), b2 = _nzA(r);
    if (a1 * b2 - a2 * b1 == 0) continue;
    final n1 = [a1, b1], n2 = [a2, b2];
    final dd = vDot(n1, n2);
    if (dd == 0) continue;
    final good = Fr(dd * dd, vN2(n1) * vN2(n2));
    final u1 = [b1, -a1], u2 = [b2, -a2];
    final bad1 = Fr(vDot(n1, u2) * vDot(n1, u2), vN2(n1) * vN2(n2));
    final w1 = [a1, -b1];
    final bad2 = Fr(vDot(w1, u2) * vDot(w1, u2), vN2(n1) * vN2(n2));
    if (bad1 == good || bad2 == good) continue;
    final c1 = rnd(r, -5, 5), c2 = rnd(r, -5, 5);
    final variant = r.nextInt(4);
    final den = '${vN2(n1)} × ${vN2(n2)}';
    final g1 = '풀이 1: 두 법선벡터 ${comp(n1)}, ${comp(n2)}의 내적은 ${jira(numText(dd))} cos²θ = {${dd * dd}/$den} = ${_ida(good.text)}';
    final g2 = '풀이 2: 두 방향벡터 ${comp(u1)}, ${comp(u2)}의 내적은 ${jira(numText(vDot(u1, u2)))} cos²θ = {${dd * dd}/$den} = ${_ida(good.text)}';
    final s1 = '풀이 1: 첫 직선의 법선벡터 ${jwa(comp(n1))} 둘째 직선의 방향벡터 ${comp(u2)}의 내적은 ${jira(numText(vDot(n1, u2)))} cos²θ = {${vDot(n1, u2) * vDot(n1, u2)}/$den} = ${_ida(bad1.text)}';
    final s2 = '풀이 2: 두 방향벡터 ${comp(w1)}, ${comp(u2)}의 내적은 ${jira(numText(vDot(w1, u2)))} cos²θ = {${vDot(w1, u2) * vDot(w1, u2)}/$den} = ${_ida(bad2.text)}';
    return _compare('두 직선 ${lineEqT(a1, b1, c1)}, ${jga(lineEqT(a2, b2, c2))} 이루는 예각의 크기를 θ라 할 때, cos²θ의 값을', variant, (g1, g2), (s1, s2),
        _whys(good.text, '두 법선벡터가 이루는 각과 두 방향벡터가 이루는 각은 같아서 어느 쪽으로 해도 답이 같아요.',
            '법선벡터와 방향벡터를 섞어 썼어요. 그러면 cos²θ가 아니라 1 − cos²θ가 나와요.', '첫 직선의 방향벡터는 ${jyo(comp(u1))} ${jeun(comp(w1))} 법선벡터와 수직이 아니에요.'),
        '두 직선이 이루는 각은 「둘 다 법선벡터」나 「둘 다 방향벡터」로만 재요. 일반형이면 법선벡터가 바로 보여서 풀이 1이 빨라요.');
  }
}

ElemAdvancedItem h3VecLv4(Random r, int i) => switch (i % 3) { 0 => _lv4Hap(r), 1 => _lv4Solve(r), _ => _lv4Compare(r) };

final ElemAdvancedLadder h3VecLadder = ElemAdvancedLadder(
  unitId: 'h3-vec',
  treeId: '고3-벡터-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '성분 ㄱ·ㄴ·ㄷ · 평행사변형의 대각선 · 풀이 비교(|a⃗ + b⃗|)',
      summary: '성분으로 나타낸 벡터의 합 · 차 · 내적 · 평행을 ㄱ·ㄴ·ㄷ으로 판단하고, 평행사변형의 대각선을 벡터의 합으로 구하고, |a⃗ + b⃗|를 구한 두 풀이(성분 vs 내적 전개)를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 성분', '평행사변형의 대각선', '풀이 1 vs 풀이 2 크기 구하기'],
      seconds: 80,
      gen: h3VecLv2,
      guideSource: h3VecGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '내적 ㄱ·ㄴ·ㄷ · 정삼각형의 내적 · 풀이 비교(좌표 vs 분해)',
      summary: '크기와 내적으로 정해지는 값들을 ㄱ·ㄴ·ㄷ으로 판단하고, 정삼각형에서 시점을 맞춰 내적을 구하고, 직사각형의 내적을 구한 두 풀이(좌표 vs 분해)를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 내적', '정삼각형 · 중점의 내적', '풀이 1 vs 풀이 2 좌표 vs 분해'],
      seconds: 100,
      gen: h3VecLv3,
      guideSource: h3VecGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '직선 ㄱ·ㄴ·ㄷ · 벡터로 나타낸 자취 · 풀이 비교(법선벡터 vs 방향벡터)',
      summary: '직선의 법선벡터 · 방향벡터 · 기울기를 ㄱ·ㄴ·ㄷ으로 판단하고, |PA⃗ + PB⃗|가 일정한 점의 자취로 최댓값을 구하고, 두 직선이 이루는 각을 구한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 직선', '벡터로 나타낸 자취', '풀이 1 vs 풀이 2 두 직선이 이루는 각'],
      seconds: 120,
      gen: h3VecLv4,
      guideSource: h3VecGuideLv4,
    ),
  ],
);
