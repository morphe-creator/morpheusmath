/// 고3 「기하」(이차곡선 · 평면벡터 · 공간도형과 공간좌표) 공용 도구: 벡터 표기, 받침 조사, 보기 정리, 도형 그림.
///
/// 표기 규칙(교과서 · 모의고사와 같음)
/// - 벡터는 글자 뒤에 화살표 결합 문자(U+20D7)를 붙여 `a⃗` · `AB⃗`로 쓴다. 화면에서는 [elemMathText]가 글자 전체 위에 화살표를 긋는다.
///   크기는 `|a⃗|`, 내적은 `a⃗ · b⃗`, 성분은 `a⃗ = (2, −1)`로 쓴다.
/// - 이차곡선은 쌓은 분수로 `{x²/25} + {y²/9} = 1`, 평행이동은 `{(x − 1)²/25}`처럼 쓴다. 근호는 `√{n}`, 각은 `π` 또는 `60°`로 쓴다.
/// - 분수 정답은 기약분수만, 문제 끝에 「(기약분수로)」를 붙인다. 깔끔한 수(정수 · 정돈된 분수 · 깔끔한 근호)만 쓴다.
/// - 보기가 모두 크기를 비교할 수 있는 실수면 작은 값부터 오름차순으로 놓고(정답 번호가 한쪽에 몰리지 않게 오답을 골라 위치를 고르게),
///   식 · 좌표 · 문장 보기는 섞는다. 합답형(ㄱ · ㄴ · ㄷ)과 풀이 비교는 순서를 고정한다.
/// - 문제 · 보기는 `~다.` · `~은?` 꼴, 풀이는 해요체. 문제 그림에는 문제 글에 있는 것만 넣고, 보조선 · 수선의 발 · 초점 연결선 · 답이 보이는
///   표시는 채점 뒤 해설 그림([ElemProblem.solutionFigure])에만 넣는다.
/// - 이 도구는 고1 [high1_line_kit]만 쓴다(다른 고3 단원 도구에 기대지 않아 따로 반영할 수 있다).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/high1_line_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

export 'package:morpheusmath/features/math_training/elementary/data/high1_line_kit.dart';

// ───────────────────────── 벡터 표기 ─────────────────────────

/// 벡터 화살표(결합 문자). 글자 바로 뒤에 붙인다.
const String kVecArrow = '\u20D7';

/// 벡터 글: vv('a') → a⃗, vv('AB') → AB⃗.
String vv(String name) => '$name$kVecArrow';

/// 벡터의 크기 글: |a⃗|.
String vabs(String name) => '|${vv(name)}|';

/// 내적 글: a⃗ · b⃗.
String vdot(String a, String b) => '${vv(a)} · ${vv(b)}';

/// 성분 글: (2, −1) · (1, 0, −3).
String comp(List<int> c) => '(${c.map(numText).join(', ')})';

/// 분수 성분 글.
String compF(List<Fr> c) => '(${c.map((f) => f.text).join(', ')})';

/// 계수가 붙은 벡터 항: (2, 'a') → 2a⃗, (−1, 'b') → −b⃗, (1, 'a') → a⃗.
String vterm(int k, String name) => k == 1 ? vv(name) : (k == -1 ? '−${vv(name)}' : '${numText(k)}${vv(name)}');

/// 일차결합 글: [(2, 'a'), (−3, 'b')] → 2a⃗ − 3b⃗ (0 계수는 뺀다).
String vlin(List<(int, String)> terms) {
  final out = StringBuffer();
  for (final (k, n) in terms) {
    if (k == 0) continue;
    if (out.isEmpty) {
      out.write(vterm(k, n));
    } else {
      out.write(k > 0 ? ' + ${vterm(k, n)}' : ' − ${vterm(-k, n)}');
    }
  }
  return out.isEmpty ? '0⃗' : out.toString();
}

