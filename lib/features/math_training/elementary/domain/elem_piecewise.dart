/// 교과서식 구간함수(구간별로 정의된 함수) 글을 읽는다.
///
/// 문제 · 해설 · 원고 글 안에서 다음 꼴을 알아본다.
///
/// - `cases{식1 | 조건1 ; 식2 | 조건2}` (2줄), `cases{식1 | 조건1 ; 식2 | 조건2 ; 식3 | 조건3}` (3줄)
/// - 바로 앞에 `f(x) =` · `g(x) =` · `y =` 가 있으면 그 이름표도 함께 묶어, 화면에서
///   이름표의 `=` 가 큰 중괄호의 가운데 뾰족한 곳과 같은 높이에 오도록 한다.
///
/// 줄은 `;`, 식과 조건은 ` | ` (앞뒤 띄어쓰기)로 나눈다. 식 안의 분수 `{a/b}`, 근호 `√{…}`처럼
/// 중괄호가 겹쳐 들어가도 되도록 정규식이 아니라 중괄호 깊이를 세어 나눈다
/// (깊이 0에 있는 `;` · ` | ` 만 구분자). 조건은 화면에서 `(x < 1)`처럼 괄호로 감싸 보인다.
///
/// 예) `함수 f(x) = cases{2x + 1 | x < 1 ; x² + k | x ≥ 1}가 x = 1에서 연속일 때`
///
/// 이 파일은 Flutter에 기대지 않는다(읽어 주기 [elemSpeechText]와 화면 [elemMathText]가 같이 쓴다).
library;

/// 구간함수 한 줄: 식과 조건(조건이 없으면 빈 글).
class ElemPiecewiseRow {
  const ElemPiecewiseRow(this.expr, this.cond);

  final String expr;
  final String cond;

  @override
  String toString() => cond.isEmpty ? expr : '$expr | $cond';
}

/// 구간함수 하나: 앞의 이름표(`f(x) =`, 없으면 빈 글)와 줄들.
class ElemPiecewise {
  const ElemPiecewise({required this.label, required this.rows});

  final String label;
  final List<ElemPiecewiseRow> rows;

  /// 위젯 열쇠 · 비교용 원문 꼴.
  String get source => '${label.isEmpty ? '' : '$label '}cases{${rows.join(' ; ')}}';
}

/// 글 조각: 보통 글([text]) 또는 구간함수([cases]) 하나.
class ElemPiecewiseSegment {
  const ElemPiecewiseSegment.text(String this.text) : cases = null;
  const ElemPiecewiseSegment.cases(ElemPiecewise this.cases) : text = null;

  final String? text;
  final ElemPiecewise? cases;
}

const String _open = 'cases{';

/// `f(x) =`, `g(x) =`, `f′(x) =`, `h(t) =`, `y =` 처럼 구간함수 바로 앞에 붙는 이름표.
final RegExp _labelTail = RegExp(r'(?<![A-Za-z0-9])((?:[A-Za-z][′″]?\([^()]{1,8}\))|[a-z])\s*=\s*$');

/// 글에 구간함수가 들어 있는지(여는 `cases{` 와 짝이 맞는 `}` 가 있어야 한다).
bool elemHasPiecewise(String s) => s.contains(_open) && elemSplitPiecewise(s).any((g) => g.cases != null);

/// [open] 자리의 `{` 와 짝인 `}` 의 자리. 짝이 없으면 −1.
int _closing(String s, int open) {
  var depth = 0;
  for (var i = open; i < s.length; i++) {
    final c = s[i];
    if (c == '{') {
      depth++;
    } else if (c == '}') {
      depth--;
      if (depth == 0) return i;
    }
  }
  return -1;
}

/// 깊이 0(어떤 중괄호 · 괄호 안도 아닌 곳)에 있는 [sep] 의 자리들.
List<int> _topLevel(String s, String sep) {
  final out = <int>[];
  var depth = 0;
  for (var i = 0; i < s.length; i++) {
    final c = s[i];
    if (c == '{' || c == '(' || c == '[') {
      depth++;
    } else if (c == '}' || c == ')' || c == ']') {
      if (depth > 0) depth--;
    } else if (depth == 0 && s.startsWith(sep, i)) {
      out.add(i);
    }
  }
  return out;
}

