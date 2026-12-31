import 'dart:math' as math;

import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/data/hard_db_choice_sets.dart';

// 수학 객관식 보기 순서(2026-12-03 장휘님 확정).
//
// - 보기가 모두 크기를 비교할 수 있는 실수(정수 · 소수 · 분수 `{a/b}` · `−` · `√` · `π` ·
//   상수 로그 · 거듭제곱 등)이면 작은 값부터 오름차순으로 놓는다. 정답은 글(answer)로 맞히므로
//   정답 번호는 정렬된 보기에서 정답 글의 자리로 함께 바뀐다.
// - 문자식 · 함수식 · 집합 · 복소수(i) · 문장이 하나라도 섞이면, 읽다가 애매하면, 값이 같은 보기가
//   있으면 원래 순서를 그대로 둔다. O/X · 그림 보기 · 합답형(ㄱ, ㄴ, ㄷ 조합)도 그대로 둔다.
// - 보기가 정답을 가운데 둔 연속 정수(같은 간격의 정수)이면 오름차순으로만 놓을 때 정답이 늘
//   같은 번호(③)가 되므로, 간격은 그대로 두고 보기 묶음을 좌우로 밀어(슬라이딩) 정답 번호를 고르게 한다.
//   이때 원래 보기가 모두 양수면 양수, 모두 0 이상이면 0 이상, 모두 음수면 음수 안에서만 민다.
//   「될 수 있는 것 · 아닌 것 · 모두 · 자리」처럼 보기 값 자체가 조건인 문항은 밀지 않는다.
// - 연속 정수가 아닌 정수 · 분수 보기(정답 ± 여러 간격)는 오답과 정답의 거리(|오답 − 정답|)는 그대로 두고
//   일부 오답을 정답 반대쪽으로 옮겨(정답에 대해 대칭) 정답 번호를 고르게 한다. 부호 범위 · (0, 1] 범위는 지킨다.
// - 계산하지 않은 식(`895 − 402`처럼 유리수 항이 둘 이상)과 「중에서 더 큰 · 가장 작은 수」처럼 크기 비교 자체를
//   묻는 문항은 정렬하지 않는다(정렬하면 답이 드러난다).

/// 보기 글의 실수 값. 읽을 수 없으면(문자 · 문장 · 집합 · i 등) null.
double? elemChoiceValue(String s) {
  final p = _ValueParser(s.trim());
  try {
    final v = p.parseAll();
    if (v == null || !v.isFinite) return null;
    return v;
  } on FormatException {
    return null;
  }
}

/// [p]의 보기를 실수 오름차순으로 놓은 같은 문항. 바꿀 수 없거나 바꿀 필요가 없으면 [p] 그대로.
/// [slide]가 참이면 연속 정수 보기를 좌우로 민다(정답 번호 고르게). 미는 칸 수는 문제 글 · 정답으로 정해지는
/// 고정 난수로 고른다 — 세션 난수를 쓰지 않으므로 문항 생성 순서 · 다른 문항은 예전과 똑같고, 같은 문항은 늘 같은 모양이다.
int _hardDbChoiceTick = 0;

/// 세션 난수를 쓰지 않고 고정 보기 세트를 고르는 번호.
/// Random.nextInt를 호출하면 다른 문항의 생성 순서가 바뀌므로 쓰지 않는다.
int nextHardDbChoiceSeed() => ++_hardDbChoiceTick;

ElemProblem elemOrderChoices(ElemProblem p, {bool slide = true, int? choiceSeed}) {
  final sets = hardDbChoiceSets[p.prompt];
  if (sets != null && sets.isNotEmpty) {
    final seed = choiceSeed ?? _stableHash('${p.prompt}|${p.answer}');
    final picked = sets[seed.abs() % sets.length];
    final feedback = <String, String>{
      for (final choice in picked.choices)
        if (choice != p.answer && (picked.feedback[choice] ?? '').isNotEmpty)
          choice: picked.feedback[choice]!,
    };
    return ElemProblem(
      prompt: p.prompt,
      answer: p.answer,
      explanation: p.explanation,
      choices: List<String>.of(picked.choices),
      figure: p.figure,
      signed: p.signed,
      choiceFigures: p.choiceFigures,
      solutionFigure: p.solutionFigure,
      figurePlacement: p.figurePlacement,
      ox: p.ox,
      twoPass: p.twoPass,
      choiceFeedback: feedback.isEmpty ? p.choiceFeedback : feedback,
      misconceptionTags: p.misconceptionTags,
    );
  }
  final c = p.choices;
  if (c == null || c.length < 2 || p.ox || p.choiceFigures != null) return p;
  if (!c.contains(p.answer) || c.toSet().length != c.length) return p;
  if (_noSortWords.any(p.prompt.contains)) return p;
  final sorted = elemSortedChoices(c);
  if (sorted == null) return p;
  var out = sorted;
  if (slide) {
    final rnd = math.Random(_stableHash('${p.prompt}|${p.answer}'));
    out = elemSlideChoices(p.prompt, out, p.answer, rnd) ?? elemFlipChoices(p.prompt, out, p.answer, rnd) ?? out;
  }
  if (_same(out, c)) return p;
  return ElemProblem(
    prompt: p.prompt,
    answer: p.answer,
    explanation: p.explanation,
    choices: out,
    figure: p.figure,
    signed: p.signed,
    choiceFigures: p.choiceFigures,
    solutionFigure: p.solutionFigure,
    figurePlacement: p.figurePlacement,
    ox: p.ox,
    twoPass: p.twoPass,
  );
}