/// 분수 계수 일차결합 글.
String vlinF(List<(Fr, String)> terms) {
  final out = StringBuffer();
  for (final (k, n) in terms) {
    if (k.isZero) continue;
    final neg = k.n < 0;
    final a = neg ? -k : k;
    final body = a == fi(1) ? vv(n) : '${a.text}${vv(n)}';
    if (out.isEmpty) {
      out.write(neg ? '−$body' : body);
    } else {
      out.write(neg ? ' − $body' : ' + $body');
    }
  }
  return out.toString();
}

// ───────────────────────── 받침 조사 ─────────────────────────

/// 읽는 소리의 끝소리: 'T' 받침(ㄹ 아님) · 'R' ㄹ 받침 · 'F' 받침 없음 · null 모름.
/// 벡터 화살표는 소리가 없어 앞 글자를 본다(AB⃗ 「에이비」). 프라임 F' 「에프 프라임」은 받침 ㅁ,
/// 분수 {a/b}는 「b분의 a」라 분자의 끝소리, 괄호는 안쪽 끝, 수는 끝자리, 각 60° 「도」, cm 「센티미터」.
String? _gt(String x) {
  final t = x.trimRight();
  if (t.isEmpty) return null;
  final c = t[t.length - 1];
  if (RegExp(r'\d\s?(m|cm|km|mm)$').hasMatch(t)) return 'F';
  if (c == kVecArrow) return _gt(t.substring(0, t.length - 1));
  if (c == "'") return 'T';
  if (c == ')') {
    var d = 0, i = t.length - 1;
    for (; i >= 0; i--) {
      if (t[i] == ')') d++;
      if (t[i] == '(') {
        d--;
        if (d == 0) break;
      }
    }
    if (i > 0) {
      final inner = t.substring(i);
      final p = t[i - 1];
      final cu = p.codeUnitAt(0);
      if (p == ' ' && RegExp(r'[≤≥<>≠=]|은 |는 ').hasMatch(inner)) return _gt(t.substring(0, i - 1));
      if (((cu >= 0xAC00 && cu <= 0xD7A3) || p == '」') && RegExp('[가-힣]').hasMatch(inner)) return _gt(t.substring(0, i));
    }
    return _gt(t.substring(0, t.length - 1));
  }
  if (c == '}') {
    var d = 0, i = t.length - 1;
    for (; i >= 0; i--) {
      if (t[i] == '}') d++;
      if (t[i] == '{') {
        d--;
        if (d == 0) break;
      }
    }
    if (i < 0) return null;
    final inner = t.substring(i + 1, t.length - 1);
    if (t.substring(0, i).endsWith('^')) return 'T';
    var dd = 0, sl = -1;
    for (var q = 0; q < inner.length; q++) {
      if (inner[q] == '{') dd++;
      if (inner[q] == '}') dd--;
      if (inner[q] == '/' && dd == 0) sl = q;
    }
    return _gt(sl >= 0 ? inner.substring(0, sl) : inner);
  }
  if ('²³⁴⁵⁶⁷⁸⁹⁰¹ⁿᵐ'.contains(c)) return 'T';
  if ('□○|'.contains(c)) return 'F';
  if ('0123456789'.contains(c)) return '178'.contains(c) ? 'R' : ('036'.contains(c) ? 'T' : 'F');
  if ('πθ°α'.contains(c)) return 'F';
  if ('β'.contains(c)) return 'F';
  if (c == '」') return _gt(t.substring(0, t.length - 1));
  if ('lrLR'.contains(c)) return 'R';
  if ('mnMN'.contains(c)) return 'T';
  if (RegExp('[A-Za-z]').hasMatch(c)) return 'F';
  final cu = c.codeUnitAt(0);
  if (cu >= 0xAC00 && cu <= 0xD7A3) {
    final k = (cu - 0xAC00) % 28;
    return k == 0 ? 'F' : (k == 8 ? 'R' : 'T');
  }
  return null;
}

/// 받침이 있는가(읽는 소리 기준).
bool gb(Object w) {
  final r = _gt('$w');
  return r == 'T' || r == 'R';
}