List<String> _splitTop(String s, String sep) {
  final cuts = _topLevel(s, sep);
  final out = <String>[];
  var last = 0;
  for (final c in cuts) {
    out.add(s.substring(last, c));
    last = c + sep.length;
  }
  out.add(s.substring(last));
  return out;
}

/// 줄 하나를 식과 조건으로: 깊이 0의 마지막 ` | ` 로 나눈다(절댓값 `|x − 1|` 은 앞뒤가 붙어 있어 구분자가 아니다).
ElemPiecewiseRow _row(String raw) {
  final cuts = _topLevel(raw, ' | ');
  if (cuts.isEmpty) return ElemPiecewiseRow(raw.trim(), '');
  final at = cuts.last;
  return ElemPiecewiseRow(raw.substring(0, at).trim(), raw.substring(at + 3).trim());
}

/// `cases{…}` 몸통을 줄들로. 줄이 하나도 없으면 null.
List<ElemPiecewiseRow>? elemParsePiecewiseBody(String body) {
  final rows = [
    for (final part in _splitTop(body, ';'))
      if (part.trim().isNotEmpty) _row(part),
  ];
  if (rows.isEmpty || rows.any((r) => r.expr.isEmpty)) return null;
  return rows;
}

/// 글을 보통 글 조각과 구간함수 조각으로 나눈다. [withLabel]이면 바로 앞의 `f(x) =` 이름표를 구간함수에 붙인다.
List<ElemPiecewiseSegment> elemSplitPiecewise(String s, {bool withLabel = true}) {
  final out = <ElemPiecewiseSegment>[];
  var last = 0;
  var from = 0;
  while (true) {
    final at = s.indexOf(_open, from);
    if (at < 0) break;
    // `showcases{` 처럼 낱말 가운데의 cases는 아니다.
    if (at > 0 && RegExp('[A-Za-z]').hasMatch(s[at - 1])) {
      from = at + _open.length;
      continue;
    }
    final brace = at + _open.length - 1;
    final end = _closing(s, brace);
    final rows = end < 0 ? null : elemParsePiecewiseBody(s.substring(brace + 1, end));
    if (rows == null) {
      from = at + _open.length;
      continue;
    }
    var before = s.substring(last, at);
    var label = '';
    if (withLabel) {
      final m = _labelTail.firstMatch(before);
      if (m != null) {
        label = '${m[1]} =';
        before = before.substring(0, m.start);
      }
    }
    if (before.isNotEmpty) out.add(ElemPiecewiseSegment.text(before));
    out.add(ElemPiecewiseSegment.cases(ElemPiecewise(label: label, rows: rows)));
    last = end + 1;
    from = last;
  }
  if (last < s.length) out.add(ElemPiecewiseSegment.text(s.substring(last)));
  return out;
}

/// 구간함수를 읽는 말로 바꾼다: `f(x) = cases{2x + 1 | x < 1 ; x² | x ≥ 1}` → 「f(x)는 x < 1일 때 2x + 1, x ≥ 1일 때 x²」.
/// [inner]는 식 · 조건 안의 분수 같은 것을 다시 읽는 말로 바꾸는 함수(없으면 그대로).
String elemPiecewiseSpoken(String s, [String Function(String)? inner]) {
  if (!s.contains(_open)) return s;
  final f = inner ?? (String t) => t;
  final b = StringBuffer();
  for (final g in elemSplitPiecewise(s)) {
    final c = g.cases;
    if (c == null) {
      b.write(g.text);
      continue;
    }
    if (c.label.isNotEmpty) b.write('${c.label.substring(0, c.label.length - 1).trimRight()}는 ');
    b.write([
      for (final r in c.rows) r.cond.isEmpty ? f(r.expr) : '${f(r.cond)}일 때 ${f(r.expr)}',
    ].join(', '));
  }
  return b.toString();
}