/// 보기를 실수 오름차순으로. 하나라도 읽을 수 없거나 같은 값이 있으면 null(원래 순서 유지).
List<String>? elemSortedChoices(List<String> c) {
  final vals = <double>[];
  for (final s in c) {
    if (_unsimplified(s)) return null;
    final v = elemChoiceValue(s);
    if (v == null) return null;
    vals.add(v);
  }
  final idx = [for (var i = 0; i < c.length; i++) i]..sort((a, b) => vals[a].compareTo(vals[b]));
  for (var i = 1; i < idx.length; i++) {
    final a = vals[idx[i - 1]], b = vals[idx[i]];
    if ((b - a).abs() <= 1e-9 * math.max(1.0, math.max(a.abs(), b.abs()))) return null;
  }
  return [for (final i in idx) c[i]];
}

final RegExp _intChoice = RegExp(r'^[−-]?\d{1,9}$');
const List<String> _noSlideWords = [
  '될 수 있는',
  '될 수 없는',
  '무리수',
  '유리수',
  '아닌 것',
  '않은 것',
  '옳은 것',
  '모두',
  '있는 대로',
  '자리',
  '범위',
  '중에서 가장',
  '최솟값과 최댓값',
];

/// 오름차순 [sorted](같은 간격의 정수)를 정답 [answer]를 품은 채 좌우로 민 보기. 밀 수 없으면 null.
List<String>? elemSlideChoices(String prompt, List<String> sorted, String answer, math.Random random) {
  if (sorted.length < 4 || !sorted.every(_intChoice.hasMatch)) return null;
  if (_noSlideWords.any(prompt.contains)) return null;
  final v = [for (final s in sorted) int.parse(s.replaceFirst('−', '-'))];
  final d = v[1] - v[0];
  if (d <= 0) return null;
  for (var i = 2; i < v.length; i++) {
    if (v[i] - v[i - 1] != d) return null;
  }
  final a = int.parse(answer.replaceFirst('−', '-'));
  final n = v.length;
  // 원래 보기의 부호 범위를 지킨다.
  final allPos = v.first > 0, allNonNeg = v.first >= 0, allNeg = v.last < 0, allNonPos = v.last <= 0;
  final ok = <int>[];
  for (var j = 0; j < n; j++) {
    final lo = a - j * d, hi = a + (n - 1 - j) * d;
    if (allPos && lo <= 0) continue;
    if (allNonNeg && lo < 0) continue;
    if (allNeg && hi >= 0) continue;
    if (allNonPos && hi > 0) continue;
    ok.add(j);
  }
  if (ok.isEmpty) return null;
  final j = ok[random.nextInt(ok.length)];
  final minus = sorted.any((s) => s.startsWith('-')) ? '-' : '−';
  String fmt(int x) => x < 0 ? '$minus${-x}' : '$x';
  return [for (var k = 0; k < n; k++) fmt(a + (k - j) * d)];
}

/// 크기 비교 자체를 묻는 문항(정렬하면 답이 드러남).
const List<String> _noSortWords = ['중에서 더', '중에서 가장', '가장 큰 수', '가장 작은 수', '가장 큰 것', '가장 작은 것', '대소'];

final RegExp _ratTerm = RegExp(r'^[−-]?(?:\d+(?:\.\d+)?|\{\d+/\d+\})$');

