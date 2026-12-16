/// 고3 「공간도형과 공간좌표」 심화 사다리 Lv 2~4(응용 · 심화 Lv1 · 심화 Lv2). 최상위(Lv 5)는 나중에 [ElemAdvancedLevel.challenge] 단계로 덧붙인다.
///
/// - Lv 2 응용: 정육면체의 위치 관계 ㄱ·ㄴ·ㄷ, 대각선과 겉넓이로 모서리 합, 「풀이 1 vs 풀이 2」 직육면체의 대각선(피타고라스 두 번 vs 좌표).
/// - Lv 3 심화 Lv1: 삼수선 ㄱ·ㄴ·ㄷ, 수직인 세 모서리의 사면체, 「풀이 1 vs 풀이 2」 이면각(정사영 넓이 vs 삼수선).
/// - Lv 4 심화 Lv2: 구 ㄱ·ㄴ·ㄷ, 세 좌표평면에 접하는 구, 「풀이 1 vs 풀이 2」 구의 단면(피타고라스 vs 대입).
///
/// 틀린 풀이는 늘 참값과 다른 값을 내도록 만든다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_space_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_geo_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_space.dart';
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

const String _cube = '정육면체 ABCD-EFGH';

// ───────────────────────── Lv 2 ─────────────────────────

const List<String> _rels = ['서로 평행하다', '한 점에서 만난다', '꼬인 위치에 있다'];
const List<String> _lines = ['AB', 'BC', 'CD', 'DA', 'EF', 'FG', 'GH', 'HE', 'AE', 'BF', 'CG', 'DH', 'AC', 'BD', 'EG', 'FH', 'AF', 'BE', 'DG', 'CH', 'AH', 'DE', 'BG', 'CF'];