/// 「…이에요.」 · 「…예요.」(마침표까지).
String jyo(Object w) => '$w${gb(w) ? '이에요' : '예요'}.';
String jeun(Object w) => '$w${gb(w) ? '은' : '는'}';
String jga(Object w) => '$w${gb(w) ? '이' : '가'}';
String jeul(Object w) => '$w${gb(w) ? '을' : '를'}';
String jwa(Object w) => '$w${gb(w) ? '과' : '와'}';
String jro(Object w) => '$w${gb(w) && _gt('$w') != 'R' ? '으로' : '로'}';

/// 식 · 수 뒤의 이라 · 이고 · 이면은 온전한 꼴. 한글 낱말 뒤만 받침에 따라 줄인다.
bool _full(Object w) {
  final t = '$w'.trimRight();
  if (t.isEmpty) return true;
  final c = t.codeUnitAt(t.length - 1);
  return !(c >= 0xAC00 && c <= 0xD7A3) || gb(w);
}

String jira(Object w) => '$w${_full(w) ? '이라' : '라'}';
String jgo(Object w) => '$w${_full(w) ? '이고' : '고'}';
String jmyeon(Object w) => '$w${_full(w) ? '이면' : '면'}';

// ───────────────────────── 수 글 ─────────────────────────

/// k√m 글(정리): radK(2, 3) → 2√{3}, radK(3, 4) → 6.
String radK(int k, int m) => k < 0 ? '−${rad(k * k * m)}' : rad(k * k * m);

/// {k√m / d} 글(기약): radQ(3, 2, 2) → {3√{2}/2}. m = 1이면 분수.
String radQ(int k, int m, int d) {
  if (k < 0) return '−${radQ(-k, m, d)}';
  return radFrac(k, m, d);
}

/// 각 글(호도법): (1, 3) → {π/3}, (2, 3) → {2π/3}, (1, 1) → π.
String piT(int n, int d) {
  final g = gcd(n, d);
  n ~/= g;
  d ~/= g;
  final top = n == 1 ? 'π' : '$nπ';
  return d == 1 ? top : '{$top/$d}';
}

/// 보기 글의 크기(실수로 읽을 수 있을 때만): 정수 · 소수 · {a/b} · k√{m} · {k√{m}/d} · kπ · {kπ/d} · 60°.
double? choiceValue(String raw) {
  var s = raw.trim().replaceAll(' ', '');
  var sign = 1.0;
  if (s.startsWith('−') || s.startsWith('-')) {
    sign = -1;
    s = s.substring(1);
  }
  if (s.isEmpty) return null;
  if (s.endsWith('°')) {
    final v = double.tryParse(s.substring(0, s.length - 1));
    return v == null ? null : sign * v * pi / 180;
  }
  double? atom(String a) {
    if (a.isEmpty) return null;
    final m1 = RegExp(r'^(\d*)√\{(\d+)\}$').firstMatch(a);
    if (m1 != null) return (m1[1]!.isEmpty ? 1 : int.parse(m1[1]!)) * sqrt(int.parse(m1[2]!));
    final m2 = RegExp(r'^(\d*)π$').firstMatch(a);
    if (m2 != null) return (m2[1]!.isEmpty ? 1 : int.parse(m2[1]!)) * pi;
    if (RegExp(r'^\d+(\.\d+)?$').hasMatch(a)) return double.parse(a);
    return null;
  }

  final f = RegExp(r'^\{(.+)/(\d+)\}$').firstMatch(s);
  if (f != null) {
    final top = atom(f[1]!);
    if (top == null) return null;
    return sign * top / int.parse(f[2]!);
  }
  final v = atom(s);
  return v == null ? null : sign * v;
}

bool _isPlainFraction(String s) => RegExp(r'^−?\{\d+/\d+\}$').hasMatch(s.trim());