/// 계산하지 않은 식인지: 맨 바깥의 ` + ` · ` − ` 로 나눈 항 가운데 유리수 항이 둘 이상(`895 − 402`, `{1/2} + 3`).
/// `1 + √2` · `3 − 2√2` · `π − 1` 처럼 유리수 항이 하나뿐이면 값 보기로 본다.
bool _unsimplified(String s) {
  final terms = <String>[];
  var depth = 0, start = 0;
  for (var i = 0; i < s.length; i++) {
    final ch = s[i];
    if (ch == '{' || ch == '(') depth++;
    if (ch == '}' || ch == ')') depth--;
    if (depth == 0 && i > 0 && i + 2 < s.length && s[i] == ' ' && (s[i + 1] == '+' || s[i + 1] == '−' || s[i + 1] == '-') && s[i + 2] == ' ') {
      terms.add(s.substring(start, i));
      start = i + 3;
    }
  }
  terms.add(s.substring(start));
  if (terms.length < 2) return false;
  return terms.where((t) => _ratTerm.hasMatch(t.trim())).length >= 2;
}

final RegExp _fracChoice = RegExp(r'^([−-]?)\{(\d{1,6})/(\d{1,6})\}$');

/// 정수 · 분수 보기의 정확한 값 (분자, 분모>0). 아니면 null.
(int, int)? _rational(String s) {
  if (_intChoice.hasMatch(s)) return (int.parse(s.replaceFirst('−', '-')), 1);
  final m = _fracChoice.firstMatch(s);
  if (m == null) return null;
  final n = int.parse(m[2]!), d = int.parse(m[3]!);
  if (d == 0) return null;
  return (m[1]!.isEmpty ? n : -n, d);
}

final RegExp _rootChoice = RegExp(r'^([−-]?)(\d*)√(?:(\d+)|\{(\d+)\})$');
final RegExp _piChoice = RegExp(r'^([−-]?)(\d*)π$');
final RegExp _piFracChoice = RegExp(r'^([−-]?)\{(\d*)π/(\d+)\}$');

/// 보기 하나를 「계수 × 단위」로: 단위 '' (유리수) · 'π' · '√n'. 0 은 어느 단위에도 계수 0.
(int, int, String)? _unitCoef(String s) {
  if (s == '0') return (0, 1, '*');
  final r = _rational(s);
  if (r != null) return (r.$1, r.$2, '');
  var m = _piChoice.firstMatch(s);
  if (m != null) {
    final k = m[2]!.isEmpty ? 1 : int.parse(m[2]!);
    return (m[1]!.isEmpty ? k : -k, 1, 'π');
  }
  m = _piFracChoice.firstMatch(s);
  if (m != null) {
    final k = m[2]!.isEmpty ? 1 : int.parse(m[2]!);
    final d = int.parse(m[3]!);
    if (d == 0) return null;
    return (m[1]!.isEmpty ? k : -k, d, 'π');
  }
  m = _rootChoice.firstMatch(s);
  if (m != null) {
    final k = m[2]!.isEmpty ? 1 : int.parse(m[2]!);
    final n = m[3] ?? m[4]!;
    if (n == '0' || n == '1') return null;
    return (m[1]!.isEmpty ? k : -k, 1, '√$n');
  }
  return null;
}