ElemAdvancedItem _lv2Hap(Random r) {
  final want = _target(r);
  final p = boxPts(1, 1, 1);
  final used = <String>{};
  HapStmt make(bool t) {
    while (true) {
      final a = pick(r, _lines), b = pick(r, _lines);
      if (a == b || used.contains('$a$b')) continue;
      final rel = relLines(p, a, b);
      final shown = t ? rel : (rel + 1 + r.nextInt(2)) % 3;
      used.add('$a$b');
      final why = switch (rel) {
        0 => '두 직선은 방향이 같아 평행해요.',
        1 => '두 직선은 한 평면 위에서 만나요.',
        _ => '두 직선은 한 평면 위에 있지 않고 만나지도 않아 꼬인 위치예요.',
      };
      return (text: '두 직선 ${jwa(a)} ${jeun(b)} ${_rels[shown]}.', truth: t, why: why);
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(want[j])];
  return _hap('$_cube에서', stmts, '두 직선이 같은 면(또는 같은 대각 단면) 위에 있는지 먼저 봐요. 한 평면 위에 없으면 꼬인 위치, 같은 평면 위면 평행인지 만나는지만 가려요.',
      figure: boxFig(1, 1, 1));
}

ElemAdvancedItem _lv2Solve(Random r) {
  final (w, d, h, l) = pick(r, kQuads);
  final k = rnd(r, 1, 2);
  final s = 2 * (w * d + d * h + h * w) * k * k;
  final ans = (w + d + h) * k;
  final p = numQ('직육면체 ABCD-EFGH의 대각선 AG의 길이가 ${l * k}이고 겉넓이가 $s일 때, 세 모서리 AB, AD, AE의 길이의 합은?', ans,
      'AB = a, AD = b, AE = c라 하면 a² + b² + c² = ${jgo('${l * l * k * k}')} 2(ab + bc + ca) = ${jyo('$s')} '
      '(a + b + c)² = ${l * l * k * k} + $s = ${jira('${ans * ans}')} a + b + c = ${jyo('$ans')}',
      figure: boxFig(w, d, h));
  return _trig(p, '대각선은 제곱의 합, 겉넓이는 두 개씩 곱의 합이에요. 둘을 더하면 (a + b + c)²이 돼요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  while (true) {
    final w = rnd(r, 1, 6), d = rnd(r, 1, 6), h = rnd(r, 1, 6);
    final eg = w * w + d * d, good = eg + h * h;
    final variant = r.nextInt(4);
    final ans = rad(good);
    final bad1v = '${rad(eg)} + $h';
    if (isqrt(eg) != null) continue;
    final g1 = '풀이 1: 직각삼각형 EFG에서 EG² = ${w * w} + ${jgo('${d * d}')} 직각삼각형 AEG에서 AG = √{$eg + ${h * h}} = ${_ida(ans)}';
    final g2 = '풀이 2: E를 원점, A(0, 0, $h), G($w, $d, 0)으로 놓으면 AG = √{${w * w} + ${d * d} + ${h * h}} = ${_ida(ans)}';
    final b1 = '풀이 1: 직각삼각형 EFG에서 EG = ${jira(rad(eg))} AG = EG + AE = ${_ida(bad1v)}';
    final b2 = '풀이 2: E를 원점, A(0, 0, $h), G($w, $d, $h)로 놓으면 AG = √{${w * w} + ${d * d}} = ${_ida(rad(eg))}';
    return _compare('직육면체 ABCD-EFGH에서 AB = $w, AD = $d, AE = $h일 때, 대각선 AG의 길이를', variant, (g1, g2), (b1, b2),
        _whys(ans, '피타고라스 정리를 두 번 쓰든 좌표를 놓든 같은 값이 나와요.', '빗변은 두 변의 길이의 합이 아니에요. 각 AEG가 직각이니 피타고라스 정리를 써야 해요.',
            'G는 밑면 위의 점이라 z좌표가 0이에요. 높이를 G에도 주면 높이 차이가 사라져요.'),
        '직육면체의 대각선은 √{(가로)² + (세로)² + (높이)²}이에요. 좌표를 놓을 땐 꼭짓점이 윗면인지 밑면인지부터 확인해요.',
        figure: boxFig(w, d, h, segs: const [('A', 'G')]));
  }
}

ElemAdvancedItem h3SpaceLv2(Random r, int i) => switch (i % 3) { 0 => _lv2Hap(r), 1 => _lv2Solve(r), _ => _lv2Compare(r) };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Hap(Random r) {
  final want = _target(r);
  final w = rnd(r, 1, 6), d = rnd(r, 1, 6), h = rnd(r, 1, 6);
  final pts = <String, List<int>>{'A': [0, 0, 0], 'B': [w, 0, 0], 'C': [w, d, 0], 'D': [0, d, 0], 'P': [0, 0, h]};
  List<int> v(String s) => [for (var k = 0; k < 3; k++) pts[s[1]]![k] - pts[s[0]]![k]];
  int dot(String a, String b) {
    final x = v(a), y = v(b);
    return x[0] * y[0] + x[1] * y[1] + x[2] * y[2];
  }

  final pool = <HapStmt>[];
  const perpWhy = {
    'PB BC': ('PA ⊥ (평면), AB ⊥ BC라 삼수선의 정리로 PB ⊥ BC예요.', ''),
    'PD CD': ('PA ⊥ (평면), AD ⊥ CD라 삼수선의 정리로 PD ⊥ CD예요.', ''),
    'PC BC': ('', 'PB ⊥ BC인데 PC는 PB와 다른 직선이라 BC와 수직이 아니에요.'),
    'PC BD': ('AB = AD인 정사각형이라 AC ⊥ BD이고, 삼수선의 정리로 PC ⊥ BD예요.', 'AB ≠ AD라 AC와 BD가 수직이 아니어서 PC ⊥ BD가 아니에요.'),
    'PB CD': ('', 'CD는 AB와 평행해서 PB와 이루는 각이 각 PBA와 같아요. 직각이 아니에요.'),
    'PA BD': ('PA ⊥ (평면)이라 평면 위의 모든 직선과 수직이에요.', ''),
  };
  for (final e in perpWhy.entries) {
    final [a, b] = e.key.split(' ');
    final t = dot(a, b) == 0;
    pool.add((text: '$a ⊥ $b이다.', truth: t, why: t ? e.value.$1 : e.value.$2));
  }
  final s2 = h * h + w * w;
  pool.add((text: '점 P와 직선 BC 사이의 거리는 ${rad(s2)}이다.', truth: true, why: 'PB ⊥ BC라 거리는 PB = √{${h * h} + ${w * w}} = ${jyo(rad(s2))}'));
  pool.add((text: '점 P와 직선 CD 사이의 거리는 ${rad(h * h + w * w + d * d)}이다.', truth: false, why: 'PD ⊥ CD라 거리는 PD = ${jyo(rad(h * h + d * d))}'));
  final trues = [for (final s in pool) if (s.truth) s]..shuffle(r);
  final falses = [for (final s in pool) if (!s.truth) s]..shuffle(r);
  if (want.where((t) => t).length > trues.length || want.where((t) => !t).length > falses.length) return _lv3Hap(r);
  var ti = 0, fi = 0;
  final stmts = [for (final t in want) t ? trues[ti++] : falses[fi++]];
  final g = rectP(w, d, h);
  return _hap('직사각형 ABCD에서 AB = $w, AD = ${jgo('$d')} 평면 ABCD 밖의 점 P에 대하여 PA ⊥ (평면 ABCD), PA = $h일 때,', stmts,
      '평면 밖 한 점에서 평면에 내린 수선이 보이면 삼수선의 정리부터 떠올려요. 밑면에서 직각인 곳(AB ⊥ BC, AD ⊥ CD)이 곧 공중에서도 직각이에요.',
      figure: g.build());
}

ElemAdvancedItem _lv3Solve(Random r) {
  while (true) {
    final p = 2 * rnd(r, 1, 4), q = rnd(r, 1, 8), s = 2 * rnd(r, 1, 4);
    final s4 = p * p * q * q + q * q * s * s + s * s * p * p;
    if (s4 % 4 != 0) continue;
    final s2 = s4 ~/ 4;
    final pr = numQ('사면체 OABC에서 세 모서리 OA, OB, OC가 서로 수직이고 OA = $p, OB = $q, OC = $s일 때, 삼각형 ABC의 넓이를 S라 하자. S²의 값은?', s2,
        'O에서 AB에 내린 수선의 발을 H라 하면 OC ⊥ (평면 OAB)라 삼수선의 정리로 CH ⊥ AB예요. AB² = ${jgo('${p * p + q * q}')} OH² = ${Fr(p * p * q * q, p * p + q * q).text}, CH² = ${s * s} + OH²라 '
        'S² = {1/4}AB² × CH² = {1/4}(${p * p * q * q} + ${q * q * s * s} + ${s * s * p * p}) = ${jyo('$s2')}');
    return _trig(pr, '수직인 세 모서리가 보이면 삼수선의 정리로 높이 CH를 찾아요. 결과는 S² = (세 직각삼각형 넓이의 제곱의 합)으로 정리돼요.');
  }
}

ElemAdvancedItem _lv3Compare(Random r) {
  final w = rnd(r, 1, 5), h = rnd(r, 1, 5);
  final good = Fr(w * w, w * w + 2 * h * h);
  final bad1 = Fr(w * w, w * w + h * h);
  final bad2 = Fr(2 * h * h, w * w + 2 * h * h);
  final variant = r.nextInt(4);
  final s2 = Fr(w * w * (w * w + 2 * h * h), 4);
  final g1 = '풀이 1: 삼각형 AFH의 정사영은 EFH이고 넓이는 ${jgo(Fr(w * w, 2).text)} 삼각형 AFH의 넓이의 제곱은 ${jira(s2.text)} cos²θ = {(${Fr(w * w, 2).text})²/${s2.text}} = ${_ida(good.text)}';
  final g2 = '풀이 2: FH의 중점 M에서 EM ⊥ FH, AM ⊥ FH라 θ는 각 AME이고 EM² = ${Fr(w * w, 2).text}, AM² = ${jira((Fr(w * w, 2) + Fr(h * h)).text)} cos²θ = {EM²/AM²} = ${_ida(good.text)}';
  final b1 = '풀이 1: θ를 각 AFE로 보면 EF = $w, AF² = ${jira('${w * w + h * h}')} cos²θ = {EF²/AF²} = ${_ida(bad1.text)}';
  final b2 = '풀이 2: FH의 중점 M에서 θ를 각 MAE로 보면 cos²θ = {AE²/AM²} = ${_ida(bad2.text)}';
  final sk = boxSk(w, w, h)..seg('A', 'F')..seg('A', 'H')..dash('F', 'H');
  return _compare('밑면이 한 변의 길이가 $w인 정사각형이고 높이가 $h인 직육면체 ABCD-EFGH에서 평면 AFH와 평면 EFGH가 이루는 각의 크기를 θ라 할 때, cos²θ의 값을', variant, (g1, g2), (b1, b2),
      _whys(good.text, '넓이의 비로 재든 교선에 수직인 두 선분으로 재든 같은 값이에요.', '각 AFE는 교선 FH와 수직인 두 선분이 만드는 각이 아니라 이면각이 아니에요.',
          '이면각은 교선 위의 점 M에서 재야 해요. 꼭짓점 A에서 잰 각은 θ가 아니라 그 나머지 각이에요.'),
      '이면각은 「교선에 수직인 두 선분」으로 재거나, 정사영 넓이의 비 cos θ = {S′/S}로 재요. 삼수선의 정리가 교선에 수직인 선분을 찾아 줘요.',
      figure: sk.build());
}

ElemAdvancedItem h3SpaceLv3(Random r, int i) => switch (i % 3) { 0 => _lv3Hap(r), 1 => _lv3Solve(r), _ => _lv3Compare(r) };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Hap(Random r) {
  final want = _target(r);
  final c = [sgnRnd(r, 1, 5), sgnRnd(r, 1, 5), sgnRnd(r, 1, 5)];
  final rr = rnd(r, 2, 6);
  final eq = sphGenT(-2 * c[0], -2 * c[1], -2 * c[2], c[0] * c[0] + c[1] * c[1] + c[2] * c[2] - rr * rr);
  final pool = <HapStmt>[
    (text: '중심의 좌표는 ${p3(c)}이다.', truth: true, why: '${jro(sphT(c, rr * rr))} 바꾸면 중심은 ${jyo(p3(c))}'),
    (text: '중심의 좌표는 ${p3([-c[0], -c[1], -c[2]])}이다.', truth: false, why: '일차항 계수의 반에 부호를 바꾼 ${jira(p3(c))} 중심이 아니에요.'),
    (text: '반지름의 길이는 $rr이다.', truth: true, why: '우변이 ${jira('${rr * rr}')} 반지름은 ${jyo('$rr')}'),
    (text: '반지름의 길이는 ${rr * rr}이다.', truth: false, why: '${jeun(rr * rr)} 반지름의 제곱이에요.'),
    (text: '이 구는 xy평면과 만난다.', truth: c[2].abs() <= rr, why: '중심과 xy평면 사이의 거리 ${jga('${c[2].abs()}')} 반지름 ${c[2].abs() <= rr ? '$rr 이하라 만나요.' : '${jeul('$rr')} 넘어서 만나지 않아요.'}'),
    (text: '이 구는 yz평면에 접한다.', truth: c[0].abs() == rr, why: '중심과 yz평면 사이의 거리 ${jga('${c[0].abs()}')} 반지름 ${jwa('$rr')} ${c[0].abs() == rr ? '같아서 접해요.' : '달라서 접하지 않아요.'}'),
  ];
  final trues = [for (final s in pool) if (s.truth) s]..shuffle(r);
  final falses = [for (final s in pool) if (!s.truth) s]..shuffle(r);
  if (want.where((t) => t).length > trues.length || want.where((t) => !t).length > falses.length) return _lv4Hap(r);
  var ti = 0, fi = 0;
  final stmts = [for (final t in want) t ? trues[ti++] : falses[fi++]];
  return _hap('구 $eq에 대하여', stmts, '일반형이 나오면 완전제곱식으로 바꿔 중심과 반지름부터 적어 둬요. 좌표평면과의 관계는 「중심과 평면 사이 거리」와 반지름의 비교예요.');
}

ElemAdvancedItem _lv4Solve(Random r) {
  while (true) {
    final p = rnd(r, 1, 7), q = rnd(r, 1, 7), s = rnd(r, 1, 7);
    final sum = p + q + s, sq = p * p + q * q + s * s;
    if (sum * sum <= 2 * sq) continue;
    final pr = numQ('점 ${jeul(p3([p, q, s]))} 지나고 세 좌표평면에 모두 접하는 두 구의 반지름의 길이를 각각 r₁, r₂라 할 때, r₁ + r₂의 값은?', sum,
        '점이 x, y, z > 0인 쪽에 있으니 중심은 (t, t, t), 반지름은 t예요. (t − $p)² + (t − $q)² + (t − $s)² = t²을 정리하면 2t² − ${2 * sum}t + $sq = 0이고, '
        '두 근의 합이 r₁ + r₂라 ${jyo('$sum')}');
    return _trig(pr, '세 좌표평면에 접하는 구는 중심이 (t, t, t) 꼴(부호는 점이 있는 쪽)이고 반지름이 |t|예요. 두 구를 다 구하지 말고 근과 계수의 관계로 끝내요.');
  }
}

ElemAdvancedItem _lv4Compare(Random r) {
  while (true) {
    final c = [rnd(r, -4, 4), rnd(r, -4, 4), sgnRnd(r, 1, 4)];
    final rr = rnd(r, c[2].abs() + 1, 8);
    final dd = c[2].abs();
    final good = rr * rr - dd * dd;
    final bad1 = (rr - dd) * (rr - dd);
    final bad2 = rr * rr - 2 * dd * dd;
    if (bad2 <= 0 || bad2 == good || bad1 == good) continue;
    final variant = r.nextInt(4);
    final eq = sphT(c, rr * rr);
    final g1 = '풀이 1: 중심과 xy평면 사이의 거리가 ${jira('$dd')} 단면 원의 반지름의 제곱은 ${rr * rr} − ${dd * dd} = ${jgo('$good')} 넓이는 π × $good = ${_ida('$goodπ')}';
    final g2 = '풀이 2: z = 0을 넣으면 ${_sq2('x', c[0])} + ${_sq2('y', c[1])} = ${rr * rr} − ${c[2] * c[2]} = ${jira('$good')} 넓이는 π × $good = ${_ida('$goodπ')}';
    final b1 = '풀이 1: 중심과 xy평면 사이의 거리가 ${jira('$dd')} 단면 원의 반지름은 $rr − $dd = ${jgo('${rr - dd}')} 넓이는 π × $bad1 = ${_ida('$bad1π')}';
    final b2 = '풀이 2: z = 0을 넣으면 ${_sq2('x', c[0])} + ${_sq2('y', c[1])} = ${rr * rr} − 2 × ${c[2] * c[2]} = ${jira('$bad2')} 넓이는 π × $bad2 = ${_ida('$bad2π')}';
    return _compare('구 ${jwa(eq)} xy평면이 만나서 생기는 원의 넓이를', variant, (g1, g2), (b1, b2),
        _whys('$goodπ', '피타고라스 정리로 재든 z = 0을 대입하든 같은 원이 나와요.', '단면 원의 반지름은 r − d가 아니라 √{r² − d²}예요. 반지름, 거리, 단면 반지름이 직각삼각형을 이뤄요.',
            'z = 0을 넣으면 ${_sq2('0', c[2])} = ${jga('${c[2] * c[2]}')} 한 번만 빠져요.'),
        '평면으로 자른 단면은 「중심에서 평면까지 거리 d」를 먼저 구하고 √{r² − d²}로 끝내요. 좌표평면이면 그냥 대입해도 빨라요.');
  }
}

String _sq2(String v, int a) => a == 0 ? '$v²' : (a > 0 ? '($v − $a)²' : '($v + ${-a})²');

ElemAdvancedItem h3SpaceLv4(Random r, int i) => switch (i % 3) { 0 => _lv4Hap(r), 1 => _lv4Solve(r), _ => _lv4Compare(r) };

final ElemAdvancedLadder h3SpaceLadder = ElemAdvancedLadder(
  unitId: 'h3-space',
  treeId: '고3-공간-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '위치 관계 ㄱ·ㄴ·ㄷ · 대각선과 겉넓이 · 풀이 비교(직육면체의 대각선)',
      summary: '정육면체 위 두 직선의 위치 관계를 ㄱ·ㄴ·ㄷ으로 판단하고, 대각선과 겉넓이로 모서리의 합을 구하고, 직육면체의 대각선을 구한 두 풀이(피타고라스 두 번 vs 좌표)를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 위치 관계', '대각선과 겉넓이', '풀이 1 vs 풀이 2 직육면체의 대각선'],
      seconds: 80,
      gen: h3SpaceLv2,
      guideSource: h3SpaceGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '삼수선 ㄱ·ㄴ·ㄷ · 수직인 세 모서리 · 풀이 비교(이면각)',
      summary: '평면 밖의 점과 직사각형에서 수직 관계를 ㄱ·ㄴ·ㄷ으로 판단하고, 세 모서리가 서로 수직인 사면체의 넓이를 구하고, 이면각을 구한 두 풀이(정사영 넓이 vs 삼수선)를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 삼수선', '수직인 세 모서리의 사면체', '풀이 1 vs 풀이 2 이면각'],
      seconds: 100,
      gen: h3SpaceLv3,
      guideSource: h3SpaceGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '구 ㄱ·ㄴ·ㄷ · 세 좌표평면에 접하는 구 · 풀이 비교(구의 단면)',
      summary: '구의 일반형에서 중심 · 반지름 · 좌표평면과의 관계를 ㄱ·ㄴ·ㄷ으로 판단하고, 세 좌표평면에 접하는 두 구의 반지름의 합을 구하고, 구의 단면 넓이를 구한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 구', '세 좌표평면에 접하는 구', '풀이 1 vs 풀이 2 구의 단면'],
      seconds: 120,
      gen: h3SpaceLv4,
      guideSource: h3SpaceGuideLv4,
    ),
  ],
);