/// 오답 후보를 늘리는 이웃 값(정답 글의 꼴에 맞춰): 정수 ±1~6, 분수 분모 단위, 근호 계수 ±1 · ±2, 각 표준값.
List<String> _neighbors(String ans) {
  final s = ans.trim();
  final neg = s.startsWith('−');
  final body = neg ? s.substring(1) : s;
  final out = <String>[];
  final iv = int.tryParse(body);
  if (iv != null) {
    final n = neg ? -iv : iv;
    for (final d in const [1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6]) {
      out.add(numText(n + d));
    }
    return out;
  }
  final fm = RegExp(r'^\{(\d+)/(\d+)\}$').firstMatch(body);
  if (fm != null) {
    final a = Fr(int.parse(fm[1]!) * (neg ? -1 : 1), int.parse(fm[2]!));
    for (final k in const [1, -1, 2, -2, 3, -3, 4, -4]) {
      out.add((a + Fr(k, a.d)).text);
    }
    out.add((a * fi(2)).text);
    out.add((a + fi(1)).text);
    out.add((a - fi(1)).text);
    return out;
  }
  final rm = RegExp(r'^(\d*)√\{(\d+)\}$').firstMatch(body);
  if (rm != null) {
    final k = (rm[1]!.isEmpty ? 1 : int.parse(rm[1]!)) * (neg ? -1 : 1), m = int.parse(rm[2]!);
    for (final d in const [1, -1, 2, -2, 3, -3]) {
      if (k + d != 0) out.add(radK(k + d, m));
    }
    out.add(numText(k * k * m));
    return out;
  }
  final qm = RegExp(r'^\{(\d*)√\{(\d+)\}/(\d+)\}$').firstMatch(body);
  if (qm != null) {
    final k = qm[1]!.isEmpty ? 1 : int.parse(qm[1]!), m = int.parse(qm[2]!), d = int.parse(qm[3]!);
    for (final dk in const [1, -1, 2, -2, 3]) {
      if (k + dk > 0) out.add(radQ(k + dk, m, d));
    }
    out.add(radQ(k, m, d * 2));
    out.add(radK(k, m));
    return out;
  }
  if (body.contains('π')) {
    return const ['{π/6}', '{π/4}', '{π/3}', '{π/2}', '{2π/3}', '{3π/4}', '{5π/6}', 'π'];
  }
  if (body.endsWith('°')) {
    return const ['15°', '30°', '45°', '60°', '75°', '90°', '120°', '135°', '150°'];
  }
  return out;
}

/// 해설 그림을 붙인 같은 문항(없으면 그대로).
ElemProblem withSol(ElemProblem p, ElemFigure? solution) => solution == null ? p : p.withSolution(solution);