/// 오름차순 [sorted]가 같은 단위(유리수 · π의 유리수배 · 같은 √n의 정수배)의 보기일 때 정답 번호를 고르게 한 보기.
/// - 계수가 같은 간격이면 간격을 지킨 채 좌우로 민다.
/// - 아니면 몇몇 오답을 정답에 대해 대칭으로 옮긴다(|오답 − 정답| 유지).
/// 부호 범위(모두 양수 · 0 이상 · 음수 · 0 이하)와 (0, 1] 범위(유리수 보기)를 지킨다. 옮길 수 없으면 null.
List<String>? elemFlipChoices(String prompt, List<String> sorted, String answer, math.Random random) {
  if (sorted.length < 4 || _noSlideWords.any(prompt.contains)) return null;
  final cs = <(int, int, String)>[];
  var unitName = '*';
  for (final s in sorted) {
    final c = _unitCoef(s);
    if (c == null) return null;
    if (c.$3 != '*') {
      if (unitName != '*' && unitName != c.$3) return null;
      unitName = c.$3;
    }
    cs.add(c);
  }
  if (unitName == '*') return null;
  final ai0 = sorted.indexOf(answer);
  if (ai0 < 0) return null;
  // 공통 분모로(√ 단위는 정수 계수만).
  var den = 1;
  for (final c in cs) {
    den = den ~/ den.gcd(c.$2) * c.$2;
    if (den > 100000) return null;
  }
  final v = [for (final c in cs) c.$1 * (den ~/ c.$2)];
  final av = v[ai0];
  final n = v.length;
  final allPos = v.every((x) => x > 0), allNonNeg = v.every((x) => x >= 0);
  final allNeg = v.every((x) => x < 0), allNonPos = v.every((x) => x <= 0);
  final unitInterval = unitName == '' && v.every((x) => x > 0 && x <= den);
  bool okDomain(List<int> all) {
    if (allPos && all.any((x) => x <= 0)) return false;
    if (allNonNeg && all.any((x) => x < 0)) return false;
    if (allNeg && all.any((x) => x >= 0)) return false;
    if (allNonPos && all.any((x) => x > 0)) return false;
    if (unitInterval && all.any((x) => x <= 0 || x > den)) return false;
    if (unitName.startsWith('√') && all.any((x) => x % den != 0)) return false;
    return true;
  }

  final minus = sorted.any((s) => s.startsWith('-')) ? '-' : '−';
  final braces = sorted.any((s) => s.contains('√{'));
  String fmt(int x) {
    if (x == 0) return '0';
    final g = x.abs().gcd(den);
    final a = x.abs() ~/ g, d = den ~/ g;
    final String body;
    if (unitName == '') {
      body = d == 1 ? '$a' : '{$a/$d}';
    } else if (unitName == 'π') {
      final k = a == 1 ? '' : '$a';
      body = d == 1 ? '$kπ' : '{$kπ/$d}';
    } else {
      final r = unitName.substring(1);
      body = '${a == 1 ? '' : '$a'}√${braces ? '{$r}' : r}';
    }
    return x < 0 ? '$minus$body' : body;
  }

  final orig = <int, String>{for (var k = 0; k < n; k++) v[k]: sorted[k]};
  List<String> render(List<int> all) => [for (final x in all) x == av ? answer : (orig[x] ?? fmt(x))];

  // 1) 같은 간격(유리수 · π · √ 계수) → 좌우로 밀기. 정수 보기는 elemSlideChoices 가 먼저 맡는다.
  final step = v[1] - v[0];
  var ap = step > 0;
  for (var k = 2; ap && k < n; k++) {
    if (v[k] - v[k - 1] != step) ap = false;
  }
  if (ap) {
    final ok = <int>[];
    for (var j = 0; j < n; j++) {
      if (okDomain([for (var k = 0; k < n; k++) av + (k - j) * step])) ok.add(j);
    }
    if (ok.length < 2) return null;
    final j = ok[random.nextInt(ok.length)];
    return render([for (var k = 0; k < n; k++) av + (k - j) * step]);
  }
  // 2) 대칭 옮기기.
  final wrong = [for (var k = 0; k < n; k++) if (k != ai0) v[k]];
  final byPos = <int, List<List<int>>>{};
  for (var mask = 0; mask < (1 << wrong.length); mask++) {
    final nv = [for (var k = 0; k < wrong.length; k++) (mask >> k) & 1 == 1 ? 2 * av - wrong[k] : wrong[k]];
    final all = [...nv, av];
    if (all.toSet().length != all.length || !okDomain(all)) continue;
    byPos.putIfAbsent(nv.where((x) => x < av).length, () => []).add(nv);
  }
  if (byPos.length < 2) return null;
  final keys = byPos.keys.toList()..sort();
  final opts = byPos[keys[random.nextInt(keys.length)]]!;
  final nv = opts[random.nextInt(opts.length)];
  return render([...nv, av]..sort());
}