/// 5지선다(정리 규칙 포함).
/// - 보기 다섯 개가 모두 실수로 읽히면(서로 다른 값) 작은 값부터 오름차순. 정답이 몇 번째에 올지는 [r]로 고르게 정하고,
///   그 위치에 맞게 정답보다 작은 오답 · 큰 오답을 [wrong] 순서(흔한 실수 먼저)에서 고른다. 모자라면 이웃 값으로 채운다.
/// - 식 · 좌표 · 문장 보기는 섞되, 정답만 유독 긴 보기가 되지 않게 비슷한 길이의 오답을 먼저 쓴다.
/// - 분수 정답이면 문제 끝에 「(기약분수로)」를 붙인다.
/// - [positive]이면 0 이하인 오답은 쓰지 않는다(길이 · 넓이 · 거리).
ElemProblem gPick(Random r, String prompt, String ans, Iterable<String> wrong, String why,
    {ElemFigure? figure, ElemFigure? solution, Iterable<String> pad = const [], bool positive = false}) {
  final p = _isPlainFraction(ans) && !prompt.contains('기약분수') ? '$prompt (기약분수로)' : prompt;
  final av = choiceValue(ans);
  final pool = <String>[];
  for (final w in [...wrong, ...pad, ..._neighbors(ans)]) {
    final t = w.trim();
    if (t.isEmpty || t == ans || pool.contains(t)) continue;
    pool.add(t);
  }
  if (av != null) {
    final seenV = <double>[av];
    final lower = <(String, double)>[], upper = <(String, double)>[];
    for (final w in pool) {
      final v = choiceValue(w);
      if (v == null) continue;
      if (positive && v <= 1e-9) continue;
      if (seenV.any((x) => (x - v).abs() < 1e-9)) continue;
      seenV.add(v);
      (v < av ? lower : upper).add((w, v));
    }
    final feasible = [for (var t = 0; t <= 4; t++) if (lower.length >= t && upper.length >= 4 - t) t];
    if (feasible.isNotEmpty) {
      final want = r.nextInt(5);
      var t = feasible.first;
      for (final f in feasible) {
        if ((f - want).abs() < (t - want).abs()) t = f;
      }
      if (!feasible.contains(want) && feasible.length > 1 && r.nextBool()) {
        t = feasible[r.nextInt(feasible.length)];
      }
      final chosen = <(String, double)>[(ans, av), ...lower.take(t), ...upper.take(4 - t)]..sort((a, b) => a.$2.compareTo(b.$2));
      return ElemProblem(
        prompt: p,
        answer: ans,
        explanation: why,
        choices: [for (final c in chosen) c.$1],
        figure: figure,
        solutionFigure: solution,
      );
    }
  }
  // 식 · 좌표 · 문장 보기: 길이가 정답과 비슷한 오답부터.
  final ws = <String>[];
  for (final w in pool) {
    if (ws.length >= 8) break;
    ws.add(w);
  }
  if (ws.length < 4) throw StateError('5지선다 보기가 모자라요: $prompt / $ans / $ws');
  final first = ws.take(4).toList();
  final longest = first.fold<int>(0, (m, w) => max(m, w.length));
  if (ans.length > longest + 2) {
    // 정답이 혼자 길면, 남은 후보 중 더 긴 것으로 가장 짧은 오답을 바꾼다.
    final rest = ws.skip(4).where((w) => w.length >= ans.length - 2).toList();
    if (rest.isNotEmpty) {
      first.sort((a, b) => a.length.compareTo(b.length));
      first[0] = rest.first;
    }
  }
  final out = [ans, ...first]..shuffle(r);
  return ElemProblem(prompt: p, answer: ans, explanation: why, choices: out, figure: figure, solutionFigure: solution);
}

/// 정수 답: 0 이상이면 숫자 입력, 음수면 오름차순 5지선다.
ElemProblem gInt(Random r, String prompt, int ans, Iterable<int> wrong, String why, {ElemFigure? figure, ElemFigure? solution, bool choice = false}) {
  if (ans >= 0 && !choice) return withSol(numQ(prompt, ans, why, figure: figure), solution);
  return gPick(r, prompt, numText(ans), [for (final w in wrong) numText(w)], why, figure: figure, solution: solution);
}

/// 유리수 답: 0 이상의 정수면 숫자 입력, 아니면 오름차순 5지선다(분수는 「(기약분수로)」).
ElemProblem gFr(Random r, String prompt, Fr ans, Iterable<Fr> wrong, String why, {ElemFigure? figure, ElemFigure? solution, bool positive = false}) {
  if (ans.isInt && ans.n >= 0) return withSol(numQ(prompt, ans.n, why, figure: figure), solution);
  return gPick(r, prompt, ans.text, [for (final w in wrong) w.text], why, figure: figure, solution: solution, positive: positive);
}

/// 길이 답 √s(정리): 완전제곱이면 숫자 입력, 아니면 오름차순 5지선다(오답은 제곱이 다른 길이).
ElemProblem gLen(Random r, String prompt, int s2, Iterable<int> wrongSquares, String why, {ElemFigure? figure, ElemFigure? solution}) {
  final k = isqrt(s2);
  if (k != null) return withSol(numQ(prompt, k, why, figure: figure), solution);
  return gPick(r, prompt, rad(s2), [for (final w in wrongSquares) if (w > 0 && w != s2) rad(w)], why,
      figure: figure, solution: solution, positive: true);
}

/// O/X 문장(첫 줄 「다음 문장이 옳은지 판단하시오.」, 보기 O · X · 잘 모르겠다 고정).
ElemProblem gOx(String statement, bool truth, String why, {ElemFigure? figure}) => h1Ox(statement, truth, why, figure: figure);

/// 사실 목록 O/X: (문장, 참, 이유).
typedef GeoFact = (String, bool, String);

ElemProblem factOx(Random r, List<GeoFact> facts, {ElemFigure? figure}) {
  final (s, t, why) = pick(r, facts);
  return gOx(s, t, why, figure: figure);
}

// ───────────────────────── 그림 ─────────────────────────

/// 도형 그림 조립기([ElemGeoFigure]). 이름이 소문자인 점은 이름표 없는 보조점이다.
/// 곡선은 보조점을 잇는 꺾은선으로, 화살표(벡터 · 축)는 끝에 짧은 두 선분을 붙여 그린다.
class GeoSketch {
  final List<(String, double, double)> pts = [];
  final List<(String, String)> segs = [];
  final List<(String, String)> dashes = [];
  final List<(String, String, String)> sides = [];
  final List<(String, String, String)> rights = [];
  final List<(String, String, String, String)> angles = [];
  final List<String> dots = [];
  final List<(String, double)> circles = [];
  List<String> poly = const [];
  int _n = 0;

  /// 이름 있는 점(이미 있으면 그대로).
  String pt(String name, double x, double y) {
    if (!pts.any((p) => p.$1 == name)) pts.add((name, x, y));
    return name;
  }

  String aux(double x, double y) {
    final n = 'q${_n++}';
    pts.add((n, x, y));
    return n;
  }

  (double, double) at(String name) {
    final p = pts.firstWhere((p) => p.$1 == name);
    return (p.$2, p.$3);
  }

  void seg(String a, String b) => segs.add((a, b));
  void dash(String a, String b) => dashes.add((a, b));

  /// 점 목록을 잇는 꺾은선(곡선 근사).
  void polyline(List<(double, double)> ps, {bool dashed = false}) {
    String? prev;
    for (final (x, y) in ps) {
      final n = aux(x, y);
      if (prev != null) (dashed ? dashes : segs).add((prev, n));
      prev = n;
    }
  }

  /// a → b 화살표(머리 길이 [head]).
  void arrow(String a, String b, {double head = 0.35, bool dashed = false}) {
    (dashed ? dashes : segs).add((a, b));
    final (x1, y1) = at(a);
    final (x2, y2) = at(b);
    final len = sqrt((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1));
    if (len < 1e-9) return;
    final ux = (x2 - x1) / len, uy = (y2 - y1) / len;
    for (final s in const [1, -1]) {
      final c = cos(0.45), sn = sin(0.45) * s;
      final hx = x2 - head * (ux * c - uy * sn), hy = y2 - head * (uy * c + ux * sn);
      segs.add((b, aux(hx, hy)));
    }
  }

  /// 축 이름표(x · y · z)를 축 끝 바깥쪽에 단다(짧은 보이지 않는 막대의 변 글자).
  void axisLabel(String text, double x, double y, double dx, double dy) {
    // 막대 방향은 바깥 방향(dx, dy)에 수직, 글자는 막대 가운데에서 바깥쪽으로 16px.
    const e = 0.001;
    final a = aux(x - dy * e, y + dx * e), b = aux(x + dy * e, y - dx * e);
    sides.add((a, b, text));
  }

  /// 좌표축: x축 [x0, x1], y축 [y0, y1], 원점 O.
  void axes(double x0, double x1, double y0, double y1, {double head = 0.3}) {
    final xa = aux(x0, 0), xb = aux(x1, 0), ya = aux(0, y0), yb = aux(0, y1);
    arrow(xa, xb, head: head);
    arrow(ya, yb, head: head);
    axisLabel('x', x1 + head * 0.6, 0, 1, 0);
    axisLabel('y', 0, y1 + head * 0.6, 0, 1);
    pt('O', 0, 0);
  }