/// 실행 환경과 관계없이 같은 값을 내는 글 해시(FNV-1a 32비트).
int _stableHash(String s) {
  var h = 0x811c9dc5;
  for (final c in s.codeUnits) {
    h ^= c;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return h & 0x7FFFFFFF;
}

bool _same(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

const Map<String, int> _supDigits = {'⁰': 0, '¹': 1, '²': 2, '³': 3, '⁴': 4, '⁵': 5, '⁶': 6, '⁷': 7, '⁸': 8, '⁹': 9};

/// 보기 글 읽개(작은 문법만): 덧셈 · 뺄셈(띄어 쓴 ` + ` · ` − `), 부호, 정수 · 소수, `{a/b}`, `√2` · `√{…}`,
/// `³√{…}`, `π`, `( … )`, `log_{a} b` · `log b`(상용로그), `a^{…}` · 위첨자 지수, 곱(`2√3` · `3π` · `√2π`).
class _ValueParser {
  _ValueParser(this.s);

  final String s;
  int i = 0;

  bool get _end => i >= s.length;
  String get _ch => s[i];

  Never _fail() => throw const FormatException('choice');

  double? parseAll() {
    if (s.isEmpty) return null;
    final v = _expr();
    if (!_end) _fail();
    return v;
  }

  double _expr() {
    var v = _signed();
    while (!_end) {
      if (s.startsWith(' + ', i)) {
        i += 3;
        v += _signed();
      } else if (s.startsWith(' − ', i) || s.startsWith(' - ', i)) {
        i += 3;
        v -= _signed();
      } else {
        break;
      }
    }
    return v;
  }

  double _signed() {
    if (!_end && (_ch == '−' || _ch == '-')) {
      i++;
      return -_product();
    }
    return _product();
  }

  double _product() {
    var v = _power();
    var lastWasNumber = _lastNumber;
    while (!_end) {
      final c = _ch;
      // 곱으로 이어 쓸 수 있는 것: √ · 거듭제곱근 · π · log. 수 뒤 `{`(대분수) · `(` · 글자는 읽지 않는다.
      final canFollow = c == '√' || c == 'π' || s.startsWith('log', i) || (_supDigits.containsKey(c) && _rootAhead());
      if (!canFollow) break;
      if (!lastWasNumber && c != 'π' && c != '√') break;
      v *= _power();
      lastWasNumber = _lastNumber;
    }
    return v;
  }

  bool _lastNumber = false;

  bool _rootAhead() {
    var k = i;
    while (k < s.length && _supDigits.containsKey(s[k])) {
      k++;
    }
    return k < s.length && s[k] == '√';
  }

  double _power() {
    var v = _atom();
    if (s.startsWith('^{', i)) {
      i += 2;
      final e = _expr();
      if (_end || _ch != '}') _fail();
      i++;
      if (e.abs() > 60) _fail();
      v = math.pow(v, e).toDouble();
      _lastNumber = false;
    } else if (!_end && _supDigits.containsKey(_ch) && !_rootAhead()) {
      var e = 0;
      while (!_end && _supDigits.containsKey(_ch)) {
        e = e * 10 + _supDigits[_ch]!;
        i++;
      }
      v = math.pow(v, e).toDouble();
      _lastNumber = false;
    }
    if (v.isNaN) _fail();
    return v;
  }

  double _atom() {
    if (_end) _fail();
    final c = _ch;
    _lastNumber = false;
    if (RegExp(r'[0-9]').hasMatch(c)) {
      final m = RegExp(r'\d+(\.\d+)?').matchAsPrefix(s, i)!;
      i = m.end;
      // 수 바로 뒤 `{`(대분수) · `(` · 글자 · `,` 는 읽지 않는다.
      if (!_end && (_ch == '{' || _ch == '(' || _ch == ',' || RegExp(r'[A-Za-z가-힣]').hasMatch(_ch))) _fail();
      _lastNumber = true;
      return double.parse(m[0]!);
    }
    if (c == 'π') {
      i++;
      return math.pi;
    }
    if (c == '√') {
      i++;
      if (!_end && _ch == '{') {
        i++;
        final v = _expr();
        if (_end || _ch != '}') _fail();
        i++;
        if (v < 0) _fail();
        return math.sqrt(v);
      }
      final m = RegExp(r'\d+').matchAsPrefix(s, i);
      if (m == null) _fail();
      i = m.end;
      return math.sqrt(double.parse(m[0]!));
    }
    if (_supDigits.containsKey(c)) {
      var n = 0;
      while (!_end && _supDigits.containsKey(_ch)) {
        n = n * 10 + _supDigits[_ch]!;
        i++;
      }
      if (_end || _ch != '√' || n < 2) _fail();
      i++;
      if (_end || _ch != '{') _fail();
      i++;
      final v = _expr();
      if (_end || _ch != '}') _fail();
      i++;
      if (v < 0 && n.isEven) _fail();
      return v < 0 ? -math.pow(-v, 1 / n).toDouble() : math.pow(v, 1 / n).toDouble();
    }
    if (c == '{') {
      i++;
      final a = _expr();
      if (_end || _ch != '/') _fail();
      i++;
      final b = _expr();
      if (_end || _ch != '}') _fail();
      i++;
      if (b == 0) _fail();
      return a / b;
    }
    if (c == '(') {
      i++;
      final v = _expr();
      if (_end || _ch != ')') _fail();
      i++;
      return v;
    }
    if (s.startsWith('log_{', i)) {
      i += 5;
      final b = _expr();
      if (_end || _ch != '}') _fail();
      i++;
      if (!_end && _ch == ' ') i++;
      final x = _power();
      if (b <= 0 || b == 1 || x <= 0) _fail();
      return math.log(x) / math.log(b);
    }
    if (s.startsWith('log ', i)) {
      i += 4;
      final x = _power();
      if (x <= 0) _fail();
      return math.log(x) / math.ln10;
    }
    _fail();
  }
}