  ElemGeoFigure build({String caption = ''}) => ElemGeoFigure(
        points: List.unmodifiable(pts),
        polygon: poly,
        segments: List.unmodifiable(segs),
        dashed: List.unmodifiable(dashes),
        sideLabels: List.unmodifiable(sides),
        rightAngles: List.unmodifiable(rights),
        angles: List.unmodifiable(angles),
        dots: List.unmodifiable(dots),
        circles: List.unmodifiable(circles),
        caption: caption,
      );
}

/// 이차곡선 그림 상자(보이는 범위).
typedef ConicBox = (double, double, double, double);

/// 곡선 점 목록을 상자 안으로 잘라 이어진 조각들로 나눈다.
List<List<(double, double)>> clipRuns(List<(double, double)> ps, ConicBox box) {
  final (x0, x1, y0, y1) = box;
  final runs = <List<(double, double)>>[];
  var cur = <(double, double)>[];
  for (final (x, y) in ps) {
    if (x >= x0 && x <= x1 && y >= y0 && y <= y1) {
      cur.add((x, y));
    } else if (cur.isNotEmpty) {
      runs.add(cur);
      cur = [];
    }
  }
  if (cur.isNotEmpty) runs.add(cur);
  return [for (final r in runs) if (r.length >= 2) r];
}

/// 포물선 y² = 4p(x − h) + … (가로) 또는 x² = 4p(y − k) (세로)의 점들. 꼭짓점 (h, k).
List<(double, double)> parabolaPts(double p, {bool vertical = false, double h = 0, double k = 0, double span = 8}) => [
      for (var i = 0; i <= 80; i++)
        () {
          final t = -span + 2 * span * i / 80;
          return vertical ? (h + t, k + t * t / (4 * p)) : (h + t * t / (4 * p), k + t);
        }(),
    ];

/// 타원 (x − h)²/a² + (y − k)²/b² = 1의 점들(닫힌 곡선).
List<(double, double)> ellipsePts(double a, double b, {double h = 0, double k = 0}) => [
      for (var i = 0; i <= 96; i++) (h + a * cos(2 * pi * i / 96), k + b * sin(2 * pi * i / 96)),
    ];

/// 쌍곡선 x²/a² − y²/b² = 1(가로, [vertical]이면 y²/b² − x²/a² = 1)의 두 가지.
List<List<(double, double)>> hyperbolaPts(double a, double b, {bool vertical = false, double h = 0, double k = 0, double u = 2.2}) => [
      for (final s in const [1, -1])
        [
          for (var i = 0; i <= 60; i++)
            () {
              final t = -u + 2 * u * i / 60;
              final ch = (exp(t) + exp(-t)) / 2, sh = (exp(t) - exp(-t)) / 2;
              return vertical ? (h + a * sh, k + s * b * ch) : (h + s * a * ch, k + b * sh);
            }(),
        ],
    ];

/// 곡선 조각들을 그림에 넣는다.
void addCurve(GeoSketch g, List<(double, double)> ps, ConicBox box, {bool dashed = false}) {
  for (final run in clipRuns(ps, box)) {
    g.polyline(run, dashed: dashed);
  }
}

/// 이름 있는 점을 찍는다(점 표시 포함).
String dotPt(GeoSketch g, String name, double x, double y) {
  g.pt(name, x, y);
  if (!g.dots.contains(name)) g.dots.add(name);
  return name;
}

/// 공간 점 (x, y, z)를 그림 평면으로(정육면체 · 직육면체: x 오른쪽, y 안쪽, z 위).
(double, double) solidXY(double x, double y, double z) => (x + 0.5 * y, z + 0.36 * y);

/// 좌표공간 점 (x, y, z)를 그림 평면으로(교과서식: x축은 앞쪽 왼쪽 아래, y축 오른쪽, z축 위).
(double, double) spaceXY(double x, double y, double z) => (y - 0.55 * x, z - 0.42 * x);

/// 직육면체 ABCD-EFGH(윗면 ABCD, 아랫면 EFGH, A 아래가 E). 가로 [w](AB), 깊이 [d](AD), 높이 [h](AE).
/// 보이지 않는 모서리(H에 닿는 세 모서리)는 점선, 바깥 윤곽은 옅게 칠한다.
GeoSketch boxSketch(double w, double d, double h) {
  final g = GeoSketch();
  final v = <String, (double, double, double)>{
    'A': (0, 0, h), 'B': (w, 0, h), 'C': (w, d, h), 'D': (0, d, h),
    'E': (0, 0, 0), 'F': (w, 0, 0), 'G': (w, d, 0), 'H': (0, d, 0),
  };
  for (final e in v.entries) {
    final (x, y) = solidXY(e.value.$1, e.value.$2, e.value.$3);
    g.pt(e.key, x, y);
  }
  g.poly = const ['A', 'E', 'F', 'G', 'C', 'D'];
  for (final (a, b) in const [('A', 'B'), ('B', 'C'), ('C', 'D'), ('D', 'A'), ('E', 'F'), ('F', 'G'), ('A', 'E'), ('B', 'F'), ('C', 'G')]) {
    g.seg(a, b);
  }
  for (final (a, b) in const [('E', 'H'), ('G', 'H'), ('D', 'H')]) {
    g.dash(a, b);
  }
  return g;
}

/// 정육면체 꼭짓점 좌표(한 변 1): 윗면 ABCD, 아랫면 EFGH.
const Map<String, List<int>> kCube = {
  'A': [0, 0, 1], 'B': [1, 0, 1], 'C': [1, 1, 1], 'D': [0, 1, 1],
  'E': [0, 0, 0], 'F': [1, 0, 0], 'G': [1, 1, 0], 'H': [0, 1, 0],
};

/// 정육면체 모서리 12개.
const List<String> kCubeEdges = ['AB', 'BC', 'CD', 'DA', 'EF', 'FG', 'GH', 'HE', 'AE', 'BF', 'CG', 'DH'];

/// 좌표공간 축 그림(원점 O, 세 축 화살표와 이름표).
GeoSketch spaceAxes(double r) {
  final g = GeoSketch();
  g.pt('O', 0, 0);
  final o = 'O';
  final (xx, xy) = spaceXY(r, 0, 0);
  final (yx, yy) = spaceXY(0, r, 0);
  final (zx, zy) = spaceXY(0, 0, r);
  g.arrow(o, g.aux(xx, xy), head: r * 0.08);
  g.arrow(o, g.aux(yx, yy), head: r * 0.08);
  g.arrow(o, g.aux(zx, zy), head: r * 0.08);
  g.axisLabel('x', xx - 0.12 * r, xy - 0.1 * r, -0.8, -0.6);
  g.axisLabel('y', yx + 0.1 * r, yy, 1, 0);
  g.axisLabel('z', zx, zy + 0.1 * r, 0, 1);
  return g;
}

/// 피타고라스 세 수 (a, b, c), a² + b² = c².
const List<(int, int, int)> kTriples = [
  (3, 4, 5), (4, 3, 5), (6, 8, 10), (8, 6, 10), (5, 12, 13), (12, 5, 13), (8, 15, 17), (15, 8, 17), (9, 12, 15), (12, 9, 15), (7, 24, 25), (24, 7, 25),
];

/// 네 수 (a, b, c, d), a² + b² + c² = d².
const List<(int, int, int, int)> kQuads = [
  (1, 2, 2, 3), (2, 1, 2, 3), (2, 2, 1, 3), (2, 3, 6, 7), (3, 6, 2, 7), (6, 2, 3, 7), (1, 4, 8, 9), (4, 8, 1, 9), (4, 4, 7, 9), (4, 7, 4, 9),
  (2, 6, 9, 11), (6, 9, 2, 11), (6, 6, 7, 11), (2, 10, 11, 15), (2, 5, 14, 15), (5, 14, 2, 15), (8, 9, 12, 17), (1, 12, 12, 17), (3, 4, 12, 13), (4, 12, 3, 13),
];

/// 정수 부호를 섞은 좌표 성분 하나.
int sgnRnd(Random r, int lo, int hi) => (r.nextBool() ? 1 : -1) * rnd(r, lo, hi);
